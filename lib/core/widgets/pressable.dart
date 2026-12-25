import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../design/springs.dart';
import '../design/theme.dart';

/// How far things shrink while a finger is on them.
abstract final class PressScale {
  /// Buttons and small controls.
  static const double button = 0.94;

  /// Icon buttons, which are small enough to shrink further.
  static const double icon = 0.86;

  /// Cards and tiles: big things only give a little.
  static const double card = 0.97;
}

/// Shrinks its child while it's pressed and springs it back on release,
/// so every tap has a physical answer. It only listens, so the child's
/// own taps, drags and long presses work as before.
class Pressable extends StatefulWidget {
  const Pressable({required this.child, this.scale = PressScale.button, this.enabled = true, this.haptic = false, super.key});
  final Widget child;

  /// The size while pressed, as a fraction of the resting size.
  final double scale;
  final bool enabled;

  /// A light tick on press, for the main actions.
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, value: 0);
  Offset? _down;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _press() {
    if (!mounted || !widget.enabled) return;
    if (widget.haptic) HapticFeedback.selectionClick();
    if (context.reduceMotion) return;
    _c.animateTo(1, duration: const Duration(milliseconds: 90), curve: const Cubic(0.3, 0, 0.6, 1));
  }

  void _release() {
    _down = null;
    // Gone while the finger was on it, as when a list changes.
    if (!mounted) return;
    if (context.reduceMotion) {
      _c.value = 0;
      return;
    }
    _c.springTo(0, spring: YSprings.lively);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      _down = e.position;
      _press();
    },
    // A drag means the finger is scrolling, not pressing: let go early.
    onPointerMove: (e) {
      if (_down != null && (e.position - _down!).distance > 12) _release();
    },
    onPointerUp: (_) => _release(),
    onPointerCancel: (_) => _release(),
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.scale(scale: 1 - (1 - widget.scale) * _c.value, child: child),
      child: widget.child,
    ),
  );
}
