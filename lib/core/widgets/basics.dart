import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../design/glass.dart';
import '../design/icons.dart';
import '../design/springs.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import 'pressable.dart';
import 'rise_in.dart';

enum YButtonKind { primary, secondary, tertiary, destructive, outline }

/// Pill button (spec 02 §8 `YButton`). Loading keeps its width.
class YButton extends StatelessWidget {
  const YButton({required this.label, required this.onPressed, this.kind = YButtonKind.primary, this.icon, this.loading = false, this.compact = false, super.key});

  final String label;
  final VoidCallback? onPressed;
  final YButtonKind kind;
  final IconData? icon;
  final bool loading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Dark mode (the default look): a white pill for the main action and a
    // frosted one beside it, as on the artist and album pages.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = switch (kind) {
      YButtonKind.primary => dark ? (c.text1, c.bg) : (c.accent, c.onAccent),
      YButtonKind.secondary => dark ? (c.text1.withValues(alpha: 0.12), c.text1) : (c.surface2, c.text1),
      YButtonKind.tertiary => (Colors.transparent, c.accentText),
      YButtonKind.destructive => dark ? (c.danger, Colors.white) : (c.surface2, c.danger),
      YButtonKind.outline => (Colors.transparent, c.text1),
    };
    final h = compact ? 38.0 : 48.0;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: Space.s)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TypeScale.callout.copyWith(color: fg, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Pressable(
          enabled: onPressed != null && !loading,
          haptic: kind == YButtonKind.primary,
          child: Material(
            color: bg,
            shape: kind == YButtonKind.outline ? StadiumBorder(side: BorderSide(color: c.line)) : const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: loading ? null : onPressed,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: h, minWidth: h),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? Space.l : Space.xl),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(opacity: loading ? 0 : 1, child: content),
                      if (loading) SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg)),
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
}

/// 48 px hit area, tooltip on desktop, semantics label required.
class YIconButton extends StatelessWidget {
  const YIconButton({required this.icon, required this.label, required this.onPressed, this.size = 24, this.color, this.selected = false, this.haptic = false, super.key});

  /// A light tick on press, for toggles like Like.
  final bool haptic;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: label,
      waitDuration: const Duration(milliseconds: 600),
      child: Semantics(
        label: label,
        button: true,
        selected: selected,
        child: Pressable(
          scale: PressScale.icon,
          enabled: onPressed != null,
          haptic: haptic,
          child: IconButton(
            onPressed: onPressed,
            iconSize: size,
            constraints: const BoxConstraints(minWidth: Layout.minTap, minHeight: Layout.minTap),
            // The press is the shrink; a grey disc behind it only shows on hover.
            style: ButtonStyle(overlayColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.hovered) ? c.text1.withValues(alpha: 0.06) : Colors.transparent)),
            // A changed glyph (like, shuffle, pin) pops in with a spring.
            icon: AnimatedSwitcher(
              duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 320),
              switchInCurve: YCurves.spring,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, a) => ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1).animate(a),
                child: FadeTransition(opacity: a, child: child),
              ),
              child: Icon(icon, key: ValueKey(icon), color: color ?? (selected ? c.accentText : c.text1)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Accent circle with play/pause and a buffering ring.
class PlayButton extends StatelessWidget {
  const PlayButton({required this.playing, required this.onPressed, this.size = 64, this.buffering = false, super.key});
  final bool playing;
  final bool buffering;
  final double size;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Dark mode: white circle, dark glyph (the new look); light keeps accent.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = dark ? (c.text1, c.bg) : (c.accent, c.onAccent);
    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Play',
      child: Pressable(
        enabled: onPressed != null,
        haptic: true,
        scale: 0.9,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Material(
                color: bg,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPressed,
                  child: SizedBox.square(
                    dimension: size,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: YCurves.spring,
                      transitionBuilder: (child, a) => ScaleTransition(
                        scale: Tween(begin: 0.6, end: 1.0).animate(a),
                        child: FadeTransition(opacity: a, child: child),
                      ),
                      child: Icon(playing ? YIcons.pause : YIcons.play, key: ValueKey(playing), color: fg, size: size * 0.46),
                    ),
                  ),
                ),
              ),
              if (buffering)
                IgnorePointer(
                  child: SizedBox.square(
                    dimension: size - 4,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg.withValues(alpha: 0.6)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.onSeeAll, this.top = Space.x3, this.trailing, this.eyebrow, this.icon, super.key});
  final String title;
  final VoidCallback? onSeeAll;
  final double top;
  final Widget? trailing;

  /// Small uppercase accent label above the title (ANM shelves).
  final String? eyebrow;

  /// Optional icon in a tinted badge left of the title.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final wide = MediaQuery.sizeOf(context).width >= Layout.expandedMin;
    final titleText = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (wide ? TypeScale.title1.copyWith(fontSize: 26) : TypeScale.title2.copyWith(fontSize: 22)).copyWith(color: c.text1, fontWeight: FontWeight.w800),
    );
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: Space.l),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(Radii.control)),
              child: Icon(icon, size: 20, color: c.accentText),
            ),
            const SizedBox(width: Space.m),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: eyebrow == null
                  ? titleText
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          eyebrow!.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TypeScale.micro.copyWith(color: c.accentText, letterSpacing: 1.6, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        titleText,
                      ],
                    ),
            ),
          ),
          ?trailing,
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: Text('See all', style: TypeScale.callout.copyWith(color: c.accentText)),
            ),
        ],
      ),
    );
  }
}

/// Horizontal scroller. The mouse wheel keeps scrolling the page (a shelf
/// under the pointer used to swallow it); Shift+wheel and trackpads scroll
/// sideways, and on hover round arrow buttons page through (ANM style).
class ShelfRow extends StatefulWidget {
  const ShelfRow({required this.itemCount, required this.itemBuilder, required this.height, this.itemWidth, this.padding, this.spacing = Space.m, super.key});
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double height;
  final double? itemWidth;
  final EdgeInsets? padding;
  final double spacing;

  @override
  State<ShelfRow> createState() => _ShelfRowState();
}

class _ShelfRowState extends State<ShelfRow> {
  final _ctrl = ScrollController();
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_hover) setState(() {});
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _page(int dir) {
    if (!_ctrl.hasClients) return;
    final pos = _ctrl.position;
    final target = (pos.pixels + dir * pos.viewportDimension * 0.8).clamp(0.0, pos.maxScrollExtent);
    unawaited(_ctrl.animateTo(target, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic));
  }

  Widget _arrow(BuildContext context, int dir, bool visible) {
    final c = context.colors;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 150),
      child: IgnorePointer(
        ignoring: !visible,
        child: Tooltip(
          message: dir < 0 ? 'Scroll left' : 'Scroll right',
          child: Material(
            color: c.surface2,
            shape: CircleBorder(side: BorderSide(color: c.line)),
            elevation: 6,
            shadowColor: const Color(0xAA000000),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _page(dir),
              child: SizedBox.square(dimension: 40, child: Icon(dir < 0 ? YIcons.chevronLeft : YIcons.chevronRight, size: 20, color: c.text1)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = ListView.separated(
      controller: _ctrl,
      scrollDirection: Axis.horizontal,
      padding: widget.padding,
      itemCount: widget.itemCount,
      separatorBuilder: (_, _) => SizedBox(width: widget.spacing),
      itemBuilder: widget.itemBuilder,
    );
    final canLeft = _ctrl.hasClients && _ctrl.position.hasContentDimensions && _ctrl.position.pixels > 1;
    final canRight = _ctrl.hasClients && _ctrl.position.hasContentDimensions && _ctrl.position.pixels < _ctrl.position.maxScrollExtent - 1;
    // Arrows sit over the artwork, not the captions under it.
    final art = widget.itemWidth ?? widget.height * 0.7;
    return SizedBox(
      height: widget.height,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Listener(
          onPointerSignal: (e) {
            if (e is PointerScrollEvent && _ctrl.hasClients && e.scrollDelta.dx == 0 && HardwareKeyboard.instance.isShiftPressed) {
              final pos = _ctrl.position;
              final target = (pos.pixels + e.scrollDelta.dy).clamp(0.0, pos.maxScrollExtent);
              if (target != pos.pixels) {
                GestureBinding.instance.pointerSignalResolver.register(e, (_) => _ctrl.jumpTo(target));
              }
            }
          },
          child: Stack(
            children: [
              Positioned.fill(child: list),
              Positioned(left: (widget.padding?.left ?? 0) + Space.s, top: art / 2 - 20, child: _arrow(context, -1, _hover && canLeft)),
              Positioned(right: (widget.padding?.right ?? 0) + Space.s, top: art / 2 - 20, child: _arrow(context, 1, _hover && canRight)),
            ],
          ),
        ),
      ),
    );
  }
}

class YChip extends StatelessWidget {
  const YChip({required this.label, required this.selected, required this.onTap, this.icon, super.key});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = dark ? (selected ? c.text1 : c.text1.withValues(alpha: 0.08), selected ? c.bg : c.text1) : (selected ? c.accent : c.surface2, selected ? c.onAccent : c.text1);
    return Semantics(
      selected: selected,
      button: true,
      child: Pressable(
        child: Material(
          color: bg,
          animationDuration: const Duration(milliseconds: 220),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: Space.xs)],
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: TypeScale.callout.copyWith(color: fg, fontWeight: FontWeight.w700),
                    child: Text(label),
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

class ChipBar extends StatelessWidget {
  const ChipBar({required this.labels, required this.selected, required this.onSelect, this.padding = EdgeInsets.zero, super.key});
  final List<String> labels;
  final int? selected;
  final ValueChanged<int?> onSelect;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: padding,
      itemCount: labels.length,
      separatorBuilder: (_, _) => const SizedBox(width: Space.s),
      itemBuilder: (_, i) => YChip(label: labels[i], selected: selected == i, onTap: () => onSelect(selected == i ? null : i)),
    ),
  );
}

/// Pill-indicator tabs (Downloads, Studio).
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({required this.labels, required this.index, required this.onChanged, this.background, this.thumb, super.key});
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  /// Overrides for sitting on the blurred cover (frosted, not solid).
  final Color? background;
  final Color? thumb;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Dark default: a frosted track with a white chip under the choice.
    final white = thumb == null && Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: background ?? (white ? c.text1.withValues(alpha: 0.1) : c.surface2), borderRadius: BorderRadius.circular(Radii.pill)),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 480),
                curve: const Cubic(0.32, 1.28, 0.42, 1),
                left: w * index,
                top: 0,
                bottom: 0,
                width: w,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: thumb ?? (white ? c.text1 : c.surface3), borderRadius: BorderRadius.circular(Radii.pill)),
                ),
              ),
              Row(
                children: [
                  for (final (i, l) in labels.indexed)
                    Expanded(
                      child: Semantics(
                        selected: i == index,
                        button: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (i == index) return;
                            unawaited(HapticFeedback.selectionClick());
                            onChanged(i);
                          },
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                              style: TypeScale.callout.copyWith(color: i == index ? (white ? c.bg : c.text1) : c.text2, fontWeight: FontWeight.w700),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: Space.s),
                                child: Text(l, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// What a page shows when it has nothing yet: a soft icon disc, a short
/// title, a line on what to do, and the button that does it. Rises in
/// gently so an empty page doesn't just pop.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.icon, required this.message, this.title, this.actionLabel, this.onAction, super.key});
  final IconData icon;
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = Padding(
      padding: const EdgeInsets.all(Space.x3),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: c.text1.withValues(alpha: 0.07), shape: BoxShape.circle),
              child: Icon(icon, size: 30, color: c.text1.withValues(alpha: 0.82)),
            ),
            const SizedBox(height: Space.l),
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: TypeScale.title2.copyWith(color: c.text1, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: Space.xs),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: TypeScale.body.copyWith(color: c.text2),
            ),
            if (actionLabel != null) ...[const SizedBox(height: Space.xl), YButton(label: actionLabel!, onPressed: onAction)],
          ],
        ),
      ),
    );
    if (context.reduceMotion) return Center(child: body);
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: YCurves.glide,
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: child),
        ),
        child: body,
      ),
    );
  }
}

/// A failed load: says what happened and offers to try again.
class ErrorState extends StatelessWidget {
  const ErrorState({required this.message, this.onRetry, super.key});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(icon: YIcons.error, title: 'Couldn’t load this', message: message, actionLabel: onRetry == null ? null : 'Try again', onAction: onRetry);
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.m, Space.xs, Space.m, Space.xs),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(Radii.pill)),
          padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
          child: Row(
            children: [
              Icon(YIcons.offline, size: 16, color: c.text1),
              const SizedBox(width: Space.s),
              Expanded(
                child: Text(
                  "You're offline. Showing downloaded music.",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.subhead.copyWith(color: c.text1, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A placeholder block with a soft light sweeping across it. The sweep is
/// tied to the clock, so every block on screen moves as one.
class Skeleton extends StatefulWidget {
  const Skeleton({this.width, this.height = 16, this.radius = Radii.artSmall, this.circle = false, super.key});
  final double? width;
  final double height;
  final double radius;
  final bool circle;

  /// One sweep across the screen.
  static const period = Duration(milliseconds: 1500);

  /// Where the sweep is at [now]: 0 to 1, the same for every block.
  static double phase(Duration now) => (now.inMicroseconds % period.inMicroseconds) / period.inMicroseconds;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final _c = AnimationController.unbounded(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(min: 0, max: 1, period: Skeleton.period);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Opaque colours only: Impeller bands gradients that fade to clear.
    final base = c.surface2;
    final light = Color.lerp(c.surface2, c.surface3, 0.9)!;
    final shape = widget.circle ? BoxShape.circle : BoxShape.rectangle;
    final radius = widget.circle ? null : BorderRadius.circular(widget.radius);
    if (context.reduceMotion) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: base, shape: shape, borderRadius: radius),
      );
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          shape: shape,
          borderRadius: radius,
          gradient: LinearGradient(
            colors: [base, light, base],
            stops: const [0.3, 0.5, 0.7],
            transform: _Sweep(Skeleton.phase(Duration(microseconds: DateTime.now().microsecondsSinceEpoch))),
          ),
        ),
      ),
    );
  }
}

class _Sweep extends GradientTransform {
  const _Sweep(this.t);
  final double t;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) => Matrix4.translationValues(bounds.width * (t * 2.4 - 1.2), 0, 0);
}

/// Skeleton list of rows shaped like TrackRow.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({this.count = 8, super.key});
  final int count;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < count; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s),
          child: Row(
            children: [
              const Skeleton(width: Layout.rowArt, height: Layout.rowArt, radius: Radii.art),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Varied lengths read as real titles, not a grid of bars.
                    Skeleton(width: const [190.0, 150.0, 210.0, 170.0][i % 4], height: 13, radius: 7),
                    const SizedBox(height: Space.s),
                    Skeleton(width: const [110.0, 140.0, 90.0, 125.0][i % 4], height: 11, radius: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class YBadge extends StatelessWidget {
  const YBadge(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(color: c.surface3, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TypeScale.micro.copyWith(color: c.text2)),
    );
  }
}

/// Settings row: title, description, control; changes save instantly.
class SettingsTile extends StatelessWidget {
  const SettingsTile({required this.title, this.subtitle, this.trailing, this.onTap, this.danger = false, this.inset = true, this.icon, this.selected = false, super.key});
  final String title;

  /// Marks the open section in a two-pane list (wide Settings).
  final bool selected;

  /// Optional glyph shown in a small rounded square before the title.
  final IconData? icon;

  /// Horizontal padding; off when the parent already pads (Studio).
  final bool inset;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  /// Side of the [icon] square; groups indent their hairlines past it.
  static const double iconBox = 30;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: selected ? c.text1.withValues(alpha: 0.08) : Colors.transparent,
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: inset ? Space.l : 0, vertical: Space.m),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: SettingsTile.iconBox,
                  height: SettingsTile.iconBox,
                  decoration: BoxDecoration(color: selected ? c.accent : (danger ? c.danger : c.text1).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 18, color: selected ? c.onAccent : (danger ? c.danger : c.text1)),
                ),
                const SizedBox(width: Space.m),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodyStrong.copyWith(color: danger ? c.danger : c.text1),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: Space.xxs),
                      Text(
                        subtitle!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TypeScale.subhead.copyWith(color: c.text2),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: Space.m), trailing!] else if (onTap != null) Icon(YIcons.chevronRight, size: 16, color: c.text3),
            ],
          ),
        ),
      ),
    );
  }
}

/// The new look's toggle: a 52×32 pill whose white knob springs across.
class YSwitch extends StatelessWidget {
  const YSwitch({required this.value, required this.onChanged, super.key});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dur = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 420);
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      child: GestureDetector(
        onTap: onChanged == null
            ? null
            : () {
                unawaited(HapticFeedback.selectionClick());
                onChanged!(!value);
              },
        child: Opacity(
          opacity: onChanged == null ? 0.5 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 52,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: value ? c.accent : c.text1.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(16)),
            child: AnimatedAlign(
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              duration: dur,
              curve: const Cubic(0.32, 1.28, 0.42, 1),
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 2))],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded box that holds a run of settings rows, with hairlines between
/// them (the new look's grouped lists).
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Hairlines start where the text does, past any leading icon square.
    final iconned = children.any((w) => w is SettingsTile && w.icon != null && w.inset);
    final indent = iconned ? Space.l + SettingsTile.iconBox + Space.m : Space.l;
    final hair = MediaQuery.devicePixelRatioOf(context) >= 2 ? 0.5 : 1.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.xs),
      child: Material(
        color: c.text1.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, w) in children.indexed) ...[
              if (i > 0) Divider(height: hair, thickness: hair, indent: indent, color: c.line),
              w,
            ],
          ],
        ),
      ),
    );
  }
}

class SwitchTile extends StatelessWidget {
  const SwitchTile({required this.title, required this.value, required this.onChanged, this.subtitle, this.inset = true, super.key});
  final bool inset;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: SettingsTile(
      title: title,
      subtitle: subtitle,
      inset: inset,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      trailing: YSwitch(value: value, onChanged: onChanged),
    ),
  );
}

/// Large-title page scaffold used by the four tab roots (spec 03 §3).
class LargeTitlePage extends StatefulWidget {
  const LargeTitlePage({required this.title, required this.slivers, this.actions = const [], this.onRefresh, this.controller, this.background, this.collapsedTitle, super.key});
  final String title;

  /// Shown in the bar in place of the small title once the large title
  /// has scrolled away (Home's now-playing strip). The bar then has no
  /// hairline; the strip marks the edge itself.
  final Widget? collapsedTitle;

  /// Painted behind the page and scrolled away with it (the art glow).
  final Widget? background;
  final List<Widget> slivers;
  final List<Widget> actions;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;

  @override
  State<LargeTitlePage> createState() => _LargeTitlePageState();
}

class _LargeTitlePageState extends State<LargeTitlePage> {
  ScrollController? _own;
  ScrollController get _controller => widget.controller ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final slivers = widget.slivers;
    final actions = widget.actions;
    final onRefresh = widget.onRefresh;
    final collapsed = widget.collapsedTitle;
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final big = w >= Layout.expandedMin;
    final expanded = big ? 132.0 : 108.0;
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final bigTitle = big ? TypeScale.display.copyWith(fontSize: 50, height: 1.05, letterSpacing: -1.2, fontWeight: FontWeight.w800) : TypeScale.largeTitle;
    final scroll = CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      controller: _controller,
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: expanded,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leading: canPop
              ? Padding(
                  padding: const EdgeInsets.only(left: Space.xs),
                  child: YIconButton(icon: YIcons.back, label: 'Back', size: 22, onPressed: () => Navigator.maybePop(context)),
                )
              : null,
          actions: [
            ...actions,
            SizedBox(width: g - Space.s),
          ],
          flexibleSpace: LayoutBuilder(
            builder: (context, box) {
              final top = MediaQuery.paddingOf(context).top;
              final t = ((box.maxHeight - top - kToolbarHeight) / (expanded - kToolbarHeight)).clamp(0.0, 1.0);
              return Stack(
                children: [
                  // Clear while expanded so the ambient glow shows; frosted
                  // once collapsed so content scrolls under it, with a
                  // hairline to mark the edge.
                  Positioned.fill(
                    child: _FrostBar(amount: 1 - t, line: collapsed == null),
                  ),
                  Positioned(
                    left: canPop ? g + 40 * (1 - t) : g,
                    right: g + 56.0 * actions.length * (1 - t),
                    bottom: Space.s + t * 4,
                    child: Opacity(
                      // With a strip to take its place, the title fades out
                      // as it shrinks instead of docking in the bar.
                      opacity: collapsed == null ? 1 : ((t - 0.25) / 0.75).clamp(0.0, 1.0),
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle.lerp(TypeScale.headline, bigTitle, t)!.copyWith(color: c.text1),
                        ),
                      ),
                    ),
                  ),
                  if (collapsed != null && t < 0.5)
                    Positioned(
                      left: canPop ? g + 40 : g,
                      right: g + 56.0 * actions.length,
                      top: top,
                      height: kToolbarHeight,
                      child: Opacity(opacity: ((0.5 - t) / 0.5).clamp(0.0, 1.0), child: collapsed),
                    ),
                ],
              );
            },
          ),
        ),
        ...slivers,
        const SliverToBoxAdapter(child: SizedBox(height: 160)),
      ],
    );
    final body = onRefresh == null
        ? RiseScope(child: scroll)
        : RefreshIndicator.adaptive(
            onRefresh: () async {
              unawaited(HapticFeedback.lightImpact());
              await onRefresh();
            },
            color: c.text1,
            backgroundColor: c.surface2,
            edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
            child: RiseScope(child: scroll),
          );
    // The page's own Material: ink (cards, press highlights) paints inside the
    // page and hides with it. Without it, ink lands on the shell's Material
    // and stays on screen when another page covers this one. It is opaque,
    // so the page underneath never shows through while this one slides in.
    return Material(
      color: c.bg,
      child: Stack(
        children: [
          if (widget.background case final bg?)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final y = _controller.hasClients && _controller.positions.length == 1 ? _controller.offset.clamp(0.0, 600.0) : 0.0;
                  return Transform.translate(offset: Offset(0, -y), child: child);
                },
                child: bg,
              ),
            ),
          Positioned.fill(child: body),
          BackToTop(controller: _controller),
        ],
      ),
    );
  }
}

/// A page's top bar fill: clear at rest, frosted with a hairline under it
/// once [amount] reaches 1.
class _FrostBar extends StatelessWidget {
  const _FrostBar({required this.amount, this.line = true});
  final double amount;
  final bool line;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = amount.clamp(0.0, 1.0);
    final blur = glassBlurSupported && !MediaQuery.highContrastOf(context);
    final fill = DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg.withValues(alpha: t * (blur ? 0.72 : 0.96)),
        border: Border(
          bottom: BorderSide(color: line ? c.line.withValues(alpha: t) : const Color(0x00000000)),
        ),
      ),
    );
    if (!blur || t < 0.01) return fill;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24 * t, sigmaY: 24 * t),
        child: fill,
      ),
    );
  }
}

/// "Back to top" pill that appears once a long list is scrolled far
/// (ANM parity). Place it last in a Stack over the scroll view.
class BackToTop extends StatefulWidget {
  const BackToTop({required this.controller, this.threshold = 1600, super.key});
  final ScrollController controller;
  final double threshold;

  @override
  State<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends State<BackToTop> {
  bool _show = false;

  void _listen() {
    final c = widget.controller;
    final show = c.hasClients && c.positions.length == 1 && c.offset > widget.threshold;
    if (show != _show) setState(() => _show = show);
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_listen);
  }

  @override
  void didUpdateWidget(BackToTop old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_listen);
      widget.controller.addListener(_listen);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_listen);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final compact = MediaQuery.sizeOf(context).width < Layout.compactMax;
    return Positioned(
      left: 0,
      right: 0,
      bottom: compact ? Layout.scrollEnd - Space.s : Space.xl,
      child: Center(
        child: AnimatedSlide(
          offset: _show ? Offset.zero : const Offset(0, 2),
          duration: const Duration(milliseconds: 460),
          curve: _show ? YCurves.spring : Curves.easeInCubic,
          child: AnimatedOpacity(
            opacity: _show ? 1 : 0,
            duration: Motion.standard,
            child: IgnorePointer(
              ignoring: !_show,
              child: Pressable(
                haptic: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.reduceMotion ? widget.controller.jumpTo(0) : widget.controller.animateTo(0, duration: const Duration(milliseconds: 650), curve: YCurves.glide),
                  child: Glass(
                    radius: Radii.pill,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(YIcons.backToTop, size: 16, color: c.text1),
                          const SizedBox(width: Space.s),
                          Text(
                            'Back to top',
                            style: TypeScale.callout.copyWith(color: c.text1, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pads a sliver to the page gutter and max content width.
class GutterSliver extends StatelessWidget {
  const GutterSliver({required this.sliver, super.key});
  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: Layout.gutter(w)),
      sliver: sliver,
    );
  }
}

class Gutter extends StatelessWidget {
  const Gutter({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Layout.gutter(w)),
      child: child,
    );
  }
}

/// Round selection mark for multi-select lists: an empty ring that fills
/// with the accent and a tick, with a small pop, when [selected].
class SelectDot extends StatelessWidget {
  const SelectDot({required this.selected, this.size = 24, super.key});
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 260);
    return Semantics(
      checked: selected,
      child: AnimatedContainer(
        duration: d,
        curve: YCurves.glide,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? c.accent : Colors.transparent,
          border: Border.all(color: selected ? c.accent : c.text3, width: 1.6),
        ),
        child: AnimatedScale(
          scale: selected ? 1 : 0.4,
          duration: d,
          curve: YCurves.spring,
          child: AnimatedOpacity(
            opacity: selected ? 1 : 0,
            duration: d * 0.6,
            child: Icon(YIcons.check, size: size * 0.6, color: c.onAccent),
          ),
        ),
      ),
    );
  }
}
