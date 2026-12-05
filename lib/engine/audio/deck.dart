import 'dart:async';
import 'dart:io';

import 'package:media_kit/media_kit.dart';

import '../../core/logging/log.dart';

/// One libmpv player (spec 05 §4.2). The controller owns two for
/// crossfades; each can hold the current track plus a gapless "next".
class Deck {
  Deck(this.name)
    : player = Player(
        configuration: const PlayerConfiguration(title: 'YFMP', logLevel: MPVLogLevel.warn, bufferSize: 8 * 1024 * 1024),
      );

  final String name;
  final Player player;
  String? trackId;
  String? nextTrackId;
  double _volume = 100;
  bool _configured = false;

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

  Future<void> setFilter(String af) => setProperty('af', af);

  Future<void> open(String url, String trackId, {bool play = true, Duration? start}) async {
    this.trackId = trackId;
    nextTrackId = null;
    await player.open(Media(url, start: start), play: play);
  }

  /// Appends a gapless next item (replacing any previous one).
  Future<void> setNext(String? url, String? trackId) async {
    final st = player.state.playlist;
    if (st.medias.length > st.index + 1) {
      for (var i = st.medias.length - 1; i > st.index; i--) {
        await player.remove(i);
      }
    }
    nextTrackId = trackId;
    if (url != null) await player.add(Media(url));
  }

  /// After mpv moved to the gapless next entry: drop the finished one.
  Future<void> promoteNext() async {
    trackId = nextTrackId;
    nextTrackId = null;
    final st = player.state.playlist;
    if (st.index > 0) {
      for (var i = st.index - 1; i >= 0; i--) {
        await player.remove(i);
      }
    }
  }

  double get volume => _volume;

  Future<void> setVolume(double v) async {
    _volume = v.clamp(0, 100);
    await player.setVolume(_volume);
  }

  Future<void> stop() async {
    trackId = null;
    nextTrackId = null;
    await player.stop();
  }

  Future<void> dispose() => player.dispose();
}
