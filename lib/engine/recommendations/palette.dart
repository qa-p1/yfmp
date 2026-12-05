import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:http/http.dart' as http;
import 'package:material_color_utilities/material_color_utilities.dart';

import '../../core/logging/log.dart';
import '../../core/utils/lru.dart';
import '../../data/repositories/cache_repository.dart';

/// Seed colour + chroma picked from a cover (spec 02 §2.4). Tones are
/// derived on demand with [TonalPalette].
class ArtPalette {
  const ArtPalette(this.seed, this.chroma);
  final int seed;
  final double chroma;

  TonalPalette get tonal {
    final hct = Hct.fromInt(seed);
    return TonalPalette.of(hct.hue, chroma.clamp(16, 48));
  }

  /// True when the seed is colourful enough to replace the brand accent.
  bool get vivid => chroma >= 24;
}

/// Picks a cover's palette once and caches it in memory and the DB.
class PaletteService {
  PaletteService(this.cache, {http.Client? client}) : _http = client ?? http.Client();

  final CacheRepository cache;
  final http.Client _http;
  final _mem = LruCache<String, ArtPalette>(200, const Duration(days: 1));
  final _inflight = <String, Future<ArtPalette?>>{};

  ArtPalette? peek(String? url) => url == null ? null : _mem[url];

  Future<ArtPalette?> forUrl(String? url) {
    if (url == null || url.isEmpty) return Future.value();
    final m = _mem[url];
    if (m != null) return Future.syncValue(m);
    // Block body on purpose: `() => _inflight.remove(url)` would return
    // this very future, and whenComplete would wait on itself forever.
    return _inflight[url] ??= _compute(url).whenComplete(() {
      _inflight.remove(url);
    });
  }

  Future<ArtPalette?> _compute(String url) async {
    try {
      final stored = await cache.palette(url);
      if (stored != null) {
        final p = ArtPalette(stored.seedArgb, stored.chroma);
        _mem[url] = p;
        return p;
      }
      final bytes = await _load(url);
      if (bytes == null) return null;
      final pixels = await _pixels(bytes);
      if (pixels == null) return null;
      final seed = await quantizeSeed(pixels);
      final p = ArtPalette(seed, Hct.fromInt(seed).chroma);
      _mem[url] = p;
      await cache.putPalette(url, p.seed, p.chroma);
      return p;
    } on Object catch (e) {
      Log.d('palette', 'failed for cover: $e');
      return null;
    }
  }

  Future<Uint8List?> _load(String url) async {
    final uri = Uri.parse(url);
    if (uri.scheme == 'file') {
      final f = File(uri.toFilePath());
      return f.existsSync() ? f.readAsBytes() : null;
    }
    final res = await _http.get(uri).timeout(const Duration(seconds: 15));
    return res.statusCode == 200 ? res.bodyBytes : null;
  }

  /// Decodes at 128×128 and returns ARGB ints.
  static Future<List<int>?> _pixels(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 128, targetHeight: 128);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData();
    frame.image.dispose();
    codec.dispose();
    if (data == null) return null;
    final out = <int>[];
    for (var i = 0; i + 3 < data.lengthInBytes; i += 4) {
      final a = data.getUint8(i + 3);
      if (a < 255) continue;
      out.add(0xFF000000 | data.getUint8(i) << 16 | data.getUint8(i + 1) << 8 | data.getUint8(i + 2));
    }
    return out;
  }

  /// QuantizerCelebi (128 colours) + Score, off the UI isolate.
  static Future<int> quantizeSeed(List<int> pixels) => Isolate.run(() async {
    final q = await QuantizerCelebi().quantize(pixels, 128);
    final ranked = Score.score(q.colorToCount, desired: 1);
    return ranked.first;
  });
}
