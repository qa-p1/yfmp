import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../engine/models.dart';
import '../db/database.dart';
import 'sync_writer.dart';

const _uuid = Uuid();
String newId() => _uuid.v7();
int nowMs() => DateTime.now().millisecondsSinceEpoch;

/// Personal library: tracks, likes, saves, follows, history and the
/// small synced tables (spec 06 §3). Deletes are tombstones.
class LibraryRepository {
  LibraryRepository(this.db, this.sync);

  final AppDatabase db;
  final SyncWriter sync;

  Future<void> put<D extends DataClass>(TableInfo<Table, D> table, D row, String name, String id) async {
    await db.into(table).insertOnConflictUpdate(row as Insertable<D>);
    await sync.enqueue(name, id, row.toJson());
  }

  // ------------------------------------------------------------- tracks

  static Track rowToTrack(TrackRow r) => Track(
    id: r.id,
    title: r.title,
    artists: [for (final a in jsonDecode(r.artistsJson) as List<Object?>) ArtistRef.fromJson((a! as Map).cast())],
    albumId: r.albumId,
    albumTitle: r.albumTitle,
    durationMs: r.durationMs,
    artworkUrl: r.artworkUrl,
    explicit: r.explicit,
    year: r.year,
    trackNo: r.trackNo,
    discNo: r.discNo,
    loudnessDb: r.loudnessDb,
  );

  TrackRow _trackRow(Track t, ({String hlc, String device}) s, {String? localDeviceId, String? localRelPath}) => TrackRow(
    id: t.id,
    source: t.source.name,
    title: t.title,
    artistsJson: jsonEncode([for (final a in t.artists) a.toJson()]),
    albumId: t.albumId,
    albumTitle: t.albumTitle,
    durationMs: t.durationMs,
    artworkUrl: t.artworkUrl,
    explicit: t.explicit,
    year: t.year,
    trackNo: t.trackNo,
    discNo: t.discNo,
    loudnessDb: t.loudnessDb,
    localDeviceId: localDeviceId,
    localRelPath: localRelPath,
    hlc: s.hlc,
    deleted: false,
    updatedBy: s.device,
  );

  /// A stored song whose artist was lost when it was saved.
  static bool noArtists(TrackRow r) => r.artistsJson == '[]' || r.artistsJson.isEmpty;

  /// Stores track metadata the first time personal data references it, and
  /// fills in missing artwork, length, album or artist later without
  /// churning sync.
  Future<void> ensureTracks(Iterable<Track> tracks, {String? localDeviceId}) async {
    final list = tracks.toList();
    if (list.isEmpty) return;
    final existing = {for (final r in await (db.select(db.tracks)..where((t) => t.id.isIn(list.map((e) => e.id)))).get()) r.id: r};
    await db.transaction(() async {
      for (final t in list) {
        final e = existing[t.id];
        final needsUpdate =
            e == null ||
            (e.artworkUrl == null && t.artworkUrl != null) ||
            (e.durationMs == null && t.durationMs != null) ||
            (e.albumId == null && t.albumId != null) ||
            (noArtists(e) && t.artists.isNotEmpty);
        if (!needsUpdate) continue;
        final merged = e == null
            ? t
            : rowToTrack(e).copyWith(
                artworkUrl: e.artworkUrl ?? t.artworkUrl,
                durationMs: e.durationMs ?? t.durationMs,
                albumId: e.albumId ?? t.albumId,
                albumTitle: e.albumTitle ?? t.albumTitle,
                artists: noArtists(e) ? t.artists : null,
              );
        final row = _trackRow(merged, sync.stamp(), localDeviceId: localDeviceId ?? e?.localDeviceId, localRelPath: e?.localRelPath);
        await put(db.tracks, row, 'tracks', row.id);
      }
    });
  }

  Future<Track?> trackById(String id) async {
    final r = await (db.select(db.tracks)..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : rowToTrack(r);
  }

  Future<List<Track>> tracksByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = <String, TrackRow>{};
    for (var i = 0; i < ids.length; i += 500) {
      final part = ids.sublist(i, (i + 500).clamp(0, ids.length));
      for (final r in await (db.select(db.tracks)..where((t) => t.id.isIn(part))).get()) {
        rows[r.id] = r;
      }
    }
    return [
      for (final id in ids)
        if (rows[id] case final r?) rowToTrack(r),
    ];
  }

  // -------------------------------------------------------------- likes

  Stream<Set<String>> watchLikedIds() => (db.select(db.likes)..where((l) => l.deleted.equals(false))).watch().map((rows) => {for (final r in rows) r.trackId});

  Stream<List<Track>> watchLiked() {
    final q = db.select(db.likes).join([innerJoin(db.tracks, db.tracks.id.equalsExp(db.likes.trackId))])
      ..where(db.likes.deleted.equals(false))
      ..orderBy([OrderingTerm.desc(db.likes.likedAt)]);
    return q.watch().map((rows) => [for (final r in rows) rowToTrack(r.readTable(db.tracks))]);
  }

  Future<void> setLiked(Track t, bool liked) async {
    await ensureTracks([t]);
    final s = sync.stamp();
    await put(db.likes, LikeRow(trackId: t.id, likedAt: nowMs(), hlc: s.hlc, deleted: !liked, updatedBy: s.device), 'likes', t.id);
  }

  Future<bool> isLiked(String trackId) async => (await (db.select(db.likes)..where((l) => l.trackId.equals(trackId) & l.deleted.equals(false))).getSingleOrNull()) != null;

  // ---------------------------------------------------- albums, artists

  Future<void> upsertAlbum(AlbumRef a, {int? trackCount}) async {
    final s = sync.stamp();
    await put(
      db.albums,
      AlbumRow(
        id: a.id,
        title: a.title,
        artistsJson: jsonEncode([for (final x in a.artists) x.toJson()]),
        year: a.year,
        type: a.kind.name,
        artworkUrl: a.artworkUrl,
        trackCount: trackCount,
        hlc: s.hlc,
        deleted: false,
        updatedBy: s.device,
      ),
      'albums',
      a.id,
    );
  }

  Future<void> setAlbumSaved(AlbumRef a, bool saved, {int? trackCount}) async {
    if (saved) await upsertAlbum(a, trackCount: trackCount);
    final s = sync.stamp();
    await put(db.savedAlbums, SavedAlbumRow(albumId: a.id, savedAt: nowMs(), hlc: s.hlc, deleted: !saved, updatedBy: s.device), 'saved_albums', a.id);
  }

  static AlbumRef rowToAlbum(AlbumRow r) => AlbumRef(
    id: r.id,
    title: r.title,
    artists: [for (final a in jsonDecode(r.artistsJson) as List<Object?>) ArtistRef.fromJson((a! as Map).cast())],
    year: r.year,
    kind: AlbumKind.values.asNameMap()[r.type] ?? AlbumKind.album,
    artworkUrl: r.artworkUrl,
  );

  Stream<List<AlbumRef>> watchSavedAlbums() {
    final q = db.select(db.savedAlbums).join([innerJoin(db.albums, db.albums.id.equalsExp(db.savedAlbums.albumId))])
      ..where(db.savedAlbums.deleted.equals(false))
      ..orderBy([OrderingTerm.desc(db.savedAlbums.savedAt)]);
    return q.watch().map((rows) => [for (final r in rows) rowToAlbum(r.readTable(db.albums))]);
  }

  Stream<Set<String>> watchSavedAlbumIds() => (db.select(db.savedAlbums)..where((l) => l.deleted.equals(false))).watch().map((rows) => {for (final r in rows) r.albumId});

  Future<void> setArtistFollowed(ArtistSummary a, bool followed) async {
    if (followed) {
      final s0 = sync.stamp();
      await put(db.artists, ArtistRow(id: a.id, name: a.name, thumbnailUrl: a.thumbnailUrl, hlc: s0.hlc, deleted: false, updatedBy: s0.device), 'artists', a.id);
    }
    final s = sync.stamp();
    await put(db.followedArtists, FollowedArtistRow(artistId: a.id, followedAt: nowMs(), hlc: s.hlc, deleted: !followed, updatedBy: s.device), 'followed_artists', a.id);
  }

  Stream<List<ArtistSummary>> watchFollowedArtists() {
    final q = db.select(db.followedArtists).join([innerJoin(db.artists, db.artists.id.equalsExp(db.followedArtists.artistId))])
      ..where(db.followedArtists.deleted.equals(false))
      ..orderBy([OrderingTerm.asc(db.artists.name)]);
    return q.watch().map((rows) => [for (final r in rows) ArtistSummary(id: r.readTable(db.artists).id, name: r.readTable(db.artists).name, thumbnailUrl: r.readTable(db.artists).thumbnailUrl)]);
  }

  Stream<Set<String>> watchFollowedIds() => (db.select(db.followedArtists)..where((l) => l.deleted.equals(false))).watch().map((rows) => {for (final r in rows) r.artistId});

  // ------------------------------------------------------------ history

  Future<String> startListen(Track t, {String? contextType, String? contextId}) async {
    await ensureTracks([t]);
    final id = newId();
    final s = sync.stamp();
    await put(
      db.history,
      HistoryRow(
        id: id,
        trackId: t.id,
        startedAt: nowMs(),
        msPlayed: 0,
        counted: false,
        contextType: contextType,
        contextId: contextId,
        deviceId: sync.deviceId,
        hlc: s.hlc,
        deleted: false,
        updatedBy: s.device,
      ),
      'history',
      id,
    );
    return id;
  }

  Future<void> updateListen(String id, {required int msPlayed, required bool counted}) async {
    final row = await (db.select(db.history)..where((h) => h.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final s = sync.stamp();
    await put(db.history, row.copyWith(msPlayed: msPlayed, counted: counted || row.counted, hlc: s.hlc, updatedBy: s.device), 'history', id);
  }

  /// Most recent distinct tracks (newest first).
  Stream<List<Track>> watchRecentTracks({int limit = 50}) {
    final q = db.customSelect(
      'SELECT t.* FROM tracks t JOIN (SELECT track_id, MAX(started_at) AS last FROM history '
      'WHERE deleted = 0 GROUP BY track_id ORDER BY last DESC LIMIT ?) h ON h.track_id = t.id ORDER BY h.last DESC',
      variables: [Variable.withInt(limit)],
      readsFrom: {db.history, db.tracks},
    );
    return q.watch().map((rows) => [for (final r in rows) rowToTrack(db.tracks.map(r.data))]);
  }

  Stream<int> watchHistoryCount() {
    final n = db.history.id.count();
    final q = db.selectOnly(db.history)
      ..addColumns([n])
      ..where(db.history.deleted.equals(false));
    return q.watchSingle().map((r) => r.read(n) ?? 0).distinct();
  }

  Future<List<HistoryRow>> historySince(int sinceMs) =>
      (db.select(db.history)
            ..where((h) => h.startedAt.isBiggerOrEqualValue(sinceMs) & h.deleted.equals(false))
            ..orderBy([(h) => OrderingTerm.asc(h.startedAt)]))
          .get();

  Stream<List<(HistoryRow, Track)>> watchHistory({int limit = 300}) {
    final q = db.select(db.history).join([innerJoin(db.tracks, db.tracks.id.equalsExp(db.history.trackId))])
      ..where(db.history.deleted.equals(false))
      ..orderBy([OrderingTerm.desc(db.history.startedAt)])
      ..limit(limit);
    return q.watch().map((rows) => [for (final r in rows) (r.readTable(db.history), rowToTrack(r.readTable(db.tracks)))]);
  }

  Future<void> clearHistory() async {
    final rows = await (db.select(db.history)..where((h) => h.deleted.equals(false))).get();
    await db.transaction(() async {
      for (final r in rows) {
        final s = sync.stamp();
        await put(db.history, r.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'history', r.id);
      }
    });
  }

  Future<Map<String, int>> playCounts({int? sinceMs}) async {
    final rows = await db
        .customSelect(
          'SELECT track_id, COUNT(*) AS n FROM history WHERE deleted = 0 AND counted = 1 AND started_at >= ? GROUP BY track_id',
          variables: [Variable.withInt(sinceMs ?? 0)],
          readsFrom: {db.history},
        )
        .get();
    return {for (final r in rows) r.read<String>('track_id'): r.read<int>('n')};
  }

  // ----------------------------------------------------- search history

  Future<void> addSearch(String kind, String value, String label) async {
    // Two synced devices may each have made a row for the same search.
    final existing =
        await (db.select(db.searchHistory)
              ..where((s) => s.kind.equals(kind) & s.value.equals(value))
              ..orderBy([(s) => OrderingTerm.desc(s.at)])
              ..limit(1))
            .getSingleOrNull();
    final id = existing?.id ?? newId();
    final s = sync.stamp();
    await put(db.searchHistory, SearchHistoryRow(id: id, kind: kind, value: value, label: label, at: nowMs(), hlc: s.hlc, deleted: false, updatedBy: s.device), 'search_history', id);
  }

  Stream<List<SearchHistoryRow>> watchSearchHistory() =>
      (db.select(db.searchHistory)
            ..where((s) => s.deleted.equals(false))
            ..orderBy([(s) => OrderingTerm.desc(s.at)])
            ..limit(60))
          .watch();

  Future<void> removeSearch(SearchHistoryRow row) async {
    final s = sync.stamp();
    await put(db.searchHistory, row.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'search_history', row.id);
  }

  /// Clears recent searches, keeping the ids in [keep] (pinned ones).
  Future<void> clearSearches({Set<String> keep = const {}}) async {
    for (final r in await (db.select(db.searchHistory)..where((s) => s.deleted.equals(false))).get()) {
      if (!keep.contains(r.id)) await removeSearch(r);
    }
  }

  // ------------------------------------------------------- lyrics edits

  Future<LyricsEditRow?> lyricsEdit(String trackId) => (db.select(db.lyricsEdits)..where((l) => l.trackId.equals(trackId) & l.deleted.equals(false))).getSingleOrNull();

  Future<void> saveLyricsEdit(String trackId, {required bool lrc, required String text}) async {
    final s = sync.stamp();
    await put(db.lyricsEdits, LyricsEditRow(trackId: trackId, kind: lrc ? 'lrc' : 'plain', body: text, hlc: s.hlc, deleted: false, updatedBy: s.device), 'lyrics_edits', trackId);
  }

  Future<void> deleteLyricsEdit(String trackId) async {
    final row = await lyricsEdit(trackId);
    if (row == null) return;
    final s = sync.stamp();
    await put(db.lyricsEdits, row.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'lyrics_edits', trackId);
  }

  // ------------------------------------------------- bookmarks, presets

  Stream<List<BookmarkRow>> watchBookmarks(String trackId) =>
      (db.select(db.bookmarks)
            ..where((b) => b.trackId.equals(trackId) & b.deleted.equals(false))
            ..orderBy([(b) => OrderingTerm.asc(b.positionMs)]))
          .watch();

  Future<void> addBookmark(String trackId, int positionMs, {String? label}) async {
    final id = newId();
    final s = sync.stamp();
    await put(db.bookmarks, BookmarkRow(id: id, trackId: trackId, positionMs: positionMs, label: label, createdAt: nowMs(), hlc: s.hlc, deleted: false, updatedBy: s.device), 'bookmarks', id);
  }

  Future<void> deleteBookmark(BookmarkRow b) async {
    final s = sync.stamp();
    await put(db.bookmarks, b.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'bookmarks', b.id);
  }

  Stream<List<EqPresetRow>> watchEqPresets() =>
      (db.select(db.eqPresets)
            ..where((p) => p.deleted.equals(false))
            ..orderBy([(p) => OrderingTerm.asc(p.name)]))
          .watch();

  Future<void> saveEqPreset(String name, List<double> gains, double preamp) async {
    final id = newId();
    final s = sync.stamp();
    await put(db.eqPresets, EqPresetRow(id: id, name: name, gainsJson: jsonEncode(gains), preampDb: preamp, createdAt: nowMs(), hlc: s.hlc, deleted: false, updatedBy: s.device), 'eq_presets', id);
  }

  Future<void> deleteEqPreset(EqPresetRow p) async {
    final s = sync.stamp();
    await put(db.eqPresets, p.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'eq_presets', p.id);
  }

  Future<void> saveQueue(String name, List<String> trackIds) async {
    final id = newId();
    final s = sync.stamp();
    await put(db.savedQueues, SavedQueueRow(id: id, name: name, trackIdsJson: jsonEncode(trackIds), createdAt: nowMs(), hlc: s.hlc, deleted: false, updatedBy: s.device), 'saved_queues', id);
  }

  // -------------------------------------------------------- taste seeds

  Future<void> setTasteSeeds(List<ArtistSummary> artists) async {
    final existing = await db.select(db.tasteSeeds).get();
    final keep = {for (final a in artists) a.id};
    await db.transaction(() async {
      for (final e in existing.where((e) => !keep.contains(e.artistId) && !e.deleted)) {
        final s = sync.stamp();
        await put(db.tasteSeeds, e.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'taste_seeds', e.artistId);
      }
      for (final a in artists) {
        final s = sync.stamp();
        await put(db.tasteSeeds, TasteSeedRow(artistId: a.id, name: a.name, hlc: s.hlc, deleted: false, updatedBy: s.device), 'taste_seeds', a.id);
      }
    });
  }

  Future<List<TasteSeedRow>> tasteSeeds() => (db.select(db.tasteSeeds)..where((t) => t.deleted.equals(false))).get();

  // -------------------------------------------------------------- search

  Future<List<Track>> searchLibrary(String query) async => tracksByIds(await db.searchTrackIds(query));
}
