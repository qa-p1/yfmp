import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/fade.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/pressable.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/menus.dart';
import '../common/track_row.dart';

/// Scroll physics that lands on whole items of [extent] (cards, columns).
class SnapPhysics extends ScrollPhysics {
  const SnapPhysics({required this.extent, super.parent});
  final double extent;

  @override
  SnapPhysics applyTo(ScrollPhysics? ancestor) => SnapPhysics(extent: extent, parent: buildParent(ancestor));

  double _target(ScrollMetrics p, Tolerance t, double v) {
    var page = p.pixels / extent;
    if (v < -t.velocity) {
      page -= 0.5;
    } else if (v > t.velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * extent).clamp(p.minScrollExtent, p.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) || (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final t = toleranceFor(position);
    final target = _target(position, t, velocity);
    if (target != position.pixels) return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: t);
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}

/// One big card on Home: a cover filling the card, a caption on a soft
/// dark fade, and a white play button.
class HeroEntry {
  const HeroEntry({required this.kick, required this.title, required this.art, required this.onOpen, required this.onPlay, this.why, this.onMenu, this.onPrev, this.onNext, this.id});
  final String kick;
  final String title;
  final String? why;
  final Widget Function(double size) art;
  final VoidCallback onOpen;
  final Future<void> Function() onPlay;
  final void Function(Offset? at)? onMenu;

  /// Arrows at the top of the card that flip between picks (Today's pick).
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  /// Changes when the card shows something else, so it cross-fades.
  final String? id;
}

/// Swipeable row of [HeroEntry] cards that snaps card by card.
class HeroCarousel extends StatelessWidget {
  const HeroCarousel({required this.entries, super.key});
  final List<HeroEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final cardW = w >= Layout.compactMax ? 320.0 : (w - g * 2 - 40).clamp(240.0, 292.0);
    final cardH = cardW * 372 / 292;
    const gap = 14.0;
    return SizedBox(
      height: cardH,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: SnapPhysics(extent: cardW + gap),
        padding: EdgeInsets.symmetric(horizontal: g),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: gap),
        itemBuilder: (ctx, i) => AnimatedSwitcher(
          duration: ctx.reduceMotion ? Duration.zero : const Duration(milliseconds: 280),
          child: _HeroCardView(key: ValueKey(entries[i].id ?? entries[i].title), entry: entries[i], width: cardW, height: cardH),
        ),
      ),
    );
  }
}

class _HeroCardView extends StatefulWidget {
  const _HeroCardView({required this.entry, required this.width, required this.height, super.key});
  final HeroEntry entry;
  final double width;
  final double height;

  @override
  State<_HeroCardView> createState() => _HeroCardViewState();
}

class _HeroCardViewState extends State<_HeroCardView> {
  bool _down = false;
  bool _starting = false;

  Future<void> _play() async {
    if (_starting) return;
    unawaited(HapticFeedback.lightImpact());
    setState(() => _starting = true);
    try {
      await widget.entry.onPlay();
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    const white = Color(0xFFFFFFFF);
    const ink = Color(0xFF141018);
    final d = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 380);
    return Semantics(
      button: true,
      label: '${e.kick}, ${e.title}${e.why == null ? '' : ', ${e.why}'}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: e.onOpen,
        onLongPress: e.onMenu == null
            ? null
            : () {
                unawaited(HapticFeedback.lightImpact());
                e.onMenu!(null);
              },
        onSecondaryTapDown: e.onMenu == null ? null : (x) => e.onMenu!(x.globalPosition),
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: d,
          curve: YCurves.spring,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              width: widget.width,
              height: widget.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    child: OverflowBox(maxWidth: widget.height, maxHeight: widget.height, child: e.art(widget.height)),
                  ),
                  const Positioned(left: 0, right: 0, bottom: 0, height: 240, child: SoftFade(color: Color(0xFF000000), maxAlpha: 0.82)),
                  Positioned(
                    left: 20,
                    right: 82,
                    bottom: 20,
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            e.kick,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TypeScale.footnote.copyWith(color: white.withValues(alpha: 0.72), fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            e.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TypeScale.title1.copyWith(color: white, fontWeight: FontWeight.w800, height: 1.12),
                          ),
                          if (e.why != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              e.why!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TypeScale.subhead.copyWith(color: white.withValues(alpha: 0.75)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 18,
                    bottom: 18,
                    child: Semantics(
                      button: true,
                      label: 'Play ${e.title}',
                      child: Material(
                        color: white,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _play,
                          child: SizedBox.square(
                            dimension: 50,
                            child: _starting
                                ? const Padding(
                                    padding: EdgeInsets.all(15),
                                    child: CircularProgressIndicator(strokeWidth: 2, color: ink),
                                  )
                                : const Padding(
                                    padding: EdgeInsets.only(left: 3),
                                    child: Icon(YIcons.play, color: ink, size: 24),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (e.onPrev != null || e.onNext != null)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HeroArrow(icon: YIcons.chevronLeft, label: 'Previous pick', onTap: e.onPrev),
                          _HeroArrow(icon: YIcons.chevronRight, label: 'Next pick', onTap: e.onNext),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small round arrow over a hero card's art; dimmed when there is
/// nowhere to go.
class _HeroArrow extends StatelessWidget {
  const _HeroArrow({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: Pressable(
        scale: PressScale.icon,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap == null
              ? null
              : () {
                  unawaited(HapticFeedback.selectionClick());
                  onTap!();
                },
          child: SizedBox.square(
            dimension: Layout.minTap,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: const Color(0xFF000000).withValues(alpha: 0.38), shape: BoxShape.circle),
                child: Icon(icon, size: 17, color: white.withValues(alpha: onTap == null ? 0.35 : 1)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Songs laid out in columns of three that page sideways, like the
/// mockup's Quick picks.
class TrackColumns extends ConsumerWidget {
  const TrackColumns({required this.tracks, required this.context_, this.rows = 3, super.key});
  final List<Track> tracks;
  final QueueContext context_;
  final int rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final colW = (w - g * 2 - 28).clamp(240.0, 340.0);
    final cols = (tracks.length / rows).ceil();
    final s = ref.read(servicesProvider);
    const rowH = 64.0;
    return SizedBox(
      height: rowH * rows,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: SnapPhysics(extent: colW + Space.m),
        padding: EdgeInsets.symmetric(horizontal: g - Space.xs),
        itemCount: cols,
        separatorBuilder: (_, _) => const SizedBox(width: Space.m),
        itemBuilder: (_, col) => SizedBox(
          width: colW,
          child: Column(
            children: [
              for (var r = 0; r < rows; r++)
                if (col * rows + r < tracks.length)
                  SizedBox(
                    height: rowH,
                    child: Center(
                      child: TrackRow(
                        track: tracks[col * rows + r],
                        card: true,
                        onTap: () => s.player.playContext(context_, tracks, startIndex: col * rows + r),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Jump back in": square tiles (round for artists) with a title under.
class JumpTile extends StatelessWidget {
  const JumpTile({required this.title, required this.art, required this.onTap, this.subtitle, this.circle = false, this.onMenu, super.key});
  final String title;
  final String? subtitle;
  final String? art;
  final bool circle;
  final VoidCallback onTap;
  final void Function(Offset? at)? onMenu;

  static const size = 148.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: size,
      child: Semantics(
        button: true,
        label: subtitle == null ? title : '$title, $subtitle',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onMenu == null ? null : () => onMenu!(null),
          onSecondaryTapDown: onMenu == null ? null : (d) => onMenu!(d.globalPosition),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: circle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                ArtworkImage(url: art, size: size, radius: Radii.artLarge, circle: circle),
                const SizedBox(height: Space.s),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.callout.copyWith(color: c.text1, fontWeight: FontWeight.w700),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TypeScale.footnote.copyWith(color: c.text2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the long-press menu for [item], at the given point if any.
void Function(Offset? at) itemMenu(BuildContext context, WidgetRef ref, MediaItem item) =>
    (at) => unawaited(showItemMenu(context, ref, item, at: at));
