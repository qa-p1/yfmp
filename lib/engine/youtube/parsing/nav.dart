// Defensive JSON navigation for InnerTube responses (port of ANM parsing.py
// helpers). Every function tolerates unknown shapes and returns null/empty.

typedef J = Map<String, Object?>;

J? asMap(Object? v) => v is Map<String, Object?> ? v : (v is Map ? v.cast() : null);
List<Object?> asList(Object? v) => v is List ? v.cast<Object?>() : const [];

/// Follows a path of keys/indexes: `dig(raw, ['a', 0, 'b'])`.
Object? dig(Object? v, List<Object> path) {
  var cur = v;
  for (final p in path) {
    if (p is int) {
      final l = asList(cur);
      if (p >= l.length) return null;
      cur = l[p];
    } else {
      cur = asMap(cur)?[p];
    }
    if (cur == null) return null;
  }
  return cur;
}

/// Every map stored under [key] anywhere in the tree, depth-first in order.
Iterable<J> walk(Object? v, String key) sync* {
  if (v is Map) {
    final r = v[key];
    if (r is Map) yield r.cast<String, Object?>();
    for (final child in v.values) {
      yield* walk(child, key);
    }
  } else if (v is List) {
    for (final child in v) {
      yield* walk(child, key);
    }
  }
}

/// All strings anywhere in the tree.
Iterable<String> walkStrings(Object? v) sync* {
  if (v is String) {
    yield v;
  } else if (v is Map) {
    for (final c in v.values) {
      yield* walkStrings(c);
    }
  } else if (v is List) {
    for (final c in v) {
      yield* walkStrings(c);
    }
  }
}

List<J> runs(Object? v) {
  final m = asMap(v);
  if (m == null) return const [];
  final r = m['runs'];
  if (r is List) {
    return [
      for (final x in r)
        if (asMap(x) != null) asMap(x)!,
    ];
  }
  final simple = m['simpleText'];
  return simple is String
      ? [
          {'text': simple},
        ]
      : const [];
}

String runsText(Object? v) => runs(v).map((r) => r['text'] as String? ?? '').join().trim();

String? headerTitle(Object? v) {
  if (v is Map) {
    final t = runsText(v);
    if (t.isNotEmpty) return t;
    for (final c in v.values) {
      final f = headerTitle(c);
      if (f != null) return f;
    }
  } else if (v is List) {
    for (final c in v) {
      final f = headerTitle(c);
      if (f != null) return f;
    }
  }
  return null;
}

String? videoIdOf(J? endpoint) {
  if (endpoint == null) return null;
  return dig(endpoint, ['watchEndpoint', 'videoId']) as String? ?? endpoint['videoId'] as String?;
}

String? browseIdOf(J? endpoint) {
  if (endpoint == null) return null;
  return dig(endpoint, ['browseEndpoint', 'browseId']) as String? ?? endpoint['browseId'] as String?;
}

String? browseParamsOf(J? endpoint) => endpoint == null ? null : dig(endpoint, ['browseEndpoint', 'params']) as String?;

String? playlistIdOf(J? endpoint) {
  if (endpoint == null) return null;
  return dig(endpoint, ['watchEndpoint', 'playlistId']) as String? ?? dig(endpoint, ['watchPlaylistEndpoint', 'playlistId']) as String? ?? endpoint['playlistId'] as String?;
}

String? pageTypeOf(Object? v) {
  if (v is Map) {
    final p = v['pageType'];
    if (p is String) return p;
    for (final c in v.values) {
      final f = pageTypeOf(c);
      if (f != null) return f;
    }
  } else if (v is List) {
    for (final c in v) {
      final f = pageTypeOf(c);
      if (f != null) return f;
    }
  }
  return null;
}

J? findEndpoint(Object? v) {
  if (v is Map) {
    for (final k in const ['watchEndpoint', 'browseEndpoint', 'watchPlaylistEndpoint']) {
      if (v[k] is Map) return v.cast<String, Object?>();
    }
    for (final c in v.values) {
      final f = findEndpoint(c);
      if (f != null) return f;
    }
  } else if (v is List) {
    for (final c in v) {
      final f = findEndpoint(c);
      if (f != null) return f;
    }
  }
  return null;
}

/// Largest thumbnail URL in the subtree, upgraded to 544px for covers.
String? bestThumbnail(Object? v) {
  String? best;
  var bestArea = -1;
  void visit(Object? n) {
    if (n is Map) {
      final thumbs = n['thumbnails'];
      if (thumbs is List) {
        for (final t in thumbs) {
          final m = asMap(t);
          final url = m?['url'];
          if (url is! String) continue;
          final area = ((m!['width'] as num?) ?? 0).toInt() * ((m['height'] as num?) ?? 0).toInt();
          if (area >= bestArea) {
            best = url;
            bestArea = area;
          }
        }
        return;
      }
      n.values.forEach(visit);
    } else if (n is List) {
      n.forEach(visit);
    }
  }

  visit(v);
  return best == null ? null : upscaleArtwork(best!);
}

/// googleusercontent covers accept a size suffix; ask for 544px squares.
String upscaleArtwork(String url, [int size = 544]) {
  final u = url.startsWith('//') ? 'https:$url' : url;
  final m = RegExp(r'=w\d+-h\d+[^/]*$').firstMatch(u);
  if (m != null && u.contains('googleusercontent.com')) {
    return '${u.substring(0, m.start)}=w$size-h$size-l90-rj';
  }
  return u;
}

bool hasExplicitBadge(Object? v) {
  if (v is Map) {
    if (v['iconType'] == 'MUSIC_EXPLICIT_BADGE') return true;
    return v.values.any(hasExplicitBadge);
  }
  if (v is List) return v.any(hasExplicitBadge);
  return false;
}

String? findContinuation(Object? v) {
  if (v is Map) {
    final cmd = asMap(v['continuationCommand']);
    if (cmd?['token'] is String) return cmd!['token']! as String;
    final nc = asMap(v['nextContinuationData']);
    if (nc?['continuation'] is String) return nc!['continuation']! as String;
    for (final c in v.values) {
      final f = findContinuation(c);
      if (f != null) return f;
    }
  } else if (v is List) {
    for (final c in v) {
      final f = findContinuation(c);
      if (f != null) return f;
    }
  }
  return null;
}

final _durationRe = RegExp(r'\b(?:(\d{1,2}):)?(\d{1,2}):(\d{2})\b');

int? durationFromTexts(Iterable<String> texts) {
  for (final t in texts.toList().reversed) {
    final m = _durationRe.firstMatch(t);
    if (m != null) {
      final h = int.parse(m.group(1) ?? '0');
      return (h * 3600 + int.parse(m.group(2)!) * 60 + int.parse(m.group(3)!)) * 1000;
    }
  }
  return null;
}

final _metricRe = RegExp(r'\b(?:plays?|views?|songs?|minutes?|hours?|subscribers?|monthly audience)\b');
const _kindWords = {'song', 'songs', 'album', 'single', 'ep', 'playlist', 'video', 'artist', 'episode', 'podcast'};

bool looksLikeMetric(String text) {
  final n = text.trim().toLowerCase();
  return _metricRe.hasMatch(n) || RegExp(r'^\d{4}$').hasMatch(n) || _kindWords.contains(n);
}

String normalizedTitle(String s) => s.toLowerCase().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).join(' ');
