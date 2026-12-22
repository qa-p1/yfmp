import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderFamily;
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/theme.dart';
import '../../data/repositories/settings_repository.dart';
import '../player/controls.dart';

/// The two glow colours for the current track: the cover's own hue and a
/// neighbour 40° round the wheel, both at a mid tone so they read on the
/// dark base. Falls back to the brand accent with nothing playing.
final Provider<List<Color>?> glowColorsProvider = Provider<List<Color>?>((ref) {
  final art = ref.watch(nowPlayingProvider.select((n) => n.art));
  ref.watch(settingsTickProvider);
  final on = ref.read(servicesProvider).settings.get(Settings.coverTint);
  if (art == null || !on) return null;
  final p = ref.watch(paletteProvider(art)).value;
  return p == null ? null : glowFromSeed(p.seed, p.chroma);
});

/// Glow colours for one cover (album, playlist and artist pages).
final ProviderFamily<List<Color>?, String> coverGlowProvider = Provider.family<List<Color>?, String>((ref, url) {
  ref.watch(settingsTickProvider);
  if (!ref.read(servicesProvider).settings.get(Settings.coverTint)) return null;
  final p = ref.watch(paletteProvider(url)).value;
  return p == null ? null : glowFromSeed(p.seed, p.chroma);
});

/// The cover's hue at tone 55 and a neighbour 40° on at tone 45 (pure).
List<Color> glowFromSeed(int seed, double chroma) {
  final hct = Hct.fromInt(seed);
  final c = chroma.clamp(30, 60).toDouble();
  return [Color(TonalPalette.of(hct.hue, c).get(55)), Color(TonalPalette.of((hct.hue + 40) % 360, c).get(45))];
}

/// Soft light in the playing cover's colours at the top of a page: two
/// blurred blobs that drift slowly while music plays and fade into the page
/// background.
///
/// Like the player backdrop, the glow is a small opaque image computed once
/// per colour pair (no alpha gradients: Impeller bands them), so each frame
/// is a single scaled image draw. Static with reduced motion.
class ArtGlow extends ConsumerStatefulWidget {
  const ArtGlow({this.height = 470, this.colors, super.key});

  /// Null fills the parent.
  final double? height;

  /// Fixed colours instead of the playing cover's (first run, no track).
  final List<Color>? colors;

  @override
  ConsumerState<ArtGlow> createState() => _ArtGlowState();
}

class _ArtGlowState extends ConsumerState<ArtGlow> with SingleTickerProviderStateMixin {
  static const _w = 48;
  static const _h = 40;
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 28));
  ui.Image? _field;
  List<Color>? _built;
  Color? _base;
  int _gen = 0;

  @override
  void dispose() {
    _clock.dispose();
    _field?.dispose();
    super.dispose();
  }

  Future<void> _build(List<Color> colors, Color base) async {
    final gen = ++_gen;
    final px = glowPixels(colors, base, _w, _h);
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(px, _w, _h, ui.PixelFormat.rgba8888, done.complete);
    final img = await done.future;
    if (!mounted || gen != _gen) {
      img.dispose();
      return;
    }
    final old = _field;
    setState(() => _field = img);
    // Let the cross-fade finish before releasing the old image.
    unawaited(Future<void>.delayed(const Duration(milliseconds: 1400), () => old?.dispose()));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // With nothing playing the page stays calm: a faint warm tint, not a glow.
    final cover = widget.colors ?? ref.watch(glowColorsProvider);
    final colors = cover ?? [Color.lerp(c.bg, c.accent, 0.3)!, Color.lerp(c.bg, c.accent, 0.12)!];
    if (!listEquals(colors, _built) || c.bg != _base) {
      _built = colors;
      _base = c.bg;
      unawaited(_build(colors, c.bg));
    }
    // Drifts only while music plays: a still page costs no battery.
    final playing = ref.watch(playbackProvider.select((v) => v.value?.playing ?? false));
    final animate = playing && !context.reduceMotion && TickerMode.valuesOf(context).enabled;
    if (animate && !_clock.isAnimating) {
      _clock.repeat(reverse: true);
    } else if (!animate && _clock.isAnimating) {
      _clock.stop();
    }
    final f = _field;
    return IgnorePointer(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 1200),
            child: f == null ? const SizedBox.expand() : CustomPaint(key: ValueKey(f), painter: _GlowPainter(_clock, f), size: Size.infinite),
          ),
        ),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.clock, this.image) : super(repaint: clock);
  final Animation<double> clock;
  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Ease in and out like the mockup's alternate drift (46 px, 34 px, ×1.18).
    final t = Curves.easeInOut.transform(clock.value);
    final dst = Rect.fromLTWH(-size.width * 0.2, -size.height * 0.12, size.width * 1.4, size.height * 1.12);
    canvas
      ..save()
      ..translate(dst.center.dx + 30 * t, dst.center.dy + 22 * t)
      ..scale(1 + 0.1 * sin(t * pi / 2));
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas
      ..drawImageRect(image, src, Rect.fromCenter(center: Offset.zero, width: dst.width, height: dst.height), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.image != image;
}

/// RGBA pixels of a [w]×[h] opaque glow field: two soft blobs of [colors]
/// near the top over [base]. The bottom rows are exactly [base], so the
/// glow fades into the page with no visible edge. Pure, for tests.
Uint8List glowPixels(List<Color> colors, Color base, int w, int h) {
  const homes = [Offset(0.3, 0.26), Offset(0.74, 0.4)];
  const strength = [0.5, 0.42];
  final sigma = w * 0.2;
  final px = Uint8List(w * h * 4);
  int ch(double v) => (v * 255).round().clamp(0, 255);
  for (var y = 0; y < h; y++) {
    // Fade the whole field to the base over the lower third.
    final fade = (1 - ((y / (h - 1)) - 0.62) / 0.38).clamp(0.0, 1.0);
    for (var x = 0; x < w; x++) {
      var r = base.r;
      var g = base.g;
      var b = base.b;
      for (var i = 0; i < colors.length && i < homes.length; i++) {
        final dx = x - homes[i].dx * w;
        final dy = y - homes[i].dy * h;
        final k = strength[i] * fade * exp(-(dx * dx + dy * dy) / (2 * sigma * sigma));
        final c = colors[i];
        r += (c.r - r) * k;
        g += (c.g - g) * k;
        b += (c.b - b) * k;
      }
      final o = (y * w + x) * 4;
      px[o] = ch(r);
      px[o + 1] = ch(g);
      px[o + 2] = ch(b);
      px[o + 3] = 255;
    }
  }
  return px;
}
