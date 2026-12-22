import '../models.dart';

/// The songs whose related tracks feed a playlist's suggestions: the newest
/// three first, so a song you just added changes the picks straight away.
/// Each [round] (a tap on refresh) moves on to the next three, wrapping.
List<String> suggestionSeeds(List<Track> playlist, {required int round, int count = 3}) {
  final ids = [for (final t in playlist.reversed) ?t.videoId];
  if (ids.isEmpty) return const [];
  final n = count > ids.length ? ids.length : count;
  final start = (round * count) % ids.length;
  return [for (var i = 0; i < n; i++) ids[(start + i) % ids.length]];
}

/// Ranks songs related to the seeds for a playlist: songs by artists the
/// playlist already leans on come first, then songs several seeds agree on.
/// Leaves out what the playlist has and anything in [exclude] (shown before
/// refresh), keeps two songs per artist at most, and returns up to [limit].
List<Track> rankPlaylistSuggestions(List<Track> playlist, Map<String, List<Track>> relatedBySeed, {Set<String> exclude = const {}, int limit = 10}) {
  final have = {for (final t in playlist) t.id};
  final artistWeight = <String, int>{};
  for (final t in playlist) {
    for (final a in t.artists) {
      final k = a.name.toLowerCase();
      artistWeight[k] = (artistWeight[k] ?? 0) + 1;
    }
  }
  // Round-robin across seeds so no single seed fills the list.
  final order = <String, Track>{};
  final seen = <String, int>{};
  final lists = relatedBySeed.values.toList();
  final longest = lists.fold<int>(0, (m, l) => l.length > m ? l.length : m);
  for (var i = 0; i < longest; i++) {
    for (final l in lists) {
      if (i >= l.length) continue;
      final t = l[i];
      if (have.contains(t.id) || exclude.contains(t.id)) continue;
      seen[t.id] = (seen[t.id] ?? 0) + 1;
      order.putIfAbsent(t.id, () => t);
    }
  }
  final position = {for (final (i, id) in order.keys.indexed) id: i};
  int score(Track t) => 2 * t.artists.fold<int>(0, (m, a) => (artistWeight[a.name.toLowerCase()] ?? 0) > m ? artistWeight[a.name.toLowerCase()]! : m) + (seen[t.id] ?? 0);
  final ranked = order.values.toList()
    ..sort((a, b) {
      final d = score(b).compareTo(score(a));
      return d != 0 ? d : position[a.id]!.compareTo(position[b.id]!);
    });
  final perArtist = <String, int>{};
  final out = <Track>[];
  for (final t in ranked) {
    final a = (t.primaryArtist ?? '').toLowerCase();
    if ((perArtist[a] ?? 0) >= 2) continue;
    perArtist[a] = (perArtist[a] ?? 0) + 1;
    out.add(t);
    if (out.length >= limit) break;
  }
  return out;
}
