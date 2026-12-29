import 'package:drift/drift.dart';

import '../../engine/models.dart';
import '../../engine/sync/fractional_index.dart';
import '../db/database.dart';
import 'library_repository.dart';
import 'sync_writer.dart';

class PlaylistSummary {
  const PlaylistSummary({required this.row, required this.count, required this.covers});
  final PlaylistRow row;
  final int count;

  /// Up to four artwork URLs for the auto cover collage.
  final List<String> covers;
}

class PlaylistEntry {
  const PlaylistEntry(this.item, this.track);
  final PlaylistItemRow item;
  final Track track;
}

/// Your own playlists (spec 04 §14). Order uses fractional indexes so two
/// devices can reorder and still converge.
class PlaylistRepository {
  PlaylistRepository(this.db, this.sync, this.library);

  final AppDatabase db;
  final SyncWriter sync;
  final LibraryRepository library;

  Stream<List<PlaylistSummary>> watchAll() {
    final q = db.customSelect(
      'SELECT p.id AS id, COUNT(i.id) AS n FROM playlists p '
      'LEFT JOIN playlist_items i ON i.playlist_id = p.id AND i.deleted = 0 '
      'WHERE p.deleted = 0 GROUP BY p.id',
      readsFrom: {db.playlists, db.playlistItems},
    );
    return q.watch().asyncMap((rows) async {
      final counts = {for (final r in rows) r.read<String>('id'): r.read<int>('n')};
      final ps = await (db.select(db.playlists)..where((p) => p.deleted.equals(false))).get();
      final out = <PlaylistSummary>[];
      for (final p in ps) {
        final covers = await db
            .customSelect(
              'SELECT DISTINCT t.artwork_url AS a FROM playlist_items i JOIN tracks t ON t.id = i.track_id '
              'WHERE i.playlist_id = ? AND i.deleted = 0 AND t.artwork_url IS NOT NULL ORDER BY i.position LIMIT 4',
              variables: [Variable.withString(p.id)],
            )
            .get();
        out.add(PlaylistSummary(row: p, count: counts[p.id] ?? 0, covers: [for (final c in covers) c.read<String>('a')]));
      }
      out.sort((a, b) {
        final pa = a.row.pinnedAt ?? 0;
        final pb = b.row.pinnedAt ?? 0;
        if (pa != pb) return pb.compareTo(pa);
        return b.row.createdAt.compareTo(a.row.createdAt);
      });
      return out;
    });
  }

  Stream<PlaylistRow?> watchOne(String id) => (db.select(db.playlists)..where((p) => p.id.equals(id))).watchSingleOrNull();

  Stream<List<PlaylistEntry>> watchItems(String playlistId) {
    final q = db.select(db.playlistItems).join([innerJoin(db.tracks, db.tracks.id.equalsExp(db.playlistItems.trackId))])
      ..where(db.playlistItems.playlistId.equals(playlistId) & db.playlistItems.deleted.equals(false))
      ..orderBy([OrderingTerm.asc(db.playlistItems.position), OrderingTerm.asc(db.playlistItems.id)]);
    return q.watch().map((rows) => [for (final r in rows) PlaylistEntry(r.readTable(db.playlistItems), LibraryRepository.rowToTrack(r.readTable(db.tracks)))]);
  }

  Future<String> create(String name, {String? description, String? sourceRef}) async {
    final id = newId();
    final s = sync.stamp();
    await library.put(
      db.playlists,
      PlaylistRow(
        id: id,
        name: name.trim().isEmpty ? 'New playlist' : name.trim(),
        description: description,
        coverMode: 'auto',
        sourceRef: sourceRef,
        sourceSyncedAt: sourceRef == null ? null : nowMs(),
        createdAt: nowMs(),
        hlc: s.hlc,
        deleted: false,
        updatedBy: s.device,
      ),
      'playlists',
      id,
    );
    return id;
  }

  Future<void> _update(String id, PlaylistRow Function(PlaylistRow) change) async {
    final row = await (db.select(db.playlists)..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final s = sync.stamp();
    final next = change(row).copyWith(hlc: s.hlc, updatedBy: s.device);
    await library.put(db.playlists, next, 'playlists', id);
  }

  Future<void> rename(String id, String name, {String? description}) => _update(id, (r) => r.copyWith(name: name.trim(), description: Value(description)));

  Future<void> setPinned(String id, bool pinned) => _update(id, (r) => r.copyWith(pinnedAt: Value(pinned ? nowMs() : null)));

  Future<void> delete(String id) async {
    await _update(id, (r) => r.copyWith(deleted: true));
    final items = await (db.select(db.playlistItems)..where((i) => i.playlistId.equals(id) & i.deleted.equals(false))).get();
    await db.transaction(() async {
      for (final i in items) {
        final s = sync.stamp();
        await library.put(db.playlistItems, i.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'playlist_items', i.id);
      }
    });
  }

  /// Appends tracks. Returns how many were added ([skipDuplicates] skips
  /// tracks already in the playlist).
  Future<int> addTracks(String playlistId, List<Track> tracks, {bool skipDuplicates = true}) async {
    if (tracks.isEmpty) return 0;
    await library.ensureTracks(tracks);
    final existing =
        await (db.select(db.playlistItems)
              ..where((i) => i.playlistId.equals(playlistId) & i.deleted.equals(false))
              ..orderBy([(i) => OrderingTerm.desc(i.position)]))
            .get();
    final have = {for (final e in existing) e.trackId};
    final toAdd = [
      for (final t in tracks)
        if (!skipDuplicates || have.add(t.id)) t,
    ];
    final keys = FractionalIndex.spread(toAdd.length, after: existing.firstOrNull?.position);
    await db.transaction(() async {
      for (final (i, t) in toAdd.indexed) {
        final id = newId();
        final s = sync.stamp();
        await library.put(
          db.playlistItems,
          PlaylistItemRow(id: id, playlistId: playlistId, trackId: t.id, position: keys[i], addedAt: nowMs(), hlc: s.hlc, deleted: false, updatedBy: s.device),
          'playlist_items',
          id,
        );
      }
    });
    await _update(playlistId, (r) => r);
    return toAdd.length;
  }

  /// Copies a playlist with its songs in the same order. Returns the new id.
  Future<String> duplicate(String id) async {
    final row = await (db.select(db.playlists)..where((p) => p.id.equals(id))).getSingle();
    final entries = await watchItems(id).first;
    final name = row.name.length > 92 ? row.name.substring(0, 92) : row.name;
    final copy = await create('$name (copy)', description: row.description);
    await addTracks(copy, [for (final e in entries) e.track], skipDuplicates: false);
    return copy;
  }

  /// Removes repeated songs, keeping each one's first occurrence. Returns
  /// the removed items so the caller can offer Undo.
  Future<List<PlaylistEntry>> removeDuplicates(String id) async {
    final entries = await watchItems(id).first;
    final seen = <String>{};
    final dupes = [
      for (final e in entries)
        if (!seen.add(e.track.id)) e,
    ];
    await db.transaction(() async {
      for (final e in dupes) {
        await removeItem(e.item);
      }
    });
    return dupes;
  }

  /// Undoes a removal: brings the exact items back at their old positions.
  Future<void> restoreItems(List<PlaylistItemRow> items) async {
    await db.transaction(() async {
      for (final i in items) {
        final s = sync.stamp();
        await library.put(db.playlistItems, i.copyWith(deleted: false, hlc: s.hlc, updatedBy: s.device), 'playlist_items', i.id);
      }
    });
  }

  Future<void> removeItem(PlaylistItemRow item) async {
    final s = sync.stamp();
    await library.put(db.playlistItems, item.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'playlist_items', item.id);
  }

  /// Moves [item] between [before] and [after] (neighbours in the new order).
  Future<void> move(PlaylistItemRow item, {String? afterPosition, String? beforePosition}) async {
    var lo = afterPosition;
    var hi = beforePosition;
    if (lo != null && hi != null && lo.compareTo(hi) >= 0) {
      // Equal keys from concurrent inserts: place just after the lower one.
      hi = null;
      lo = lo.compareTo(beforePosition!) > 0 ? beforePosition : lo;
    }
    final s = sync.stamp();
    await library.put(db.playlistItems, item.copyWith(position: FractionalIndex.between(lo, hi), hlc: s.hlc, updatedBy: s.device), 'playlist_items', item.id);
  }

  Future<String?> playlistBySource(String sourceRef) async =>
      (await (db.select(db.playlists)
                ..where((p) => p.sourceRef.equals(sourceRef) & p.deleted.equals(false))
                ..orderBy([(p) => OrderingTerm.asc(p.createdAt)])
                ..limit(1))
              .getSingleOrNull())
          ?.id;

  /// Imports a YouTube playlist as your own (spec 04 §14).
  Future<String> importRemote(RemotePlaylist p) async {
    final existing = await playlistBySource(p.ref.id);
    final id = existing ?? await create(p.ref.title, description: p.author, sourceRef: p.ref.id);
    await addTracks(id, p.tracks);
    return id;
  }
}
