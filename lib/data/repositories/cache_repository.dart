import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../engine/models.dart';
import '../db/database.dart';
import 'library_repository.dart';

/// Device-only caches (spec 06 §3 L tables): YouTube pages for instant
/// paint/offline, resolved streams, the stream cache index, lyrics and
/// artwork palettes.
class CacheRepository {
  CacheRepository(this.db);
  final AppDatabase db;

  // ------------------------------------------------------------ yt_cache

  Future<(String json, bool fresh)?> getPage(String key) async {
    final r = await (db.select(db.ytCache)..where((c) => c.key.equals(key))).getSingleOrNull();
    if (r == null) return null;
    return (r.json, nowMs() - r.fetchedAt < r.ttlMs);
  }

  Future<void> putPage(String key, String json, Duration ttl) => db.into(db.ytCache).insertOnConflictUpdate(YtCacheRow(key: key, json: json, fetchedAt: nowMs(), ttlMs: ttl.inMilliseconds));

  // ----------------------------------------------------- resolved streams

  Future<ResolvedStream?> resolved(String trackId) async {
    final r = await (db.select(db.resolvedStreams)..where((c) => c.trackId.equals(trackId))).getSingleOrNull();
    if (r == null) return null;
    final j = (jsonDecode(r.json) as Map).cast<String, Object?>();
    if (j['v'] != ResolvedStream.cacheVersion) return null;
    final s = ResolvedStream.fromJson(j);
    return s.isFresh ? s : null;
  }

  Future<void> putResolved(String trackId, ResolvedStream s) =>
      db.into(db.resolvedStreams).insertOnConflictUpdate(ResolvedStreamRow(trackId: trackId, json: jsonEncode(s.toJson()), expiresAt: s.expiresAt.millisecondsSinceEpoch));

  Future<void> dropResolved(String trackId) => (db.delete(db.resolvedStreams)..where((c) => c.trackId.equals(trackId))).go();

  // --------------------------------------------------------- stream cache

  Future<String?> cachedFile(String trackId) async {
    final r = await (db.select(db.streamCache)..where((c) => c.trackId.equals(trackId) & c.complete.equals(true))).getSingleOrNull();
    if (r == null) return null;
    if (!File(r.filePath).existsSync()) {
      await (db.delete(db.streamCache)..where((c) => c.trackId.equals(trackId))).go();
      return null;
    }
    await (db.update(db.streamCache)..where((c) => c.trackId.equals(trackId))).write(StreamCacheCompanion(lastAccessAt: Value(nowMs())));
    return r.filePath;
  }

  Future<void> putCached(String trackId, String path, int bytes) =>
      db.into(db.streamCache).insertOnConflictUpdate(StreamCacheRow(trackId: trackId, filePath: path, bytes: bytes, complete: true, lastAccessAt: nowMs()));

  Future<int> cacheBytes() async {
    final r = await db.customSelect('SELECT COALESCE(SUM(bytes), 0) AS b FROM stream_cache').getSingle();
    return r.read<int>('b');
  }

  /// Evicts least-recently used entries over [limitBytes] and entries older
  /// than [retention] (spec 04 §6.2).
  Future<int> pruneCache({required int limitBytes, required Duration retention}) async {
    final rows = await (db.select(db.streamCache)..orderBy([(c) => OrderingTerm.asc(c.lastAccessAt)])).get();
    var total = rows.fold<int>(0, (s, r) => s + r.bytes);
    final cutoff = nowMs() - retention.inMilliseconds;
    var freed = 0;
    for (final r in rows) {
      if (total <= limitBytes && r.lastAccessAt >= cutoff) continue;
      try {
        final f = File(r.filePath);
        if (f.existsSync()) await f.delete();
      } on FileSystemException {
        // Ignore: entry is removed either way.
      }
      await (db.delete(db.streamCache)..where((c) => c.trackId.equals(r.trackId))).go();
      total -= r.bytes;
      freed += r.bytes;
    }
    return freed;
  }

  Future<void> clearStreamCache() async {
    for (final r in await db.select(db.streamCache).get()) {
      final f = File(r.filePath);
      if (f.existsSync()) await f.delete();
    }
    await db.delete(db.streamCache).go();
  }

  // --------------------------------------------------------------- lyrics

  /// Once: forget every "no lyrics" remembered by versions before 0.4.0,
  /// which also remembered offline lookups that way for a week.
  Future<void> forgetOldLyricsMisses() async {
    if (await db.kvGet('lyrics_misses_reset_v1') != null) return;
    await (db.delete(db.lyricsCache)..where((c) => c.notFound.equals(true))).go();
    await db.kvSet('lyrics_misses_reset_v1', '1');
  }

  Future<LyricsCacheRow?> lyrics(String trackId) => (db.select(db.lyricsCache)..where((c) => c.trackId.equals(trackId))).getSingleOrNull();

  Future<void> putLyrics(String trackId, {required String? text, required bool lrc, required String provider}) =>
      db.into(db.lyricsCache).insertOnConflictUpdate(LyricsCacheRow(trackId: trackId, kind: lrc ? 'lrc' : 'plain', body: text, provider: provider, fetchedAt: nowMs(), notFound: text == null));

  // -------------------------------------------------------------- palettes

  Future<ArtworkPaletteRow?> palette(String url) => (db.select(db.artworkPalettes)..where((c) => c.url.equals(url))).getSingleOrNull();

  Future<void> putPalette(String url, int seed, double chroma) => db.into(db.artworkPalettes).insertOnConflictUpdate(ArtworkPaletteRow(url: url, seedArgb: seed, chroma: chroma, computedAt: nowMs()));
}
