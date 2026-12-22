import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;

import '../../app/providers.dart';
import '../../core/design/glass.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../common/art_glow.dart';
import '../common/credits.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import 'controls.dart';
import 'devices_sheet.dart';

/// Floating player surface (mini player, desktop player bar): solid card
/// with a hairline border and a soft shadow, like ANM.
/// No gradients: Impeller on Linux draws fades with hard edges.
class Frosted extends StatelessWidget {
  const Frosted({required this.child, this.radius = 0, this.border = true, this.floating = false, super.key});
  final Widget child;
  final double radius;
  final bool border;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Opaque on purpose: a backdrop blur is recomputed on every frame
    // anything behind it moves, which made scrolling stutter.
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(radius),
        border: floating ? Border.all(color: c.line) : (border ? Border(top: BorderSide(color: c.line)) : null),
      ),
      child: child,
    );
    final clipped = ClipRRect(borderRadius: BorderRadius.circular(radius), child: box);
    if (!floating) return RepaintBoundary(child: clipped);
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: c.isDark ? 0.5 : 0.14),
              blurRadius: 28,
              spreadRadius: -10,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: clipped,
      ),
    );
  }
}

class _MiniPlayButton extends StatelessWidget {
  const _MiniPlayButton({required this.playing, required this.buffering, required this.onPressed});
  final bool playing;
  final bool buffering;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Play',
      child: SizedBox.square(
        dimension: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (buffering)
              SizedBox.square(
                dimension: 44,
                child: CircularProgressIndicator(strokeWidth: 2, color: c.accentText, backgroundColor: c.accentText.withValues(alpha: 0.18)),
              ),
            Material(
              color: c.text1,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: 38,
                  child: Padding(
                    padding: EdgeInsets.only(left: playing ? 0 : 2),
                    child: Icon(playing ? YIcons.pause : YIcons.play, size: 20, color: c.bg),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Plain play/pause glyph for the glass capsule, with the buffering ring.
class _GlassPlayButton extends StatelessWidget {
  const _GlassPlayButton({required this.playing, required this.buffering, required this.onPressed});
  final bool playing;
  final bool buffering;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      alignment: Alignment.center,
      children: [
        if (buffering)
          IgnorePointer(
            child: SizedBox.square(
              dimension: 36,
              child: CircularProgressIndicator(strokeWidth: 2, color: c.text1.withValues(alpha: 0.7), backgroundColor: c.text1.withValues(alpha: 0.12)),
            ),
          ),
        YIconButton(icon: playing ? YIcons.pause : YIcons.play, label: playing ? 'Pause' : 'Play', color: c.text1, onPressed: onPressed),
      ],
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
    final failed = ref.watch(playbackProvider.select((s) => s.value?.error != null));
    final content = MediaQuery.withClampedTextScaling(
      maxScaleFactor: Layout.barMaxTextScale,
      child: SizedBox(
        height: Layout.miniPlayerHeight,
        child: Stack(
          children: [
            Row(
              children: [
                const SizedBox(width: Space.s),
                Hero(
                  tag: 'player-art',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Radii.art),
                      boxShadow: [BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Opacity(
                      opacity: np.buffering ? 0.6 : 1,
                      child: ArtworkImage(url: np.art, size: 46, radius: 11),
                    ),
                  ),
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
                        style: TypeScale.bodyStrong.copyWith(color: c.text1, letterSpacing: -0.1),
                      ),
                      const SizedBox(height: 1),
                      if (failed && np.remoteName == null)
                        Text(
                          "Couldn't play · tap play to retry",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TypeScale.subhead.copyWith(color: c.danger),
                        )
                      else if (np.remoteName == null && np.track != null)
                        CreditLine(
                          underlined: true,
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
                if (floating)
                  _GlassPlayButton(playing: np.playing, buffering: np.buffering && !failed, onPressed: controls.toggle)
                else
                  _MiniPlayButton(playing: np.playing, buffering: np.buffering && !failed, onPressed: controls.toggle),
                YIconButton(icon: YIcons.next, label: 'Next', color: c.text1, onPressed: controls.next),
                const SizedBox(width: Space.xs),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _MiniProgress(duration: np.duration, thick: floating),
            ),
          ],
        ),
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
                padding: const EdgeInsets.symmetric(horizontal: Space.m),
                child: Glass(radius: 22, child: content),
              )
            : Frosted(child: content),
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
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth / 0.8;
        return Frosted(
          floating: true,
          radius: Radii.sheet,
          child: SizedBox(
            height: Layout.playerBarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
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
                                  child: ArtworkImage(url: np.art, size: 52, radius: Radii.art),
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
                                          underlined: true,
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
                                    haptic: true,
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
                            const SizedBox(width: Space.xs),
                            _MiniPlayButton(playing: np.playing, buffering: np.buffering, onPressed: controls.toggle),
                            const SizedBox(width: Space.xs),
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
                        _BarProgress(duration: np.duration, loopA: st?.loopA, loopB: st?.loopB, onSeek: controls.seek),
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
      },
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

/// Hairline progress under the mini player. Only this rebuilds on position
/// ticks, not the whole player.
class _MiniProgress extends ConsumerWidget {
  const _MiniProgress({required this.duration, this.thick = false});
  final Duration duration;

  /// The floating capsule's 3 px bar in the cover's colour.
  final bool thick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final pos = ref.watch(nowPositionProvider).value?.$1 ?? Duration.zero;
    final frac = duration.inMilliseconds == 0 ? 0.0 : (pos.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
    final h = thick ? 3.0 : 2.0;
    final glow = thick ? ref.watch(glowColorsProvider)?.first : null;
    final fill = glow == null ? c.accentText : Color.lerp(glow, const Color(0xFFFFFFFF), 0.3)!;
    return Stack(
      children: [
        Container(height: h, color: c.text1.withValues(alpha: 0.08)),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: frac,
          child: Container(
            height: h,
            decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(1)),
          ),
        ),
      ],
    );
  }
}

/// Times and seek bar of the desktop player bar; the only part that
/// rebuilds on position ticks.
class _BarProgress extends ConsumerWidget {
  const _BarProgress({required this.duration, required this.onSeek, this.loopA, this.loopB});
  final Duration duration;
  final ValueChanged<Duration> onSeek;
  final Duration? loopA;
  final Duration? loopB;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final pos = ref.watch(nowPositionProvider).value;
    return SizedBox(
      height: 28,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(
                formatClock(pos?.$1 ?? Duration.zero),
                textAlign: TextAlign.right,
                style: TypeScale.time.copyWith(color: c.text2),
              ),
            ),
            const SizedBox(width: Space.s),
            Expanded(
              child: ProgressBar(
                position: pos?.$1 ?? Duration.zero,
                buffered: pos?.$2 ?? Duration.zero,
                duration: duration,
                onSeek: onSeek,
                showTimes: false,
                loopA: loopA,
                loopB: loopB,
              ),
            ),
            const SizedBox(width: Space.s),
            SizedBox(
              width: 44,
              child: Text(duration > Duration.zero ? formatClock(duration) : '--:--', style: TypeScale.time.copyWith(color: c.text2)),
            ),
          ],
        ),
      ),
    );
  }
}
