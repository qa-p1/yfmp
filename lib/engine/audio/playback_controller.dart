import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import '../../core/errors/app_failure.dart';
import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import '../../data/repositories/library_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../models.dart';
import '../recommendations/taste.dart';
import '../recommendations/taste_service.dart';
import '../youtube/youtube_music.dart';
import 'deck.dart';
import 'filter_chain.dart';
import 'playback_state.dart';
import 'playback_timings.dart';
import 'queue.dart';

/// Where a track's audio comes from: a downloaded/local file, a cached
/// stream, or the loopback proxy (spec 04 §6). Throws [AppFailure].
abstract interface class TrackLocator {
  /// A URL or path mpv can open. [playNow] starts fetching it at once.
  Future<String> urlFor(Track t, {bool playNow = false});

  /// Resolves the link so a later [urlFor] is instant.
  Future<void> warm(Track t);

  /// Fetches the song's bytes ahead of time.
  Future<void> prebuffer(Track t);

  /// Stops fetching a song that's no longer coming up.
  void release(String trackId);
  Future<double?> loudnessFor(Track t);
}

/// Single writer of playback state (spec 04 §1, 05 §4.2). Every surface —
/// UI, media sessions, Connect, shortcuts — calls these intents.
class PlaybackController {
  PlaybackController({required this.locator, required this.library, required this.settings, required this.yt, required this.db, this.taste});

  final TrackLocator locator;
  final LibraryRepository library;
  final SettingsRepository settings;
  final YouTubeMusic yt;
  final AppDatabase db;
  final TasteService? taste;

  PlayQueue _queue = PlayQueue();
  PlayQueue get queue => _queue;
  late final List<Deck> _decks = [Deck('A'), Deck('B')];
  int _active = 0;
  Deck get _deck => _decks[_active];
  Deck get _standby => _decks[1 - _active];

  PlaybackState _state = const PlaybackState();
  final _stateCtrl = StreamController<PlaybackState>.broadcast();
  final _posCtrl = StreamController<PositionState>.broadcast();
  final _errorCtrl = StreamController<AppFailure>.broadcast();
  PositionState _pos = PositionState.zero;

  PlaybackState get state => _state;
  Stream<PlaybackState> get states => _stateCtrl.stream;
  PositionState get position => _pos;
  Stream<PositionState> get positions => _posCtrl.stream;

  /// User-facing problems (toasts).
  Stream<AppFailure> get errors => _errorCtrl.stream;

  final List<StreamSubscription<Object?>> _subs = [];
  ListenTracker? _listen;
  String? _historyId;
  Timer? _persistTimer;

  /// Set when the active deck reports an error for the current file; mpv
  /// then signals "completed", which must not count as a normal ending.
  bool _deckFailed = false;
  int _failStreak = 0;
  static const maxFailStreak = 3;
  Timer? _sleepTimer;
  Timer? _fadeTimer;
  bool _crossfading = false;
  Future<void>? _autoplayLoading;
  int _openSeq = 0;

  /// The next song is chosen and loads, while the old one is still on the
  /// deck. Its ending then means nothing any more.
  bool _starting = false;

  /// Start times of recent plays (tap → audible), shown in Settings.
  final timings = PlaybackTimings();
  PlayStopwatch? _startWatch;
  Timer? _settleTimer;
  String? _fetchingId;
  DateTime _lastPosEmit = DateTime(0);
  double? _currentGain;
  double? _standbyGain;

  // ------------------------------------------------------------ lifecycle

  Future<void> init() async {
    for (final d in _decks) {
      await d.configure();
      await d.applyChain(_chainFor(null));
    }
    _attach(0);
    _attach(1);
    _applySpeed(settings.sound);
    settings.changes.listen((k) {
      if (k == Settings.sound.key || k == Settings.balanceMono.key) unawaited(applySound());
    });
    if (settings.get(Settings.resumeOnLaunch)) await _restore();
  }

  void _attach(int i) {
    final d = _decks[i];
    final s = d.player.stream;
    _subs
      ..add(s.position.listen((p) => _onPosition(i, p)))
      ..add(
        s.playing.listen((p) {
          // Between two songs a deck says "not playing" for a moment.
          if (i == _active && (!_crossfading || p)) _emit(_state.copyWith(playing: p));
        }),
      )
      ..add(
        s.buffering.listen((b) {
          if (i == _active) _emit(_state.copyWith(buffering: b));
        }),
      )
      ..add(
        s.duration.listen((dur) {
          if (i == _active && dur > Duration.zero) _emit(_state.copyWith(duration: dur));
        }),
      )
      ..add(
        s.completed.listen((c) {
          if (!c || i != _active || _starting) return;
          if (_crossfading) {
            _endedInFade = true;
          } else {
            unawaited(_onTrackEnd());
          }
        }),
      )
      ..add(
        s.playlist.listen((pl) {
          if (i == _active && pl.index > 0 && d.nextTrackId != null && !_starting) unawaited(_onGaplessAdvance());
        }),
      )
      ..add(
        s.error.listen((e) {
          Log.w('deck', '${d.name}: $e');
          // The deck recovers from a filter failure by itself.
          if (i == _active && !Deck.isFilterError(e)) _deckFailed = true;
        }),
      );
  }

  Future<void> dispose() async {
    _fadeSeq++;
    for (final t in [_fadeTimer, _settleTimer, _sleepTimer, _persistTimer]) {
      t?.cancel();
    }
    _persistNow();
    for (final s in _subs) {
      await s.cancel();
    }
    for (final d in _decks) {
      await d.dispose();
    }
  }

  void _emit(PlaybackState s) {
    _state = s;
    _stateCtrl.add(s);
  }

  void _queueChanged() {
    _emit(
      _state.copyWith(
        queueVersion: _state.queueVersion + 1,
        shuffle: queue.shuffle,
        repeat: queue.repeat,
        context: queue.context,
        hasNext: queue.peekNext() != null || queue.remainingCount > 0,
        hasPrevious: queue.historyLength > 0,
      ),
    );
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 500), _persistNow);
    unawaited(_refreshGaplessNext());
    unawaited(_maybeAutoplay());
  }

  // ------------------------------------------------------------- intents

  Future<void> playContext(QueueContext ctx, List<Track> tracks, {int startIndex = 0, bool shuffle = false}) async {
    if (tracks.isEmpty) return;
    queue.playContext(ctx, tracks, startIndex: shuffle ? math.Random().nextInt(tracks.length) : startIndex, shuffled: shuffle);
    _queueChanged();
    await _startCurrent();
  }

  Future<void> playTrack(Track t, {QueueContext? context, List<Track>? around}) {
    final list = around ?? [t];
    final idx = math.max(0, list.indexWhere((x) => x.id == t.id));
    return playContext(
      context ?? QueueContext(type: 'track', id: t.id, title: t.title),
      list,
      startIndex: idx,
    );
  }

  /// Plays a song, then songs like it that suit your taste. They replace
  /// the similar songs of the last one; what you queued yourself stays.
  Future<void> startRadio(Track seed) async {
    _radioLoading++;
    try {
      await playContext(QueueContext(type: 'radio', id: seed.id, title: seed.title), [seed]);
      final ctx = queue.context;
      try {
        final more = await _similarTo(seed);
        // Something else started playing while they loaded: leave that queue alone.
        if (!identical(queue.context, ctx)) return;
        queue.setAutoplay(more);
        _queueChanged();
      } on AppFailure catch (e) {
        if (identical(queue.context, ctx)) _errorCtrl.add(e);
      }
    } finally {
      _radioLoading--;
    }
  }

  /// Above 0 while [startRadio] fills the queue itself.
  int _radioLoading = 0;

  Future<void> play() async {
    if (queue.current == null) return;
    // After a failed open the deck may still hold the previous song: play
    // means "try this one again", not "resume that one".
    if (_state.error != null) return retry();
    if (_deck.trackId == null) {
      final at = _resumeAt;
      _resumeAt = null;
      await _startCurrent(start: at);
      return;
    }
    await _deck.player.play();
  }

  Future<void> pause() async {
    _cancelFade(goOn: false);
    await _deck.player.pause();
  }

  /// Opens the current song again from the start (Retry after a failure).
  Future<void> retry() {
    _failStreak = 0;
    return _startCurrent();
  }

  Future<void> toggle() => _state.playing ? pause() : play();

  Future<void> next() async {
    _cancelFade(goOn: false);
    final t = queue.next(manual: true);
    _queueChanged();
    if (t == null) {
      await _deck.stop();
      _emit(_state.copyWith(playing: false));
      return;
    }
    await _startCurrent();
  }

  /// Previous: restart if more than 3 s in, else go back (spec 04 §1).
  Future<void> previous() async {
    _cancelFade(goOn: false);
    if (_pos.position > const Duration(seconds: 3) || queue.historyLength == 0) {
      await seek(Duration.zero);
      return;
    }
    queue.previous();
    _queueChanged();
    await _startCurrent();
  }

  Future<void> seek(Duration to) async {
    // The song is over and the next one about to start: nothing to seek in.
    if (_endedInFade) return;
    _cancelFade(goOn: false);
    final dur = _state.duration;
    var target = to.isNegative ? Duration.zero : to;
    if (dur > Duration.zero && target > dur - const Duration(milliseconds: 500)) {
      target = dur - const Duration(milliseconds: 500);
    }
    _pos = PositionState(target, _pos.buffered, _pos.duration);
    _posCtrl.add(_pos);
    await _deck.player.seek(target);
  }

  Future<void> seekBy(int seconds) => seek(_pos.position + Duration(seconds: seconds));

  Future<void> skipTo(UpcomingItem item) async {
    _cancelFade(goOn: false);
    queue.skipTo(item);
    _queueChanged();
    await _startCurrent();
  }

  void playNext(List<Track> tracks) {
    if (queue.current == null && tracks.isNotEmpty) {
      unawaited(playContext(const QueueContext(type: 'queue', id: 'queue', title: 'Queue'), tracks));
      return;
    }
    queue.playNext(tracks);
    _queueChanged();
  }

  void addToQueue(List<Track> tracks) {
    if (queue.current == null && tracks.isNotEmpty) {
      unawaited(playContext(const QueueContext(type: 'queue', id: 'queue', title: 'Queue'), tracks));
      return;
    }
    queue.addToQueue(tracks);
    _queueChanged();
  }

  void removeUpcoming(UpcomingItem item) {
    queue.remove(item);
    _queueChanged();
  }

  void moveUpcoming(UpcomingSection section, int from, int to) {
    queue.move(section, from, to);
    _queueChanged();
  }

  List<Track> clearUpNext() {
    final out = queue.clearUpNext();
    _queueChanged();
    return out;
  }

  int removeDuplicates() {
    final n = queue.removeDuplicates();
    if (n > 0) _queueChanged();
    return n;
  }

  void clearQueue() {
    queue.clearUpcoming();
    _queueChanged();
  }

  void setShuffle(bool on) {
    queue.setShuffle(on);
    _queueChanged();
  }

  void cycleRepeat() => setRepeat(queue.repeat.next);

  void setRepeat(RepeatMode m) {
    queue.repeat = m;
    unawaited(_deck.setProperty('loop-file', m == RepeatMode.one ? 'inf' : 'no'));
    _queueChanged();
  }

  Future<void> setVolume(double v) async {
    _emit(_state.copyWith(volume: v.clamp(0, 100)));
    if (!_crossfading) await _deck.setVolume(_state.volume);
  }

  Future<void> setSpeed(double speed) async {
    final s = settings.sound.copyWith(speed: speed.clamp(0.5, 2));
    await settings.setSound(s);
  }

  Future<void> applySound() async {
    final s = settings.sound;
    _applySpeed(s);
    await _deck.applyChain(_chainFor(_currentGain));
    await _standby.applyChain(_chainFor(_standbyGain));
  }

  void _applySpeed(SoundSettings s) {
    for (final d in _decks) {
      unawaited(d.player.setRate(s.speed));
      unawaited(d.setProperty('audio-pitch-correction', s.preservePitch ? 'yes' : 'no'));
    }
    _emit(_state.copyWith(speed: s.speed));
  }

  /// Filters this device's player actually has (spec 04 §7).
  final FilterSupport _filters = FilterSupport.current(isLinux: Platform.isLinux);

  AudioChain _chainFor(double? loudnessDb) => buildAudioChain(
    settings.sound,
    trackGainDb: normalizationGainDb(loudnessDb: loudnessDb),
    support: _filters,
  );

  // ---------------------------------------------------- sleep and A–B

  void setSleepTimer(Duration? after, {bool endOfTrack = false}) {
    _sleepTimer?.cancel();
    if (after == null && !endOfTrack) {
      _emit(_state.copyWith(clearSleep: true));
      return;
    }
    if (endOfTrack) {
      _emit(_state.copyWith(sleepAtEndOfTrack: true));
      return;
    }
    final at = DateTime.now().add(after!);
    _emit(_state.copyWith(sleepAt: at));
    _sleepTimer = Timer(after, _sleepNow);
  }

  Future<void> _sleepNow() async {
    final fade = settings.get(Settings.sleepFadeSec);
    if (fade > 0 && _state.playing) {
      final start = _deck.volume;
      const steps = 20;
      for (var i = 1; i <= steps; i++) {
        await Future<void>.delayed(Duration(milliseconds: fade * 1000 ~/ steps));
        await _deck.setVolume(start * (1 - i / steps));
      }
    }
    await pause();
    await _deck.setVolume(_state.volume);
    _emit(_state.copyWith(clearSleep: true));
  }

  void setLoopPoint() {
    final p = _pos.position;
    if (_state.loopA == null) {
      _emit(_state.copyWith(loopA: p));
    } else if (_state.loopB == null && p > _state.loopA!) {
      _emit(_state.copyWith(loopB: p));
    } else {
      _emit(_state.copyWith(clearLoop: true));
    }
  }

  // ------------------------------------------------------------ internals

  Future<void> _startCurrent({bool play = true, Duration? start}) async {
    final t = queue.current;
    if (t == null) return;
    _cancelFade(goOn: false);
    final seq = ++_openSeq;
    _starting = true;
    _finishListen();
    _emit(
      _state.copyWith(
        track: t,
        buffering: true,
        clearError: true,
        clearLoop: true,
        duration: Duration(milliseconds: t.durationMs ?? 0),
      ),
    );
    _deckFailed = false;
    _pos = PositionState(start ?? Duration.zero, Duration.zero, Duration(milliseconds: t.durationMs ?? 0));
    _posCtrl.add(_pos);
    final watch = _startWatch = PlayStopwatch(t.id);
    _releasePrevious(t);
    try {
      // Deck housekeeping runs while the link resolves, not after it.
      final prep = Future.wait([_standby.stop(), _deck.setVolume(_state.volume), _deck.setProperty('loop-file', queue.repeat == RepeatMode.one ? 'inf' : 'no')]);
      final url = await locator.urlFor(t, playNow: true);
      watch.markResolved(url);
      await prep;
      if (seq != _openSeq) return;
      _currentGain = await locator.loudnessFor(t);
      await _deck.applyChain(_chainFor(_currentGain));
      await _deck.open(url, t.id, play: play, start: start);
      if (seq != _openSeq) return;
      _starting = false;
      _beginListen(t);
      unawaited(_refreshGaplessNext());
      _scheduleUpcoming(seq);
    } on AppFailure catch (e) {
      if (seq != _openSeq) return;
      _starting = false;
      Log.w('playback', 'cannot play ${t.id}', e);
      _emit(_state.copyWith(buffering: false, playing: false, error: e));
      _errorCtrl.add(e);
      if (settings.get(Settings.skipUnplayable) && (e is UnplayableFailure || e is RegionBlockedFailure || e is LocalFileMissingFailure)) {
        if (++_failStreak >= maxFailStreak) {
          _failStreak = 0;
          const f = PlaybackStoppedFailure('$maxFailStreak tracks unplayable in a row');
          _emit(_state.copyWith(error: f));
          _errorCtrl.add(f);
          return;
        }
        final n = queue.next(manual: true);
        _queueChanged();
        if (n != null) await _startCurrent(play: play);
      }
    }
  }

  /// Keeps mpv's gapless "next" entry equal to the queue's next track when
  /// crossfade is off (spec 04 §5).
  Future<void> _refreshGaplessNext() async {
    final cf = settings.get(Settings.crossfadeSec);
    final next = queue.peekNext();
    final wantGapless = cf == 0 || _sameAlbumInOrder(queue.current, next);
    if (_deck.trackId == null) return;
    if (!wantGapless || next == null || queue.repeat == RepeatMode.one) {
      if (_deck.nextTrackId != null) await _deck.setNext(null, null);
      return;
    }
    if (_deck.nextTrackId == next.id) return;
    try {
      final url = await locator.urlFor(next);
      await _deck.setNext(url, next.id);
    } on AppFailure catch (e) {
      Log.d('playback', 'gapless next not ready: $e');
    }
  }

  bool _sameAlbumInOrder(Track? a, Track? b) {
    if (!settings.get(Settings.gaplessAlbums) || a == null || b == null) return false;
    return a.albumId != null && a.albumId == b.albumId && a.trackNo != null && b.trackNo == a.trackNo! + 1;
  }

  Future<void> _onGaplessAdvance() async {
    if (_stopAfterFailures()) {
      // mpv already moved on to the prepared next file; halt it there.
      await _deck.stop();
      return;
    }
    final expected = _deck.nextTrackId;
    await _deck.promoteNext();
    final t = queue.next();
    if (t == null || t.id != expected) {
      // Queue changed under us; resync by starting the queue's track.
      _queueChanged();
      await _startCurrent();
      return;
    }
    _finishListen();
    _currentGain = await locator.loudnessFor(t);
    await _deck.applyChain(_chainFor(_currentGain));
    _emit(
      _state.copyWith(
        track: t,
        duration: Duration(milliseconds: t.durationMs ?? 0),
        clearLoop: true,
      ),
    );
    _beginListen(t);
    _queueChanged();
    unawaited(_warmUpcoming());
    _checkSleepEndOfTrack();
  }

  Future<void> _onTrackEnd() async {
    if (_stopAfterFailures()) return;
    if (_checkSleepEndOfTrack()) return;
    var t = queue.next();
    if (t == null) {
      // Similar songs may still be on their way, or did not come earlier.
      final seq = _openSeq;
      await _maybeAutoplay();
      if (seq != _openSeq) return;
      t = queue.next();
    }
    _queueChanged();
    if (t == null) {
      _finishListen();
      _emit(_state.copyWith(playing: false));
      return;
    }
    await _startCurrent();
  }

  /// Counts a failed open; after [maxFailStreak] in a row stops playback
  /// with a visible error. True when playback was stopped.
  bool _stopAfterFailures() {
    if (!_deckFailed) return false;
    _deckFailed = false;
    if (++_failStreak < maxFailStreak) return false;
    _failStreak = 0;
    const f = PlaybackStoppedFailure('$maxFailStreak tracks failed to open in a row');
    Log.w('playback', f.detail!);
    _emit(_state.copyWith(playing: false, buffering: false, error: f));
    _errorCtrl.add(f);
    return true;
  }

  bool _checkSleepEndOfTrack() {
    if (!_state.sleepAtEndOfTrack) return false;
    unawaited(pause());
    _emit(_state.copyWith(clearSleep: true));
    return true;
  }

  void _onPosition(int deck, Duration p) {
    if (deck != _active) return;
    final w = _startWatch;
    if (w != null && p > Duration.zero && w.trackId == _deck.trackId) {
      _startWatch = null;
      final t = w.finish();
      timings.add(t);
      Log.i('playback', 'start ${t.source.name} ${t.audible.inMilliseconds} ms (resolved ${t.resolved.inMilliseconds} ms)');
    }
    if (p > const Duration(seconds: 2)) {
      // The file is playing: any earlier error came from prefetching the
      // gapless next entry, not from this track.
      _failStreak = 0;
      _deckFailed = false;
    }
    final dur = _deck.player.state.duration;
    final buffered = _deck.player.state.buffer;
    _pos = PositionState(p, buffered, dur);
    final now = DateTime.now();
    if (now.difference(_lastPosEmit) >= const Duration(milliseconds: 250)) {
      _lastPosEmit = now;
      _posCtrl.add(_pos);
    }
    final l = _listen;
    if (l != null && l.sample(p, playing: _state.playing)) {
      final id = _historyId;
      if (id != null) unawaited(library.updateListen(id, msPlayed: l.msPlayed, counted: true));
    }
    final a = _state.loopA;
    final b = _state.loopB;
    if (a != null && b != null && p >= b) unawaited(_deck.player.seek(a));
    _maybeCrossfade(p, dur);
    if (dur > Duration.zero && dur - p <= const Duration(seconds: 30)) {
      final n = queue.peekNext();
      if (n != null && _prebuffered != n.id) {
        _prebuffered = n.id;
        unawaited(locator.prebuffer(n));
      }
    }
  }

  String? _prebuffered;

  void _maybeCrossfade(Duration p, Duration dur) {
    final cf = settings.get(Settings.crossfadeSec);
    if (cf <= 0 || _crossfading || _starting || _fadeFailed == _openSeq || !_state.playing || _state.sleepAtEndOfTrack || dur <= Duration.zero || queue.repeat == RepeatMode.one) return;
    // A song shorter than two fades would fade out while it fades in.
    final length = Duration(milliseconds: math.min(cf * 1000, dur.inMilliseconds ~/ 2));
    if (dur - p > length) return;
    final next = queue.peekNext();
    if (next == null || _sameAlbumInOrder(queue.current, next) || _deck.nextTrackId != null) return;
    unawaited(_crossfadeTo(next, length));
  }

  /// Equal-power crossfade (spec 04 §5): A = cos(t·π/2), B = sin(t·π/2).
  ///
  /// The two decks swap when the next song is open, so until then the old
  /// song may run out, and until the fade is over the new one may. Both
  /// endings are only noted while [_crossfading], and handled at the end.
  Future<void> _crossfadeTo(Track next, Duration length) async {
    final seq = ++_fadeSeq;
    bool stale() => seq != _fadeSeq;
    _crossfading = true;
    _endedInFade = false;
    try {
      final url = await locator.urlFor(next);
      final gain = await locator.loudnessFor(next);
      if (stale()) return;
      _standbyGain = gain;
      final out = _deck;
      final inn = _standby;
      await inn.applyChain(_chainFor(gain));
      await inn.setProperty('loop-file', 'no');
      await inn.setVolume(0);
      if (stale()) return;
      _deckFailed = false;
      await inn.open(url, next.id, play: _state.playing || _endedInFade);
      if (stale()) return;
      _endedInFade = false;
      // Switch the logical current track as soon as the fade starts.
      queue.next();
      _active = 1 - _active;
      _currentGain = gain;
      _finishListen();
      _emit(
        _state.copyWith(
          track: next,
          duration: Duration(milliseconds: next.durationMs ?? 0),
          buffering: false,
          clearLoop: true,
        ),
      );
      _beginListen(next);
      _queueChanged();
      unawaited(_warmUpcoming());
      const tick = Duration(milliseconds: 50);
      final steps = math.max(1, length.inMilliseconds ~/ tick.inMilliseconds);
      var i = 0;
      _fadeTimer = Timer.periodic(tick, (timer) {
        final t = (++i / steps).clamp(0.0, 1.0);
        final vol = _state.volume;
        unawaited(out.setVolume(vol * math.cos(t * math.pi / 2)));
        unawaited(inn.setVolume(vol * math.sin(t * math.pi / 2)));
        if (t >= 1 || _endedInFade) _cancelFade();
      });
    } on Object catch (e) {
      if (stale()) return;
      Log.w('playback', 'crossfade failed', e);
      // Not again for this song: it now ends normally, and what is next
      // starts, or is skipped, like without a crossfade.
      _fadeFailed = _openSeq;
      _cancelFade();
    }
  }

  int _fadeSeq = 0;
  int? _fadeFailed;
  bool _endedInFade = false;

  /// Ends a fade at once, finished or not: the current song at full volume,
  /// the other deck silent.
  void _cancelFade({bool goOn = true}) {
    if (!_crossfading) return;
    _fadeSeq++;
    _fadeTimer?.cancel();
    _fadeTimer = null;
    _crossfading = false;
    unawaited(_standby.stop());
    unawaited(_deck.setVolume(_state.volume));
    final ended = _endedInFade;
    _endedInFade = false;
    if (goOn && ended) unawaited(_onTrackEnd());
  }

  Future<void> _warmUpcoming() async {
    final up = queue.upcoming.take(2).map((u) => u.track).toList();
    for (final t in up) {
      unawaited(locator.warm(t));
    }
    // The very next song is fetched whole, so a skip plays from disk.
    if (up.isNotEmpty && _prebuffered != up.first.id) {
      _prebuffered = up.first.id;
      unawaited(locator.prebuffer(up.first));
    }
  }

  /// Warms what's coming once the user has settled on a song (OpenTune's
  /// 600 ms settle), so rapid skipping doesn't start a fetch per skip.
  void _scheduleUpcoming(int seq) {
    _settleTimer?.cancel();
    _settleTimer = Timer(const Duration(milliseconds: 600), () {
      if (seq == _openSeq) unawaited(_warmUpcoming());
    });
  }

  /// Stops background fetching of the song we just left, unless it's
  /// coming up again next.
  void _releasePrevious(Track now) {
    final prev = _fetchingId;
    _fetchingId = now.id;
    if (prev == null || prev == now.id) return;
    final next = queue.peekNext();
    if (next?.id == prev) return;
    locator.release(prev);
  }

  /// Adds similar songs when ≤ 2 tracks remain (spec 04 §4).
  Future<void> _maybeAutoplay() async {
    if (_radioLoading > 0 || !settings.get(Settings.autoplay)) return;
    if (queue.repeat != RepeatMode.off || queue.current == null) return;
    if (queue.remainingCount > 2) return;
    final ctx = queue.context;
    return _autoplayLoading ??= _fillAutoplay().whenComplete(() {
      _autoplayLoading = null;
      // Another queue took over meanwhile, and asked for nothing.
      if (!identical(queue.context, ctx)) unawaited(_maybeAutoplay());
    });
  }

  Future<void> _fillAutoplay() async {
    final ctx = queue.context;
    try {
      final more = await _similarTo(queue.current!);
      if (more.isEmpty || !identical(queue.context, ctx)) return;
      queue.setAutoplay([...queue.autoplay, ...more]);
      _queueChanged();
    } on AppFailure catch (e) {
      Log.i('playback', 'autoplay failed: $e');
    }
  }

  /// Up to 20 songs like [seed]: YouTube's radio without other versions of
  /// what you just heard, ranked by your taste, with artists spread out and
  /// nothing from the last three hours (plan D2).
  Future<List<Track>> _similarTo(Track seed) async {
    final played = queue.playedTracks;
    final vid = seed.videoId ?? played.reversed.firstWhere((t) => t.videoId != null, orElse: () => seed).videoId;
    if (vid == null) return const [];
    final profile = await taste?.profile().catchError((Object _) => TasteProfile.empty) ?? TasteProfile.empty;
    List<Track> fresh(List<Track> from) {
      final known = queue.knownIds();
      return withoutVersions(
        [
          for (final t in from)
            if (!known.contains(t.id)) t,
        ],
        heard: [...played, ...queue.upcoming.map((u) => u.track), seed],
        seed: seed,
      );
    }

    var more = fresh(await yt.radio(vid));
    if (more.isNotEmpty && more.length < 12) {
      // For some songs YouTube only knows a handful. Its best match knows more.
      final best = rankTracks(more, profile).firstOrNull?.videoId;
      try {
        if (best != null) more = fresh([...more, ...await yt.radio(best)]);
      } on AppFailure catch (e) {
        Log.d('playback', 'no second radio: $e');
      }
    }
    final after = [...played, seed];
    final ranked = rankTracks(more, profile, skipPlayedWithin: const Duration(hours: 3), after: after);
    // Heard them all lately: again is better than silence.
    return (ranked.isEmpty ? rankTracks(more, profile, after: after) : ranked).take(20).toList();
  }

  void _beginListen(Track t) {
    _listen = ListenTracker(t.durationMs);
    _historyId = null;
    if (settings.get(Settings.pauseHistory)) return;
    final ctx = queue.context;
    unawaited(library.startListen(t, contextType: ctx?.type, contextId: ctx?.id).then((id) => _historyId = id));
  }

  void _finishListen() {
    final l = _listen;
    final id = _historyId;
    if (l != null && id != null) {
      unawaited(library.updateListen(id, msPlayed: l.msPlayed, counted: l.counted));
    }
    _listen = null;
    _historyId = null;
  }

  // -------------------------------------------------------- persistence

  void _persistNow() {
    final j = queue.toJson()..['position'] = _pos.position.inMilliseconds;
    unawaited(db.kvSet('queue_state', jsonEncode(j)));
  }

  /// Snapshot for Connect handoff / "Continue on this device".
  Map<String, Object?> snapshot() => queue.toJson()..['position'] = _pos.position.inMilliseconds;

  Future<void> restoreSnapshot(Map<String, Object?> j, {bool play = true}) async {
    final q = PlayQueue.fromJson(j);
    if (q.current == null) return;
    _queue = q;
    _queueChanged();
    await _startCurrent(
      play: play,
      start: Duration(milliseconds: (j['position'] as num?)?.toInt() ?? 0),
    );
  }

  Future<void> _restore() async {
    final raw = await db.kvGet('queue_state');
    if (raw == null) return;
    try {
      final j = (jsonDecode(raw) as Map).cast<String, Object?>();
      final restored = PlayQueue.fromJson(j);
      if (restored.current == null) return;
      _queue = restored;
      _queueChanged();
      final pos = Duration(milliseconds: (j['position'] as num?)?.toInt() ?? 0);
      _emit(
        _state.copyWith(
          track: restored.current,
          duration: Duration(milliseconds: restored.current!.durationMs ?? 0),
        ),
      );
      _pos = PositionState(pos, Duration.zero, _state.duration);
      _posCtrl.add(_pos);
      _resumeAt = pos;
    } on Object catch (e) {
      Log.w('playback', 'restore failed', e);
    }
  }

  Duration? _resumeAt;
}
