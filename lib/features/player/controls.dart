import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/toast.dart';

/// Transport intents that go to this device or, in remote mode, to the
/// targeted device over Connect (spec 07 §6.4).
class PlayerControls {
  PlayerControls(this.ref);
  final WidgetRef ref;

  String? get _target => ref.read(targetDeviceProvider).value;
  bool get remote => _target != null;

  Future<void> _remote(String type, [Map<String, Object?> args = const {}]) async {
    final c = ref.read(servicesProvider).connect;
    final ok = await c.send(type, args);
    if (!ok) showToast("Couldn't reach ${c.targetDevice?.name ?? 'that device'}.");
  }

  Future<void> toggle() => remote ? _remote('toggle') : ref.read(servicesProvider).player.toggle();
  Future<void> retry() => ref.read(servicesProvider).player.retry();
  Future<void> next() => remote ? _remote('next') : ref.read(servicesProvider).player.next();
  Future<void> previous() => remote ? _remote('previous') : ref.read(servicesProvider).player.previous();
  Future<void> seek(Duration d) => remote ? _remote('seek', {'ms': d.inMilliseconds}) : ref.read(servicesProvider).player.seek(d);

  Future<void> seekBy(int sign) {
    final s = ref.read(servicesProvider);
    return s.player.seekBy(sign * s.settings.get(Settings.seekSec));
  }

  Future<void> setVolume(double v) => remote ? _remote('setVolume', {'volume': v}) : ref.read(servicesProvider).player.setVolume(v);

  void shuffle(bool on) => remote ? unawaited(_remote('setShuffle', {'on': on})) : ref.read(servicesProvider).player.setShuffle(on);

  void cycleRepeat() {
    final s = ref.read(servicesProvider);
    if (remote) {
      final cur = s.connect.targetDevice?.repeat ?? 'off';
      final next = RepeatMode.values.byName(cur).next;
      unawaited(_remote('setRepeat', {'mode': next.name}));
    } else {
      s.player.cycleRepeat();
    }
  }
}

/// What the mini/full player shows: this device or the remote target.
class NowPlaying {
  const NowPlaying({required this.title, required this.artist, required this.art, required this.playing, required this.duration, this.trackId, this.track, this.remoteName, this.buffering = false});
  final String? trackId;

  /// The local track (null for a remote device), for clickable credits.
  final Track? track;
  final String title;
  final String artist;
  final String? art;
  final bool playing;
  final bool buffering;
  final Duration duration;
  final String? remoteName;
  bool get isEmpty => trackId == null;
}

final nowPlayingProvider = Provider<NowPlaying>((ref) {
  final target = ref.watch(targetDeviceProvider).value;
  if (target != null) {
    final d = ref.watch(devicesProvider).value?.where((x) => x.id == target).firstOrNull;
    final t = d?.track;
    return NowPlaying(
      trackId: t?['id'] as String?,
      title: t?['title'] as String? ?? 'Nothing playing',
      artist: t?['artists'] as String? ?? '',
      art: t?['art'] as String?,
      playing: d?.playing ?? false,
      duration: Duration(milliseconds: d?.durationMs ?? 0),
      remoteName: d?.name ?? 'another device',
    );
  }
  final s = ref.watch(playbackProvider).value;
  final t = s?.track;
  return NowPlaying(
    trackId: t?.id,
    track: t,
    title: t?.title ?? 'Nothing playing',
    artist: t?.artistLine ?? '',
    art: t?.artworkUrl,
    playing: s?.playing ?? false,
    buffering: s?.buffering ?? false,
    duration: s?.duration ?? Duration.zero,
  );
});

/// Position for the visible player (remote positions are interpolated).
final nowPositionProvider = StreamProvider<(Duration, Duration)>((ref) {
  final target = ref.watch(targetDeviceProvider).value;
  if (target != null) {
    return Stream.periodic(const Duration(milliseconds: 250), (_) {
      final d = ref.read(devicesProvider).value?.where((x) => x.id == target).firstOrNull;
      return (d?.position ?? Duration.zero, Duration.zero);
    });
  }
  final p = ref.watch(servicesProvider).player;
  return Stream.multi((ctrl) {
    ctrl.add((p.position.position, p.position.buffered));
    final sub = p.positions.listen((x) => ctrl.add((x.position, x.buffered)));
    ctrl.onCancel = sub.cancel;
  });
});
