import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Slow-moving light from the cover's colours behind the player.
///
/// Impeller draws alpha gradients in hard bands, so the glows are not
/// gradients: they are computed once per colour set into a small opaque
/// image (soft Gaussian blobs over [base]) that the GPU only scales up and
/// moves. Each frame is one image draw with a transform. Static when
/// reduced motion is on.
class LivingBackdrop extends StatefulWidget {
  const LivingBackdrop({required this.colors, required this.base, this.animate = true, this.opacity = 0.5, super.key});
  final List<Color> colors;
  final Color base;
  final bool animate;
  final double opacity;

  @override
  State<LivingBackdrop> createState() => _LivingBackdropState();
}

class _LivingBackdropState extends State<LivingBackdrop> with SingleTickerProviderStateMixin {
  static const _n = 64;
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 90));
  ui.Image? _field;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _sync();
    unawaited(_build());
  }

  @override
  void didUpdateWidget(LivingBackdrop old) {
    super.didUpdateWidget(old);
    _sync();
    if (!listEquals(old.colors, widget.colors) || old.base != widget.base) unawaited(_build());
  }

  void _sync() {
    if (widget.animate && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!widget.animate && _clock.isAnimating) {
      _clock.stop();
    }
  }

  Future<void> _build() async {
    final gen = ++_gen;
    final img = await _decode(backdropPixels(widget.colors, widget.base, _n), _n);
    if (!mounted || gen != _gen) {
      img.dispose();
      return;
    }
    setState(() => _field = img);
  }

  static Future<ui.Image> _decode(Uint8List px, int n) {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(px, n, n, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = _field;
    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 900),
        child: f == null
            ? const SizedBox.expand()
            : Opacity(
                key: ValueKey(f),
                opacity: widget.opacity,
                child: CustomPaint(painter: _FieldPainter(_clock, f), size: Size.infinite),
              ),
      ),
    );
  }
}

class _FieldPainter extends CustomPainter {
  _FieldPainter(this.clock, this.image) : super(repaint: clock);
  final Animation<double> clock;
  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = clock.value * 2 * pi;
    // Oversized so the drift never shows an edge; out-of-step loops so the
    // motion doesn't visibly repeat.
    final side = size.longestSide * 1.5;
    final c = size.center(Offset.zero) + Offset(size.width * 0.1 * sin(t * 2), size.height * 0.08 * cos(t * 3));
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(0.35 * sin(t))
      ..scale(1 + 0.08 * sin(t * 5));
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final dst = Rect.fromCenter(center: Offset.zero, width: side, height: side);
    canvas
      ..drawImageRect(image, src, dst, Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  @override
  bool shouldRepaint(_FieldPainter old) => old.image != image;
}

/// RGBA pixels of an [n]×[n] opaque field: soft blobs of [colors] over [base].
/// Pure and deterministic, so it's testable and cheap (64² × 3 blobs).
Uint8List backdropPixels(List<Color> colors, Color base, int n) {
  const homes = [Offset(0.28, 0.3), Offset(0.74, 0.42), Offset(0.4, 0.76)];
  const strength = [0.9, 0.75, 0.8];
  final sigma = n * 0.2;
  final px = Uint8List(n * n * 4);
  int ch(double v) => (v * 255).round().clamp(0, 255);
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      var r = base.r;
      var g = base.g;
      var b = base.b;
      for (var i = 0; i < colors.length && i < homes.length; i++) {
        final dx = x - homes[i].dx * n;
        final dy = y - homes[i].dy * n;
        final w = strength[i] * exp(-(dx * dx + dy * dy) / (2 * sigma * sigma));
        final c = colors[i];
        r += (c.r - r) * w;
        g += (c.g - g) * w;
        b += (c.b - b) * w;
      }
      final o = (y * n + x) * 4;
      px[o] = ch(r);
      px[o + 1] = ch(g);
      px[o + 2] = ch(b);
      px[o + 3] = 255;
    }
  }
  return px;
}
