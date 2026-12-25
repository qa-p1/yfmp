import 'dart:async';
import 'dart:io';

import 'package:media_kit/media_kit.dart';

import '../../core/logging/log.dart';
import 'filter_chain.dart';

/// One libmpv player (spec 05 §4.2). The controller owns two for
/// crossfades; each can hold the current track plus a gapless "next".
class Deck {
  Deck(this.name)
    : player = Player(
        configuration: const PlayerConfiguration(title: 'YFMP', logLevel: MPVLogLevel.warn, bufferSize: 8 * 1024 * 1024),
      ) {
    _errorSub = player.stream.error.listen(_onError);
  }

  /// mpv's error when the `af` chain can't be built. The song then never
  /// starts: no audio, no error to the queue, 0:00 forever.
  static bool isFilterError(String e) => e.contains('Audio filter');

  /// Set once any deck's filter chain failed: later chains are ignored so
  /// every song plays, just without those effects.
  static bool filtersBroken = false;

  final String name;
  final Player player;
  String? trackId;
  String? nextTrackId;
  double _volume = 100;
  double _gainDb = 0;
  bool _mono = false;
  bool _configured = false;
  String? _url;
  String? get url => _url;
  String? _nextUrl;
  late final StreamSubscription<String> _errorSub;

  NativePlayer? get _native => player.platform is NativePlayer ? player.platform! as NativePlayer : null;

  Future<void> configure() async {
    if (_configured) return;
    _configured = true;
    final n = _native;
    if (n == null) return;
    for (final (k, v) in [
      ('vid', 'no'),
      ('audio-display', 'no'),
      ('gapless-audio', 'weak'),
      ('prefetch-playlist', 'yes'),
      ('cache', 'yes'),
      ('demuxer-max-bytes', '33554432'),
      ('demuxer-readahead-secs', '30'),
      ('audio-client-name', 'YFMP'),
      ('cache-pause-initial', 'no'),
      ('ytdl', 'no'),
      // Headless test runs (CI, xvfb) have no sound card; mpv would end
      // every file at once. YFMP_AUDIO_OUT=null plays silently in real time.
      if (Platform.environment['YFMP_AUDIO_OUT'] case final ao? when ao.isNotEmpty) ('ao', ao),
    ]) {
      try {
        await n.setProperty(k, v);
      } on Object catch (e) {
        Log.w('deck', '$name: property $k failed', e);
      }
    }
  }

  Future<void> setProperty(String k, String v) async {
    try {
      await _native?.setProperty(k, v);
    } on Object catch (e) {
      Log.w('deck', '$name: $k=$v failed', e);
    }
  }

  Future<void> setFilter(String af) => setProperty('af', filtersBroken ? '' : af);

  /// Applies a song's sound settings: filters, volume gain and downmix.
  Future<void> applyChain(AudioChain c) async {
    await setFilter(c.af);
    if (c.mono != _mono) {
      _mono = c.mono;
      await setProperty('audio-channels', c.mono ? 'mono' : 'auto-safe');
    }
    if (c.gainDb != _gainDb) {
      _gainDb = c.gainDb;
      await _applyVolume();
    }
  }

  /// With [volume] the deck was silent for the song before, and is heard
  /// again only when that one is gone.
  Future<void> open(String url, String trackId, {bool play = true, Duration? start, double? volume}) => _serial(() async {
    if (volume != null) {
      await player.stop();
      await setVolume(volume);
    }
    this.trackId = trackId;
    nextTrackId = null;
    _nextUrl = null;
    _url = url;
    await player.open(Media(url, start: start), play: play);
  });

  /// A filter chain mpv couldn't build: drop the filters and open the song
  /// again where it was, so it plays without them.
  Future<void> _onError(String e) async {
    if (!isFilterError(e)) return;
    final url = _url;
    if (!filtersBroken) Log.w('deck', '$name: sound effects unavailable on this device, playing without them');
    filtersBroken = true;
    await setProperty('af', '');
    if (url == null || trackId == null) return;
    final at = player.state.position;
    try {
      await player.open(Media(url, start: at > Duration.zero ? at : null), play: player.state.playing);
    } on Object catch (err) {
      Log.w('deck', '$name: reopen after filter failure failed', err);
    }
  }

  /// Appends a gapless next item (replacing any previous one).
  Future<void> setNext(String? url, String? trackId) => _serial(() async {
    nextTrackId = trackId;
    _nextUrl = url;
    // Re-read the playlist before each removal: an open or a promote can
    // change it while we wait, and a stale index threw a RangeError.
    while (true) {
      final st = player.state.playlist;
      if (st.medias.length <= st.index + 1) break;
      if (!await _remove(st.medias.length - 1)) break;
    }
    if (url != null) await player.add(Media(url));
  });

  /// After mpv moved to the gapless next entry: drop the finished one.
  Future<void> promoteNext() => _serial(() async {
    trackId = nextTrackId;
    nextTrackId = null;
    _url = _nextUrl;
    _nextUrl = null;
    while (true) {
      final st = player.state.playlist;
      if (st.index <= 0 || st.medias.isEmpty) break;
      if (!await _remove(0)) break;
    }
  });

  Future<bool> _remove(int i) async {
    try {
      await player.remove(i);
      return true;
    } on Object catch (e) {
      Log.d('deck', '$name: remove $i skipped: $e');
      return false;
    }
  }

  /// Runs playlist edits one at a time.
  Future<void> _serial(Future<void> Function() body) {
    final run = _queue.then((_) => body());
    _queue = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<void> _queue = Future.value();

  double get volume => _volume;

  Future<void> setVolume(double v) async {
    _volume = v.clamp(0, 100);
    await _applyVolume();
  }

  Future<void> _applyVolume() => player.setVolume(mpvVolumeFor(_volume, _gainDb));

  /// In line with [open], so a stop that comes after an open wins.
  Future<void> stop() => _serial(() async {
    trackId = null;
    nextTrackId = null;
    _url = null;
    await player.stop();
  });

  Future<void> dispose() async {
    await _errorSub.cancel();
    await player.dispose();
  }
}
