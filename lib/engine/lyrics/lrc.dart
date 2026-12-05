import '../models.dart';

final _tag = RegExp(r'\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]');
final _offset = RegExp(r'^\[offset:\s*([+-]?\d+)\s*\]', caseSensitive: false);
final _meta = RegExp(r'^\[(ar|ti|al|by|length|re|ve|au|#):', caseSensitive: false);
final _word = RegExp(r'<\d{1,3}:\d{1,2}(?:[.:]\d{1,3})?>');

/// True when [text] contains at least one LRC timestamp line.
bool looksLikeLrc(String text) => RegExp(r'^\s*\[\d{1,3}:\d{1,2}(?:[.:]\d{1,3})?\]', multiLine: true).hasMatch(text);

/// Parses LRC (spec 04 §9): `[mm:ss.xx]`, several stamps per line,
/// `[offset:±ms]`, and enhanced word tags (stripped; v1 renders lines).
List<LyricLine> parseLrc(String text) {
  var offset = 0;
  final out = <LyricLine>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final off = _offset.firstMatch(line);
    if (off != null) {
      offset = int.parse(off.group(1)!);
      continue;
    }
    if (_meta.hasMatch(line)) continue;
    final stamps = <int>[];
    var rest = line;
    while (true) {
      final m = _tag.matchAsPrefix(rest);
      if (m == null) break;
      final min = int.parse(m.group(1)!);
      final sec = int.parse(m.group(2)!);
      final frac = m.group(3);
      var ms = 0;
      if (frac != null) {
        ms = switch (frac.length) {
          1 => int.parse(frac) * 100,
          2 => int.parse(frac) * 10,
          _ => int.parse(frac.substring(0, 3)),
        };
      }
      stamps.add(min * 60000 + sec * 1000 + ms);
      rest = rest.substring(m.end);
    }
    if (stamps.isEmpty) continue;
    final words = rest.replaceAll(_word, '').trim();
    for (final s in stamps) {
      // A positive [offset] shifts lyrics earlier (LRC convention).
      out.add(LyricLine((s - offset).clamp(0, 1 << 31), words));
    }
  }
  out.sort((a, b) => a.startMs.compareTo(b.startMs));
  return out;
}

/// Serialises lines back to LRC (used by the lyrics editor).
String toLrc(List<LyricLine> lines) {
  String two(int n) => n.toString().padLeft(2, '0');
  return lines
      .map((l) {
        final m = l.startMs ~/ 60000;
        final s = (l.startMs % 60000) ~/ 1000;
        final cs = (l.startMs % 1000) ~/ 10;
        return '[${two(m)}:${two(s)}.${two(cs)}]${l.text}';
      })
      .join('\n');
}

/// Index of the active line at [positionMs], or -1 before the first.
int activeLineIndex(List<LyricLine> lines, int positionMs) {
  var lo = 0;
  var hi = lines.length - 1;
  var ans = -1;
  while (lo <= hi) {
    final mid = (lo + hi) >> 1;
    if (lines[mid].startMs <= positionMs) {
      ans = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }
  return ans;
}
