import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A vertical fade from clear to [color], drawn as a 1×256 image that the
/// GPU stretches. Impeller draws alpha gradients in hard bands, so the new
/// look's caption scrims and "image melts into the page" edges use this
/// instead of a LinearGradient. [ease] shapes the ramp (smoothstep by
/// default, like the mockup's CSS fades).
class SoftFade extends StatefulWidget {
  const SoftFade({required this.color, this.maxAlpha = 1, this.reverse = false, super.key});
  final Color color;

  /// Opacity at the solid end.
  final double maxAlpha;

  /// Solid at the top instead of the bottom.
  final bool reverse;

  @override
  State<SoftFade> createState() => _SoftFadeState();
}

class _SoftFadeState extends State<SoftFade> {
  static final _cache = <String, Future<ui.Image>>{};
  ui.Image? _img;

  String get _key => '${widget.color.toARGB32()}:${widget.maxAlpha}:${widget.reverse}';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(SoftFade old) {
    super.didUpdateWidget(old);
    if (old.color != widget.color || old.maxAlpha != widget.maxAlpha || old.reverse != widget.reverse) unawaited(_load());
  }

  Future<void> _load() async {
    final key = _key;
    final img = await (_cache[key] ??= _decode(fadePixels(widget.color, widget.maxAlpha, reverse: widget.reverse)));
    if (mounted && key == _key) setState(() => _img = img);
  }

  static Future<ui.Image> _decode(Uint8List px) {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(px, 1, 256, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  @override
  Widget build(BuildContext context) {
    final img = _img;
    if (img == null) return const SizedBox.expand();
    return CustomPaint(painter: _FadePainter(img), size: Size.infinite);
  }
}

class _FadePainter extends CustomPainter {
  _FadePainter(this.image);
  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(image, const Rect.fromLTWH(0, 0, 1, 256), Offset.zero & size, Paint()..filterQuality = FilterQuality.low);
  }

  @override
  bool shouldRepaint(_FadePainter old) => old.image != image;
}

/// 1×256 premultiplied RGBA ramp of [color], clear at the top and
/// [maxAlpha] at the bottom (or the other way with [reverse]). Pure, for
/// tests.
Uint8List fadePixels(Color color, double maxAlpha, {bool reverse = false}) {
  final px = Uint8List(256 * 4);
  int ch(double v) => (v * 255).round().clamp(0, 255);
  for (var y = 0; y < 256; y++) {
    final t = (reverse ? 255 - y : y) / 255;
    final a = t * t * (3 - 2 * t) * maxAlpha;
    final o = y * 4;
    // `decodeImageFromPixels` wants colour already multiplied by alpha; plain
    // colour would brighten the picture even where the fade is clear.
    px[o] = ch(color.r * a);
    px[o + 1] = ch(color.g * a);
    px[o + 2] = ch(color.b * a);
    px[o + 3] = ch(a);
  }
  return px;
}
