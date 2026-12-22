/// A set of half-open byte ranges `[start, end)`, kept sorted and merged.
///
/// Used by the progressive fetcher to track which parts of a song are on
/// disk and which are being fetched.
class ByteRanges {
  final List<(int, int)> _r = [];

  /// The ranges, sorted, non-overlapping and non-adjacent.
  List<(int, int)> get ranges => List.unmodifiable(_r);

  bool get isEmpty => _r.isEmpty;

  /// Total bytes covered.
  int get total => _r.fold(0, (s, r) => s + r.$2 - r.$1);

  void add(int start, int end) {
    if (end <= start) return;
    var s = start;
    var e = end;
    final out = <(int, int)>[];
    var placed = false;
    for (final r in _r) {
      if (r.$2 < s) {
        out.add(r);
      } else if (r.$1 > e) {
        if (!placed) {
          out.add((s, e));
          placed = true;
        }
        out.add(r);
      } else {
        // Overlapping or touching: merge into the pending range.
        if (r.$1 < s) s = r.$1;
        if (r.$2 > e) e = r.$2;
      }
    }
    if (!placed) out.add((s, e));
    _r
      ..clear()
      ..addAll(out);
  }

  void remove(int start, int end) {
    if (end <= start) return;
    final out = <(int, int)>[];
    for (final r in _r) {
      if (r.$2 <= start || r.$1 >= end) {
        out.add(r);
        continue;
      }
      if (r.$1 < start) out.add((r.$1, start));
      if (r.$2 > end) out.add((end, r.$2));
    }
    _r
      ..clear()
      ..addAll(out);
  }

  bool contains(int pos) => _r.any((r) => r.$1 <= pos && pos < r.$2);

  /// The end of the contiguous run that covers [pos], or [pos] when [pos]
  /// isn't covered.
  int contiguousEnd(int pos) {
    for (final r in _r) {
      if (r.$1 <= pos && pos < r.$2) return r.$2;
    }
    return pos;
  }

  /// True when `[start, end)` is fully covered.
  bool covers(int start, int end) => end <= start || contiguousEnd(start) >= end;

  /// The first gap at or after [from], bounded by [limit], as `[start, end)`.
  (int, int)? firstGap(int from, int limit) {
    if (from >= limit) return null;
    var pos = from;
    for (final r in _r) {
      if (r.$2 <= pos) continue;
      if (r.$1 > pos) return (pos, r.$1 < limit ? r.$1 : limit);
      pos = r.$2;
      if (pos >= limit) return null;
    }
    return pos < limit ? (pos, limit) : null;
  }

  @override
  String toString() => _r.map((r) => '[${r.$1},${r.$2})').join(' ');
}
