import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../common/credits.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import 'controls.dart';
import 'devices_sheet.dart';

/// A soft colour from the current cover for the player bars, or null
/// before the palette is known / with cover tinting off.
final coverGlowProvider = Provider.family<Color?, Brightness>((ref, b) {
  final art = ref.watch(nowPlayingProvider.select((n) => n.art));
  ref.watch(settingsTickProvider);
  if (art == null || !ref.read(servicesProvider).settings.get(Settings.coverTint)) return null;
  final p = ref.watch(paletteProvider(art)).value;
  return p == null ? null : Color(p.tonal.get(b == Brightness.dark ? 30 : 86));
});

/// Frosted surface for the mini player and desktop player bar only
/// (spec 02 §1 rule 2). [glow] washes in the cover colour from the left.
class Frosted extends StatelessWidget {
  const Frosted({required this.child, this.radius = 0, this.border = true, this.glow, super.key});
  final Widget child;
  final double radius;
  final bool border;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final noBlur = MediaQuery.of(context).highContrast;
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: noBlur ? c.surface1 : c.surface1.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border(top: BorderSide(color: c.line)) : null,
      ),
      child: glow == null
          ? child
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [glow!.withValues(alpha: 0.75), glow!.withValues(alpha: 0.25), glow!.withValues(alpha: 0)],
                  stops: const [0, 0.3, 0.6],
                ),
              ),
              child: child,
            ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: noBlur ? box : BackdropFilter(filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24), child: box),
    );
  }
}

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({this.floating = true, super.key});
  final bool floating;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final np = ref.watch(nowPlayingProvider);
    if (np.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    final controls = PlayerControls(ref);
    final pos = ref.watch(nowPositionProvider).value?.$1 ?? Duration.zero;
    final frac = np.duration.inMilliseconds == 0 ? 0.0 : (pos.inMilliseconds / np.duration.inMilliseconds).clamp(0.0, 1.0);
    final content = SizedBox(
      height: Layout.miniPlayerHeight,
      child: Stack(
        children: [
          Row(
            children: [
              const SizedBox(width: Space.s),
              Hero(
                tag: 'player-art',
                child: ArtworkImage(url: np.art, size: 40),
              ),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      np.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodyStrong.copyWith(color: c.text1),
                    ),
                    if (np.remoteName == null && np.track != null)
                      CreditLine(
                        track: np.track!,
                        hideAlbum: true,
                        style: TypeScale.subhead.copyWith(color: c.text2),
                        linkColor: c.text1,
                      )
                    else
                      Text(
                        np.remoteName != null ? 'Playing on ${np.remoteName}' : np.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TypeScale.subhead.copyWith(color: np.remoteName != null ? c.accentText : c.text2),
                      ),
                  ],
                ),
              ),
              if (np.remoteName != null) Icon(YIcons.devicesActive, size: 20, color: c.accentText),
              YIconButton(icon: np.playing ? YIcons.pause : YIcons.play, label: np.playing ? 'Pause' : 'Play', onPressed: controls.toggle),
              YIconButton(icon: YIcons.next, label: 'Next', onPressed: controls.next),
              const SizedBox(width: Space.xs),
            ],
          ),
          Positioned(
            left: floating ? Radii.card : 0,
            right: floating ? Radii.card : 0,
            bottom: 0,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: frac,
              child: Container(height: 2, color: c.accentText),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: 'Mini player, ${np.title}',
      child: GestureDetector(
        onTap: context.openPlayer,
        onLongPress: () {
          HapticFeedback.lightImpact();
          showDevicesSheet(context);
        },
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) < -300) context.openPlayer();
        },
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v < -300) controls.next();
          if (v > 300) controls.previous();
        },
        child: floating
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.s),
                child: Frosted(radius: Radii.card, border: false, glow: ref.watch(coverGlowProvider(c.brightness)), child: content),
              )
            : Frosted(glow: ref.watch(coverGlowProvider(c.brightness)), child: content),
      ),
    );
  }
}

/// Desktop player bar, 84 px (spec 03 §9.6).
class PlayerBar extends ConsumerWidget {
  const PlayerBar({required this.onPanel, required this.panel, super.key});
  final void Function(String tab) onPanel;
  final String? panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final np = ref.watch(nowPlayingProvider);
    final st = ref.watch(playbackProvider).value;
    final controls = PlayerControls(ref);
    final liked = ref.watch(likedIdsProvider.select((s) => s.value?.contains(np.trackId) ?? false));
    final pos = ref.watch(nowPositionProvider).value;
    final w = MediaQuery.sizeOf(context).width;
    return Frosted(
      glow: ref.watch(coverGlowProvider(c.brightness)),
      child: SizedBox(
        height: Layout.playerBarHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          child: Row(
            children: [
              SizedBox(
                width: w * 0.26,
                child: np.isEmpty
                    ? const SizedBox.shrink()
                    : InkWell(
                        onTap: context.openPlayer,
                        child: Row(
                          children: [
                            Hero(
                              tag: 'player-art',
                              child: ArtworkImage(url: np.art, size: 56),
                            ),
                            const SizedBox(width: Space.m),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    np.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TypeScale.bodyStrong.copyWith(color: c.text1),
                                  ),
                                  if (np.remoteName == null && np.track != null)
                                    CreditLine(
                                      track: np.track!,
                                      style: TypeScale.subhead.copyWith(color: c.text2),
                                      linkColor: c.text1,
                                    )
                                  else
                                    Text(
                                      np.remoteName != null ? 'Playing on ${np.remoteName}' : np.artist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TypeScale.subhead.copyWith(color: c.text2),
                                    ),
                                ],
                              ),
                            ),
                            if (st?.track != null)
                              YIconButton(
                                icon: liked ? YIcons.liked : YIcons.like,
                                label: liked ? 'Unlike' : 'Like',
                                size: 20,
                                color: liked ? c.accentText : c.text2,
                                onPressed: () => ref.read(servicesProvider).library.setLiked(st!.track!, !liked),
                              ),
                          ],
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        YIconButton(
                          icon: YIcons.shuffle,
                          label: 'Shuffle',
                          size: 20,
                          selected: st?.shuffle ?? false,
                          color: (st?.shuffle ?? false) ? c.accentText : c.text2,
                          onPressed: () => controls.shuffle(!(st?.shuffle ?? false)),
                        ),
                        YIconButton(icon: YIcons.previous, label: 'Previous', size: 22, onPressed: controls.previous),
                        PlayButton(playing: np.playing, buffering: np.buffering, size: 40, onPressed: controls.toggle),
                        YIconButton(icon: YIcons.next, label: 'Next', size: 22, onPressed: controls.next),
                        YIconButton(
                          icon: st?.repeat == RepeatMode.one ? YIcons.repeatOne : YIcons.repeat,
                          label: 'Repeat',
                          size: 20,
                          color: st?.repeat == RepeatMode.off || st == null ? c.text2 : c.accentText,
                          onPressed: controls.cycleRepeat,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 28,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: ProgressBar(
                          position: pos?.$1 ?? Duration.zero,
                          buffered: pos?.$2 ?? Duration.zero,
                          duration: np.duration,
                          onSeek: controls.seek,
                          showTimes: false,
                          loopA: st?.loopA,
                          loopB: st?.loopB,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: w * 0.26,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    YIconButton(icon: panel == 'lyrics' ? YIcons.lyricsActive : YIcons.lyrics, label: 'Lyrics', size: 20, selected: panel == 'lyrics', onPressed: () => onPanel('lyrics')),
                    YIconButton(icon: YIcons.queue, label: 'Queue', size: 20, selected: panel == 'queue', onPressed: () => onPanel('queue')),
                    if (ref.watch(syncStatusProvider).value?.enabled ?? false)
                      YIconButton(
                        icon: np.remoteName != null ? YIcons.devicesActive : YIcons.devices,
                        label: 'Devices',
                        size: 20,
                        selected: np.remoteName != null,
                        onPressed: () => showDevicesSheet(context),
                      ),
                    YIconButton(icon: YIcons.studio, label: 'Studio', size: 20, selected: panel == 'studio', onPressed: () => onPanel('studio')),
                    const _Volume(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Volume extends ConsumerStatefulWidget {
  const _Volume();

  @override
  ConsumerState<_Volume> createState() => _VolumeState();
}

class _VolumeState extends ConsumerState<_Volume> {
  double? _beforeMute;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final v = ref.watch(playbackProvider.select((s) => s.value?.volume ?? 100));
    final controls = PlayerControls(ref);
    return Listener(
      onPointerSignal: (e) {
        if (e is PointerScrollEvent) controls.setVolume((v - e.scrollDelta.dy.sign * 5).clamp(0, 100));
      },
      child: Row(
        children: [
          YIconButton(
            icon: v == 0 ? YIcons.mute : YIcons.volume,
            label: v == 0 ? 'Unmute' : 'Mute',
            size: 20,
            color: c.text2,
            onPressed: () {
              if (v == 0) {
                controls.setVolume(_beforeMute ?? 80);
              } else {
                _beforeMute = v;
                controls.setVolume(0);
              }
            },
          ),
          SizedBox(
            width: 96,
            child: Semantics(
              label: 'Volume',
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(trackHeight: 4, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
                child: Slider(value: v, max: 100, onChanged: controls.setVolume),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
