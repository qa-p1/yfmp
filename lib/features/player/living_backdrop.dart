import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Slow-moving light from the cover's colours behind the player. Three soft
/// glows drift on long, out-of-step loops so the pattern never visibly
/// repeats. Static when reduced motion is on.
class LivingBackdrop extends StatefulWidget {
  const LivingBackdrop({required this.colors, this.animate = true, super.key});
  final List<Color> colors;
  final bool animate;

  @override
  State<LivingBackdrop> createState() => _LivingBackdropState();
}

class _LivingBackdropState extends State<LivingBackdrop> with SingleTickerProviderStateMixin {
  // One slow clock; each glow reads it at its own rate.
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 120));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(LivingBackdrop old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.animate && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!widget.animate && _clock.isAnimating) {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: TweenAnimationBuilder<_Colors>(
      tween: _ColorsTween(begin: _Colors(widget.colors), end: _Colors(widget.colors)),
      duration: const Duration(milliseconds: 900),
      builder: (_, c, _) => CustomPaint(painter: _GlowPainter(_clock, c.list), size: Size.infinite),
    ),
  );
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.clock, this.colors) : super(repaint: clock);
  final Animation<double> clock;
  final List<Color> colors;

  // Rates in loops per 120 s clock: prime-ish so the glows drift apart.
  static const _rates = [(5.0, 3.0), (3.0, 7.0), (7.0, 4.0)];
  static const _homes = [Offset(0.2, 0.25), Offset(0.85, 0.45), Offset(0.35, 0.85)];

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty || size.isEmpty) return;
    final t = clock.value * 2 * pi;
    final r = size.longestSide * 0.62;
    for (var i = 0; i < 3; i++) {
      final color = colors[i % colors.length];
      final (fx, fy) = _rates[i];
      final c = Offset(
        size.width * (_homes[i].dx + 0.18 * sin(t * fx + i)),
        size.height * (_homes[i].dy + 0.12 * cos(t * fy + i * 2)),
      );
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.30), color.withValues(alpha: 0.10), color.withValues(alpha: 0)],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r));
      canvas.drawCircle(c, r, paint);
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.colors != colors;
}

class _Colors {
  const _Colors(this.list);
  final List<Color> list;
}

class _ColorsTween extends Tween<_Colors> {
  _ColorsTween({required super.begin, required super.end});

  @override
  _Colors lerp(double t) {
    final a = begin!.list;
    final b = end!.list;
    if (a.length != b.length) return t < 0.5 ? begin! : end!;
    return _Colors([for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!]);
  }
}
