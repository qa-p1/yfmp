import '../models.dart';

/// Where an exported song goes, as path parts: `Artist/Album/NN Title.ext`.
/// Songs without an album go under `Singles`. Every part is safe on
/// Windows, macOS, Linux and Android.
List<String> exportPath(Track t, String ext) {
  final artist = _safe(t.artists.firstOrNull?.name, 'Unknown artist');
  final album = _safe(t.albumTitle, 'Singles');
  final title = _safe(t.title, _safe(t.id, 'Song'));
  final hasAlbum = (t.albumTitle ?? '').trim().isNotEmpty;
  final no = !hasAlbum || t.trackNo == null ? '' : (t.discNo != null && t.discNo! > 1 ? '${t.discNo}-' : '') + '${t.trackNo}'.padLeft(2, '0');
  return [artist, album, '${no.isEmpty ? '' : '$no '}$title.$ext'];
}

String _safe(String? s, String fallback) {
  var out = (s ?? '').replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_').trim();
  // Windows drops trailing dots and spaces, which would merge folders.
  out = out.replaceAll(RegExp(r'[. ]+$'), '');
  if (out.length > 120) out = out.substring(0, 120).trim();
  return out.isEmpty ? fallback : out;
}

/// Ids of the most played songs from `(trackId, startedAt)` plays: at least
/// two plays each, most plays first, ties broken by the latest play.
List<String> mostPlayed(Iterable<(String, int)> plays, {required int limit}) {
  if (limit <= 0) return const [];
  final count = <String, int>{};
  final last = <String, int>{};
  for (final (id, at) in plays) {
    count[id] = (count[id] ?? 0) + 1;
    if (at > (last[id] ?? -1)) last[id] = at;
  }
  final ids = [
    for (final e in count.entries)
      if (e.value >= 2) e.key,
  ]..sort((a, b) => count[b] != count[a] ? count[b]!.compareTo(count[a]!) : last[b]!.compareTo(last[a]!));
  return ids.take(limit).toList();
}

/// Downloaded songs of one album, for storage use and remove-all.
class AlbumStorage {
  AlbumStorage(this.key, this.title, this.artist);
  final String key;
  final String title;
  final String artist;
  final tracks = <Track>[];
  int bytes = 0;
}

/// Groups `(track, bytes)` by album, biggest first; album-less songs share
/// one `Singles` group.
List<AlbumStorage> byAlbum(Iterable<(Track, int)> items) {
  final groups = <String, AlbumStorage>{};
  for (final (t, bytes) in items) {
    final title = (t.albumTitle ?? '').trim();
    final key = t.albumId ?? (title.isEmpty ? '' : title.toLowerCase());
    final g = groups.putIfAbsent(key, () => AlbumStorage(key, key.isEmpty ? 'Singles' : title, key.isEmpty ? '' : t.artistLine));
    g.tracks.add(t);
    g.bytes += bytes;
  }
  return groups.values.toList()..sort((a, b) => b.bytes.compareTo(a.bytes));
}
