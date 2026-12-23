import 'package:material_ui/material_ui.dart';

import '../design/springs.dart';
import '../design/theme.dart';

/// Marks one screen's worth of [RiseIn] content. The first [RiseIn] to
/// appear opens a short window; everything that appears inside it rises
/// in, one after another. Rows that come later (scrolling, paging) just
/// appear, so a long list never keeps animating.
class RiseScope extends StatefulWidget {
  const RiseScope({required this.child, super.key});
  final Widget child;

  /// How long after the first item later items still rise in.
  static const window = Duration(milliseconds: 650);

  static _RiseScopeState? _of(BuildContext context) => context.findAncestorStateOfType<_RiseScopeState>();

  @override
  State<RiseScope> createState() => _RiseScopeState();
}

class _RiseScopeState extends State<RiseScope> {
  final _clock = Stopwatch();

  /// True while the opening window is still open (and starts it).
  bool get open {
    if (!_clock.isRunning) _clock.start();
    return _clock.elapsed < RiseScope.window;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Fades and lifts [child] into place the first time it is shown, delayed
/// by [index] so a list cascades in. Plays only inside a [RiseScope]'s
/// opening window, never with reduce motion.
class RiseIn extends StatefulWidget {
  const RiseIn({required this.child, this.index = 0, super.key});
  final Widget child;
  final int index;

  /// Gap between neighbours; the cascade stops growing after 8 items.
  static const step = Duration(milliseconds: 35);
  static const duration = Duration(milliseconds: 460);

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  AnimationController? _c;
  late Animation<double> _t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c != null) return;
    final play = !context.reduceMotion && (RiseScope._of(context)?.open ?? false);
    if (!play) return;
    final delay = RiseIn.step * widget.index.clamp(0, 8);
    final c = _c = AnimationController(vsync: this, duration: RiseIn.duration + delay);
    final start = delay.inMicroseconds / c.duration!.inMicroseconds;
    _t = CurvedAnimation(
      parent: c,
      curve: Interval(start, 1, curve: YCurves.glide),
    );
    c.forward();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_c == null) return widget.child;
    final t = _t;
    return AnimatedBuilder(
      animation: t,
      builder: (_, child) => Opacity(
        opacity: t.value.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 14 * (1 - t.value)), child: child),
      ),
      child: widget.child,
    );
  }
}
