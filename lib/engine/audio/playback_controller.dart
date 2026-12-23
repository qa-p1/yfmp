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
  bool _autoplayLoading = false;
  int _openSeq = 0;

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
          if (i == _active && !_crossfading) _emit(_state.copyWith(playing: p));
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
          if (c && i == _active && !_crossfading) unawaited(_onTrackEnd());
        }),
      )
      ..add(
        s.playlist.listen((pl) {
          if (i == _active && pl.index > 0 && d.nextTrackId != null) unawaited(_onGaplessAdvance());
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

  /// Starts a radio from a track (watch-next queue).
  Future<void> startRadio(Track seed) async {
    await playContext(QueueContext(type: 'radio', id: seed.id, title: seed.title), [seed]);
    final vid = seed.videoId;
    if (vid == null) return;
    final ctx = queue.context;
    try {
      final radio = await yt.radio(vid);
      // Something else started playing while the radio loaded: leave that
      // queue alone instead of adding this radio's songs to it.
      if (!identical(queue.context, ctx)) return;
      queue.addToQueue(radio.where((t) => t.id != seed.id).toList());
      _queueChanged();
    } on AppFailure catch (e) {
      if (identical(queue.context, ctx)) _errorCtrl.add(e);
    }
  }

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

  Future<void> pause() => _deck.player.pause();

  /// Opens the current song again from the start (Retry after a failure).
  Future<void> retry() {
    _failStreak = 0;
    return _startCurrent();
  }

  Future<void> toggle() => _state.playing ? pause() : play();

  Future<void> next() async {
    _cancelFade();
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
    _cancelFade();
    if (_pos.position > const Duration(seconds: 3) || queue.historyLength == 0) {
      await seek(Duration.zero);
      return;
    }
    queue.previous();
    _queueChanged();
    await _startCurrent();
  }

  Future<void> seek(Duration to) async {
    _cancelFade();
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
    _cancelFade();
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
    final seq = ++_openSeq;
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
      _beginListen(t);
      unawaited(_refreshGaplessNext());
      _scheduleUpcoming(seq);
    } on AppFailure catch (e) {
      if (seq != _openSeq) return;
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
    final t = queue.next();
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
    if (cf <= 0 || _crossfading || dur <= Duration.zero || queue.repeat == RepeatMode.one) return;
    if (dur - p > Duration(seconds: cf)) return;
    final next = queue.peekNext();
    if (next == null || _sameAlbumInOrder(queue.current, next) || _deck.nextTrackId != null) return;
    unawaited(_crossfadeTo(next, Duration(seconds: cf)));
  }

  /// Equal-power crossfade (spec 04 §5): A = cos(t·π/2), B = sin(t·π/2).
  Future<void> _crossfadeTo(Track next, Duration length) async {
    _crossfading = true;
    try {
      final url = await locator.urlFor(next);
      _standbyGain = await locator.loudnessFor(next);
      await _standby.applyChain(_chainFor(_standbyGain));
      await _standby.setVolume(0);
      await _standby.open(url, next.id);
      final out = _deck;
      final inn = _standby;
      final vol = _state.volume;
      const tick = Duration(milliseconds: 50);
      final steps = math.max(1, length.inMilliseconds ~/ tick.inMilliseconds);
      var i = 0;
      final done = Completer<void>();
      _fadeTimer = Timer.periodic(tick, (timer) {
        i++;
        final t = (i / steps).clamp(0.0, 1.0);
        unawaited(out.setVolume(vol * math.cos(t * math.pi / 2)));
        unawaited(inn.setVolume(vol * math.sin(t * math.pi / 2)));
        if (t >= 1) {
          timer.cancel();
          done.complete();
        }
      });
      // Switch the logical current track as soon as the fade starts.
      queue.next();
      _active = 1 - _active;
      _currentGain = _standbyGain;
      _finishListen();
      _emit(
        _state.copyWith(
          track: next,
          duration: Duration(milliseconds: next.durationMs ?? 0),
          playing: true,
          clearLoop: true,
        ),
      );
      _beginListen(next);
      _queueChanged();
      await done.future;
      await out.stop();
      await inn.setVolume(vol);
    } on AppFailure catch (e) {
      Log.w('playback', 'crossfade failed', e);
    } finally {
      _crossfading = false;
      _fadeTimer = null;
    }
  }

  void _cancelFade() {
    final t = _fadeTimer;
    if (t == null) return;
    t.cancel();
    _fadeTimer = null;
    _crossfading = false;
    unawaited(_standby.stop());
    unawaited(_deck.setVolume(_state.volume));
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

  /// Autoplay radio when ≤ 2 tracks remain (spec 04 §4).
  Future<void> _maybeAutoplay() async {
    if (_autoplayLoading || !settings.get(Settings.autoplay)) return;
    if (queue.repeat != RepeatMode.off || queue.current == null) return;
    if (queue.remainingCount > 2 || queue.autoplay.isNotEmpty) return;
    final seed = queue.current!;
    final vid = seed.videoId ?? queue.playedTracks.reversed.firstWhere((t) => t.videoId != null, orElse: () => seed).videoId;
    if (vid == null) return;
    _autoplayLoading = true;
    try {
      final radio = await yt.radio(vid);
      final known = queue.knownIds();
      final keys = {
        for (final t in [...queue.playedTracks, ...queue.upcoming.map((u) => u.track), seed]) _versionKey(t),
      };
      final fresh = <Track>[];
      for (final t in radio) {
        if (known.contains(t.id) || !keys.add(_versionKey(t))) continue;
        fresh.add(t);
      }
      // Ranked by your taste, with artists spread out and nothing from the
      // last three hours (plan D2). Without taste, the radio order stays.
      final profile = await taste?.profile().catchError((Object _) => TasteProfile.empty) ?? TasteProfile.empty;
      final ranked = rankTracks(fresh, profile, skipPlayedWithin: const Duration(hours: 3), after: [...queue.playedTracks, seed]);
      queue.setAutoplay(ranked.take(20).toList());
      _queueChanged();
    } on AppFailure catch (e) {
      Log.i('playback', 'autoplay failed: $e');
    } finally {
      _autoplayLoading = false;
    }
  }

  static final _versionNoise = RegExp(r'\s*[\(\[][^\)\]]*(remaster|live|lyric|official|video|audio|version|edit)[^\)\]]*[\)\]]', caseSensitive: false);

  static String _versionKey(Track t) => '${t.title.replaceAll(_versionNoise, '').toLowerCase().trim()}|${(t.primaryArtist ?? '').toLowerCase()}';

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
