import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../utils/format.dart';
import 'disk_art.dart';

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
          : Image(image: ResizeImage.resizeIfNeeded(px, null, remoteArt(sizedArtwork(u, px))), fit: BoxFit.cover, frameBuilder: frame, errorBuilder: err);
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
/// ANM style). The blur is computed once on a 64 px thumbnail and scaled up:
/// a live full-screen blur is redone on every frame by Impeller (it has no
/// raster cache), which made the player stutter. Cross-fades on change.
class BlurredArt extends StatefulWidget {
  const BlurredArt({required this.url, this.sigma = 70, this.base = const Color(0xFF121214), super.key});
  final String? url;
  final double sigma;
  final Color base;

  @override
  State<BlurredArt> createState() => _BlurredArtState();
}

class _BlurredArtState extends State<BlurredArt> {
  static const _n = 64;
  // Recent blurred thumbnails, so going back and forth costs nothing.
  static final _cache = <String, ui.Image>{};
  ui.Image? _img;
  String? _key;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(BlurredArt old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url || old.sigma != widget.sigma) unawaited(_load());
  }

  Future<void> _load() async {
    final u = widget.url;
    if (u == null || u.isEmpty) {
      if (mounted) setState(() => _set(null, null));
      return;
    }
    final key = '$u@${widget.sigma}';
    final hit = _cache.remove(key);
    if (hit != null) {
      _cache[key] = hit;
      if (mounted) setState(() => _set(hit, key));
      return;
    }
    try {
      final ImageProvider src = u.startsWith('file:') ? FileImage(File(Uri.parse(u).toFilePath())) : remoteArt(sizedArtwork(u, 120));
      final info = await _resolve(ResizeImage(src, width: _n, allowUpscaling: true));
      final w = info.image.width.toDouble();
      final h = info.image.height.toDouble();
      // Blur radius in thumbnail pixels, scaled from screen pixels.
      final sigma = (widget.sigma * _n / 800).clamp(2.0, 12.0);
      final rec = ui.PictureRecorder();
      // Overscan so the clamped edges stay out of view.
      Canvas(rec).drawImageRect(
        info.image,
        Rect.fromLTWH(0, 0, w, h),
        const Rect.fromLTWH(-_n * 0.2, -_n * 0.2, _n * 1.4, _n * 1.4),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp),
      );
      final out = await rec.endRecording().toImage(_n, _n);
      info.dispose();
      _cache[key] = out;
      // Evicted images are left to the GC: one may still be on screen.
      while (_cache.length > 8) {
        _cache.remove(_cache.keys.first);
      }
      if (mounted && widget.url == u) setState(() => _set(out, key));
    } on Object {
      if (mounted && widget.url == u) setState(() => _set(null, null));
    }
  }

  void _set(ui.Image? img, String? key) {
    _img = img;
    _key = key;
  }

  static Future<ImageInfo> _resolve(ImageProvider p) {
    final done = Completer<ImageInfo>();
    final stream = p.resolve(ImageConfiguration.empty);
    late final ImageStreamListener l;
    l = ImageStreamListener(
      (info, _) {
        stream.removeListener(l);
        if (!done.isCompleted) done.complete(info);
      },
      onError: (Object e, StackTrace? st) {
        stream.removeListener(l);
        if (!done.isCompleted) done.completeError(e, st);
      },
    );
    stream.addListener(l);
    return done.future;
  }

  @override
  Widget build(BuildContext context) {
    final img = _img;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ColoredBox(
          color: widget.base,
          child: AnimatedSwitcher(
            duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 900),
            layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
            child: img == null
                ? const SizedBox.expand(key: ValueKey('none'))
                : SizedBox.expand(
                    key: ValueKey(_key),
                    child: RawImage(image: img, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
                  ),
          ),
        ),
      ),
    );
  }
}
