import 'dart:async';

import 'package:smtc_windows/smtc_windows.dart';

import '../../audio/playback_controller.dart';
import '../../audio/queue.dart' as q;

/// Windows System Media Transport Controls (spec 04 §16).
class SmtcAdapter {
  SmtcAdapter(this.player);
  final PlaybackController player;
  SMTCWindows? _smtc;
  final _subs = <StreamSubscription<Object?>>[];
  String? _trackId;
  DateTime _lastTimeline = DateTime(0);

  Future<void> start() async {
    await SMTCWindows.initialize();
    final s = SMTCWindows(config: const SMTCConfig(playEnabled: true, pauseEnabled: true, nextEnabled: true, prevEnabled: true, stopEnabled: false, fastForwardEnabled: false, rewindEnabled: false));
    _smtc = s;
    _subs
      ..add(
        s.buttonPressStream.listen((b) {
          switch (b) {
            case PressedButton.play:
              unawaited(player.play());
            case PressedButton.pause:
              unawaited(player.pause());
            case PressedButton.next:
              unawaited(player.next());
            case PressedButton.previous:
              unawaited(player.previous());
            default:
          }
        }),
      )
      ..add(s.shuffleChangeStream.listen(player.setShuffle))
      ..add(
        s.repeatModeChangeStream.listen(
          (m) => player.setRepeat(switch (m) {
            RepeatMode.track => q.RepeatMode.one,
            RepeatMode.list => q.RepeatMode.all,
            RepeatMode.none => q.RepeatMode.off,
          }),
        ),
      )
      ..add(player.states.listen((_) => unawaited(_update())))
      ..add(
        player.positions.listen((p) {
          if (DateTime.now().difference(_lastTimeline) < const Duration(seconds: 1)) return;
          _lastTimeline = DateTime.now();
          unawaited(s.updateTimeline(PlaybackTimeline(startTimeMs: 0, endTimeMs: p.duration.inMilliseconds, positionMs: p.position.inMilliseconds)));
        }),
      );
  }

  Future<void> _update() async {
    final s = _smtc;
    if (s == null) return;
    final st = player.state;
    final t = st.track;
    if (t?.id != _trackId) {
      _trackId = t?.id;
      if (t != null) {
        await s.updateMetadata(MusicMetadata(title: t.title, artist: t.artistLine, album: t.albumTitle, thumbnail: t.artworkUrl));
      }
    }
    await s.setPlaybackStatus(
      t == null
          ? PlaybackStatus.stopped
          : st.playing
          ? PlaybackStatus.playing
          : PlaybackStatus.paused,
    );
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await _smtc?.dispose();
  }
}
