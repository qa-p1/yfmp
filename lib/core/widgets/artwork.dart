import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../utils/format.dart';

/// Cover art decoded at display size with a 150 ms fade and a music-note
/// placeholder (spec 02 §8 `ArtworkImage`). Decorative for screen readers.
class ArtworkImage extends StatelessWidget {
  const ArtworkImage({required this.url, required this.size, this.radius = Radii.artSmall, this.circle = false, super.key});

  final String? url;
  final double size;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final placeholder = ColoredBox(
      color: c.surface2,
      child: Center(
        child: Icon(YIcons.note, size: size * 0.36, color: c.text3),
      ),
    );
    Widget image;
    final u = url;
    if (u == null || u.isEmpty) {
      image = placeholder;
    } else {
      Widget frame(BuildContext _, Widget child, int? f, bool sync) => sync ? child : AnimatedOpacity(opacity: f == null ? 0 : 1, duration: Motion.fadeIn, curve: Motion.microCurve, child: child);
      Widget err(BuildContext _, Object _, StackTrace? _) => placeholder;
      image = u.startsWith('file:')
          ? Image.file(File(Uri.parse(u).toFilePath()), cacheWidth: px, fit: BoxFit.cover, frameBuilder: frame, errorBuilder: err)
          : Image.network(sizedArtwork(u, px), cacheWidth: px, fit: BoxFit.cover, frameBuilder: frame, errorBuilder: err);
      image = Stack(fit: StackFit.expand, children: [placeholder, image]);
    }
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: circle ? ClipOval(child: image) : ClipRRect(borderRadius: BorderRadius.circular(radius), child: image),
      ),
    );
  }
}

/// 2×2 collage for playlists and mixes (falls back to one cover).
class CoverCollage extends StatelessWidget {
  const CoverCollage({required this.urls, required this.size, this.radius = Radii.art, super.key});
  final List<String?> urls;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final u = urls.whereType<String>().toSet().toList();
    if (u.length < 4) return ArtworkImage(url: u.firstOrNull, size: size, radius: radius);
    final h = size / 2;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: Wrap(
          children: [for (final x in u.take(4)) ArtworkImage(url: x, size: h, radius: 0)],
        ),
      ),
    );
  }
}

/// The cover blown up behind a surface and heavily blurred (Apple Music /
/// ANM style). Cross-fades when the cover changes; with [animate] it drifts
/// slowly so the colours feel alive (off with reduce motion). The image is
/// decoded tiny since the blur throws the detail away anyway.
class BlurredArt extends StatefulWidget {
  const BlurredArt({required this.url, this.sigma = 70, this.animate = false, this.base = const Color(0xFF121214), super.key});
  final String? url;
  final double sigma;
  final bool animate;
  final Color base;

  @override
  State<BlurredArt> createState() => _BlurredArtState();
}

class _BlurredArtState extends State<BlurredArt> with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 48));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(BlurredArt old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run = widget.animate && !context.reduceMotion;
    if (run && !_drift.isAnimating) {
      _drift.repeat();
    } else if (!run && _drift.isAnimating) {
      _drift.stop();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  Widget _image(String u) {
    const px = 96;
    return u.startsWith('file:')
        ? Image.file(File(Uri.parse(u).toFilePath()), cacheWidth: px, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => const SizedBox.shrink())
        : Image.network(sizedArtwork(u, 120), cacheWidth: px, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => const SizedBox.shrink());
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.url;
    final layer = AnimatedSwitcher(
      duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 900),
      layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: u == null || u.isEmpty ? const SizedBox.expand(key: ValueKey('none')) : SizedBox.expand(key: ValueKey(u), child: _image(u)),
    );
    // The blurred layer is laid out larger than the visible area so the
    // blur's soft edges fall outside the clip.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ColoredBox(
          color: widget.base,
          child: ClipRect(
            child: LayoutBuilder(
              builder: (context, box) {
                final side = (box.biggest.longestSide.isFinite ? box.biggest.longestSide : 800.0) * 1.5;
                return OverflowBox(
                  minWidth: side,
                  maxWidth: side,
                  minHeight: side,
                  maxHeight: side,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: widget.sigma, sigmaY: widget.sigma, tileMode: TileMode.decal),
                    child: AnimatedBuilder(
                      animation: _drift,
                      builder: (_, child) {
                        final a = _drift.value * 2 * 3.141592653589793;
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Transform.rotate(
                              angle: a,
                              child: Transform.scale(scale: 1.25, child: child),
                            ),
                            // A mirrored copy turning the other way mixes the
                            // cover's colours into soft moving blobs.
                            Transform.rotate(
                              angle: -a * 0.7 + 1.2,
                              child: Transform.scale(
                                scaleX: -0.8,
                                scaleY: 0.8,
                                child: ShaderMask(
                                  blendMode: BlendMode.dstIn,
                                  shaderCallback: (r) => const RadialGradient(colors: [Color(0xCCFFFFFF), Color(0x00FFFFFF)]).createShader(r),
                                  child: child,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                      child: layer,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
