/// Recent searches shown once each: entries whose names match ignoring
/// case and spaces are the same search. Where a typed search and something
/// you opened (a song, an artist, an album) share a name, the opened one
/// stays, in the newer of the two places. Rows come newest first; [limit]
/// at most.
List<T> dedupeRecentSearches<T>(List<T> rows, {required String Function(T) label, required bool Function(T) isQuery, int limit = 8}) {
  String key(T r) => label(r).trim().toLowerCase();
  final opened = <String, T>{};
  for (final r in rows) {
    if (!isQuery(r)) opened.putIfAbsent(key(r), () => r);
  }
  final out = <T>[];
  final queries = <String>{};
  for (final r in rows) {
    final k = key(r);
    if (isQuery(r)) {
      if (!queries.add(k)) continue;
      final item = opened[k];
      if (item == null) {
        out.add(r);
      } else if (!out.contains(item)) {
        out.add(item);
      }
    } else if (!out.contains(r)) {
      out.add(r);
    }
  }
  return out.take(limit).toList();
}
