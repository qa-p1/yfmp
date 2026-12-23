import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/colors.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/pressable.dart';
import '../../engine/models.dart';
import 'credits.dart';
import 'menus.dart';
import 'play_intent.dart';
import 'toast.dart';

/// Three bars that dance while the song plays and rest low when paused:
/// the mark on the song that's playing.
class GrooveMarker extends StatefulWidget {
  const GrooveMarker({this.size = 14, this.playing = true, this.color, super.key});

  /// Height of the tallest bar; the marker is as wide as it is tall.
  final double size;
  final bool playing;
  final Color? color;

  @override
  State<GrooveMarker> createState() => _GrooveMarkerState();
}

class _GrooveMarkerState extends State<GrooveMarker> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  void _sync() {
    if (widget.playing && !context.reduceMotion) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GrooveMarker old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.playing ? 'Now playing' : 'Paused',
    // Own layer: the bars must not repaint the whole list.
    child: RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.playing && !context.reduceMotion ? 1 : 0),
        duration: const Duration(milliseconds: 320),
        // Eases the bars between dancing and resting instead of snapping.
        builder: (_, energy, _) => AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(
            size: Size.square(widget.size),
            painter: GroovePainter(t: _c.value, energy: energy, color: widget.color ?? context.colors.accentText),
          ),
        ),
      ),
    ),
  );
}

/// Paints the now-playing bars. [t] runs 0 to 1 and loops; [energy] is
/// 1 while playing and 0 at rest.
class GroovePainter extends CustomPainter {
  GroovePainter({required this.t, required this.energy, required this.color});
  final double t;
  final double energy;
  final Color color;

  /// Height of bar [i] as a share of the tallest, for a time and energy.
  static double barHeight(int i, double t, double energy) {
    const rest = [0.35, 0.6, 0.45];
    const speed = [3.0, 4.0, 5.0];
    const phase = [0.0, 1.7, 3.1];
    final wave = 0.5 + 0.5 * math.sin(t * 2 * math.pi * speed[i] + phase[i]);
    return rest[i] + (0.3 + 0.7 * wave - rest[i]) * energy;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 5;
    final p = Paint()..color = color;
    for (var i = 0; i < 3; i++) {
      final h = (size.height * barHeight(i, t, energy)).clamp(w, size.height);
      final x = w * (i * 2);
      canvas.drawRRect(RRect.fromLTRBR(x, size.height - h, x + w, size.height, Radius.circular(w / 2)), p);
    }
  }

  @override
  bool shouldRepaint(GroovePainter old) => old.t != t || old.energy != energy || old.color != color;
}

/// Song row (spec 02 §8 `TrackRow`): art or index, title, explicit badge,
/// subtitle, download state, Groove marker, like + more.
class TrackRow extends ConsumerWidget {
  const TrackRow({
    required this.track,
    required this.onTap,
    this.index,
    this.subtitle,
    this.showArt = true,
    this.dense = false,
    this.onRemoveFromPlaylist,
    this.trailing,
    this.dimmed = false,
    this.card = false,
    this.currentColor,
    this.mutedColor,
    this.inset = true,
    super.key,
  });

  final Track track;
  final VoidCallback onTap;
  final int? index;
  final String? subtitle;
  final bool showArt;
  final bool dense;
  final VoidCallback? onRemoveFromPlaylist;
  final Widget? trailing;
  final bool dimmed;

  /// ANM-style bordered card (Home shelves) instead of a plain list row.
  final bool card;

  /// Title colour while this song plays. The accent by default; over a
  /// cover-tinted background (the queue) the accent can vanish, so the
  /// player passes its own text colour.
  final Color? currentColor;

  /// Colour of the subtitle and icons; the theme's second text colour by
  /// default. Over a cover-tinted background the player passes its own.
  final Color? mutedColor;

  /// Leaves [Space.s] before the cover, so lists padded by `gutter - Space.s`
  /// line up with their headings and the press highlight has room. Off where
  /// the parent already applies the full gutter.
  final bool inset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final muted = mutedColor ?? c.text2;
    final current = ref.watch(currentTrackProvider)?.id == track.id;
    final playing = ref.watch(playbackProvider.select((s) => s.value?.playing ?? false));
    final liked = ref.watch(likedIdsProvider.select((s) => s.value?.contains(track.id) ?? false));
    final dl = ref.watch(downloadMapProvider.select((s) => s.value?[track.id]));
    final online = ref.watch(onlineProvider).value ?? true;
    final unavailable = dimmed || (!online && !track.isLocal && dl?.state != 'done');
    final wide = MediaQuery.sizeOf(context).width >= Layout.expandedMin;
    final art = card ? 52.0 : (dense || wide ? Layout.rowArtDense : Layout.rowArt);

    Widget leading;
    if (showArt) {
      leading = Stack(
        alignment: Alignment.center,
        children: [
          ArtworkImage(url: track.artworkUrl, size: art, radius: Radii.art),
          if (current)
            Container(
              width: art,
              height: art,
              decoration: BoxDecoration(color: c.scrim, borderRadius: BorderRadius.circular(Radii.art)),
            ),
          if (current) GrooveMarker(playing: playing, color: const Color(0xFFFFFFFF)),
        ],
      );
    } else {
      leading = SizedBox(
        width: 28,
        child: Center(
          child: current ? GrooveMarker(playing: playing) : Text('${index ?? ''}', style: TypeScale.time.copyWith(color: muted)),
        ),
      );
    }

    void menu([Offset? at]) => showTrackMenu(context, ref, track, at: at, onRemoveFromPlaylist: onRemoveFromPlaylist);

    return Opacity(
      opacity: unavailable ? 0.45 : 1,
      child: Semantics(
        button: true,
        label: '${track.title}, ${track.artistLine}${current ? ', now playing' : ''}',
        child: _cardFrame(
          c,
          current,
          Pressable(
            scale: PressScale.card,
            child: PlayIntent(
              track: unavailable ? null : track,
              child: InkWell(
                onTap: unavailable && !track.isLocal ? () => showToast('Needs internet. Download it to play offline.') : onTap,
                borderRadius: BorderRadius.circular(Radii.art),
                onLongPress: () {
                  HapticFeedback.lightImpact();
                  menu();
                },
                onSecondaryTapDown: (d) => menu(d.globalPosition),
                child: Padding(
                  padding: card
                      ? const EdgeInsets.fromLTRB(Space.xs, Space.s - 2, 0, Space.s - 2)
                      : EdgeInsets.fromLTRB(inset ? Space.s : 0, dense ? Space.xs : Space.s - 2, 0, dense ? Space.xs : Space.s - 2),
                  child: Row(
                    children: [
                      leading,
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    track.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TypeScale.bodyStrong.weight(650).copyWith(color: current ? currentColor ?? c.accentText : c.text1),
                                  ),
                                ),
                                if (track.explicit) ...[const SizedBox(width: Space.xs), const YBadge('E')],
                              ],
                            ),
                            Row(
                              children: [
                                if (dl?.state == 'done') ...[Icon(YIcons.downloaded, size: 14, color: c.success), const SizedBox(width: Space.xs)],
                                if (dl != null && dl.state == 'running')
                                  Padding(
                                    padding: const EdgeInsets.only(right: Space.xs),
                                    child: SizedBox.square(
                                      dimension: 12,
                                      child: CircularProgressIndicator(strokeWidth: 2, value: dl.progress == 0 ? null : dl.progress, color: c.accentText),
                                    ),
                                  ),
                                if (track.isLocal) ...[Icon(YIcons.localFile, size: 14, color: muted), const SizedBox(width: Space.xs)],
                                if (!online && !track.isLocal && dl?.state != 'done') ...[Icon(YIcons.offline, size: 14, color: muted), const SizedBox(width: Space.xs)],
                                Expanded(
                                  child: subtitle != null
                                      ? Text(
                                          subtitle!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TypeScale.subhead.copyWith(color: muted),
                                        )
                                      : CreditLine(
                                          track: track,
                                          hideAlbum: index != null,
                                          style: TypeScale.subhead.copyWith(color: muted),
                                          linkColor: c.text1,
                                        ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      ?trailing,
                      if (wide && track.durationMs != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.m),
                          child: Text(
                            formatClock(Duration(milliseconds: track.durationMs!)),
                            style: TypeScale.time.copyWith(color: muted),
                          ),
                        ),
                      if (wide || liked)
                        YIconButton(
                          icon: liked ? YIcons.liked : YIcons.like,
                          label: liked ? 'Unlike' : 'Like',
                          haptic: true,
                          size: 20,
                          color: liked ? c.accentText : muted,
                          onPressed: () => ref.read(servicesProvider).library.setLiked(track, !liked),
                        ),
                      Builder(
                        builder: (ctx) => YIconButton(
                          icon: Theme.of(context).platform == TargetPlatform.android ? YIcons.moreVertical : YIcons.more,
                          label: 'More',
                          size: 20,
                          color: muted,
                          onPressed: () {
                            final box = ctx.findRenderObject()! as RenderBox;
                            menu(box.localToGlobal(box.size.center(Offset.zero)));
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardFrame(YColors c, bool current, Widget child) {
    if (!card) return child;
    // The new look has no boxed rows: just a rounded press highlight, and a
    // faint fill on the song that's playing.
    return Material(
      color: current ? c.surface1 : Colors.transparent,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
