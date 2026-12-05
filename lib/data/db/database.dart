import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

// Spec 06 §3. (S) tables sync through Supabase and carry [SyncColumns];
// (L) tables stay on this device. Column SQL names match the Supabase
// tables exactly so a row's `toJson()` is its sync payload.

mixin SyncColumns on Table {
  TextColumn get hlc => text().withDefault(const Constant(''))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  TextColumn get updatedBy => text().withDefault(const Constant(''))();
}

// ------------------------------------------------------------------ (S)

@DataClassName('TrackRow')
class Tracks extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get source => text()();
  TextColumn get title => text()();
  TextColumn get artistsJson => text().withDefault(const Constant('[]'))();
  TextColumn get albumId => text().nullable()();
  TextColumn get albumTitle => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get artworkUrl => text().nullable()();
  BoolColumn get explicit => boolean().withDefault(const Constant(false))();
  IntColumn get year => integer().nullable()();
  IntColumn get trackNo => integer().nullable()();
  IntColumn get discNo => integer().nullable()();
  RealColumn get loudnessDb => real().nullable()();
  TextColumn get localDeviceId => text().nullable()();
  TextColumn get localRelPath => text().nullable()();
  TextColumn get codec => text().nullable()();
  IntColumn get bitrate => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AlbumRow')
class Albums extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get artistsJson => text().withDefault(const Constant('[]'))();
  IntColumn get year => integer().nullable()();
  TextColumn get type => text().withDefault(const Constant('album'))();
  TextColumn get artworkUrl => text().nullable()();
  IntColumn get trackCount => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ArtistRow')
class Artists extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get thumbnailUrl => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LikeRow')
class Likes extends Table with SyncColumns {
  TextColumn get trackId => text()();
  IntColumn get likedAt => integer()();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('SavedTrackRow')
class SavedTracks extends Table with SyncColumns {
  TextColumn get trackId => text()();
  IntColumn get savedAt => integer()();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('SavedAlbumRow')
class SavedAlbums extends Table with SyncColumns {
  TextColumn get albumId => text()();
  IntColumn get savedAt => integer()();
  IntColumn get pinnedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {albumId};
}

@DataClassName('FollowedArtistRow')
class FollowedArtists extends Table with SyncColumns {
  TextColumn get artistId => text()();
  IntColumn get followedAt => integer()();
  IntColumn get pinnedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {artistId};
}

@DataClassName('PlaylistRow')
class Playlists extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  TextColumn get coverMode => text().withDefault(const Constant('auto'))();
  TextColumn get coverObject => text().nullable()();
  TextColumn get sourceRef => text().nullable()();
  IntColumn get sourceSyncedAt => integer().nullable()();
  IntColumn get pinnedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlaylistItemRow')
@TableIndex(name: 'playlist_items_pos', columns: {#playlistId, #position})
@TableIndex(name: 'playlist_items_track', columns: {#trackId})
class PlaylistItems extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get playlistId => text()();
  TextColumn get trackId => text()();
  TextColumn get position => text()();
  IntColumn get addedAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HistoryRow')
@TableIndex(name: 'history_started', columns: {#startedAt})
@TableIndex(name: 'history_track', columns: {#trackId, #startedAt})
class History extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get trackId => text()();
  IntColumn get startedAt => integer()();
  IntColumn get msPlayed => integer().withDefault(const Constant(0))();
  BoolColumn get counted => boolean().withDefault(const Constant(false))();
  TextColumn get contextType => text().nullable()();
  TextColumn get contextId => text().nullable()();
  TextColumn get deviceId => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LyricsEditRow')
class LyricsEdits extends Table with SyncColumns {
  TextColumn get trackId => text()();
  TextColumn get kind => text()();
  TextColumn get body => text().named('text')();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('BookmarkRow')
@TableIndex(name: 'bookmarks_track', columns: {#trackId})
class Bookmarks extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get trackId => text()();
  IntColumn get positionMs => integer()();
  TextColumn get label => text().nullable()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EqPresetRow')
class EqPresets extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get gainsJson => text()();
  RealColumn get preampDb => real().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SavedQueueRow')
class SavedQueues extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get trackIdsJson => text()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SearchHistoryRow')
class SearchHistory extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get value => text()();
  TextColumn get label => text()();
  IntColumn get at => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TasteSeedRow')
class TasteSeeds extends Table with SyncColumns {
  TextColumn get artistId => text()();
  TextColumn get name => text()();
  @override
  Set<Column> get primaryKey => {artistId};
}

@DataClassName('SyncedSettingRow')
class SettingsSynced extends Table with SyncColumns {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('DeviceRow')
class Devices extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get platform => text()();
  TextColumn get appVersion => text()();
  IntColumn get lastSeenAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlaybackSnapshotRow')
class PlaybackSnapshots extends Table with SyncColumns {
  TextColumn get deviceId => text()();
  TextColumn get trackId => text().nullable()();
  IntColumn get positionMs => integer().withDefault(const Constant(0))();
  TextColumn get queueJson => text().withDefault(const Constant('{}'))();
  BoolColumn get shuffle => boolean().withDefault(const Constant(false))();
  TextColumn get repeat => text().withDefault(const Constant('off'))();
  IntColumn get at => integer()();
  @override
  Set<Column> get primaryKey => {deviceId};
}

// ------------------------------------------------------------------ (L)

@DataClassName('DeviceSettingRow')
class SettingsDevice extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('DownloadRow')
class Downloads extends Table {
  TextColumn get trackId => text()();
  TextColumn get state => text()(); // queued|running|paused|done|failed
  RealColumn get progress => real().withDefault(const Constant(0))();
  IntColumn get bytesTotal => integer().nullable()();
  IntColumn get bytesDone => integer().withDefault(const Constant(0))();
  TextColumn get filePath => text().nullable()();
  TextColumn get format => text().nullable()();
  TextColumn get quality => text().withDefault(const Constant('high'))();
  TextColumn get errorCode => text().nullable()();
  IntColumn get retries => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('StreamCacheRow')
class StreamCache extends Table {
  TextColumn get trackId => text()();
  TextColumn get filePath => text()();
  IntColumn get bytes => integer()();
  BoolColumn get complete => boolean().withDefault(const Constant(false))();
  IntColumn get lastAccessAt => integer()();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('LyricsCacheRow')
class LyricsCache extends Table {
  TextColumn get trackId => text()();
  TextColumn get kind => text()(); // plain|lrc
  TextColumn get body => text().named('text').nullable()();
  TextColumn get provider => text()();
  IntColumn get fetchedAt => integer()();
  BoolColumn get notFound => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('ArtworkPaletteRow')
class ArtworkPalettes extends Table {
  TextColumn get url => text()();
  IntColumn get seedArgb => integer()();
  RealColumn get chroma => real()();
  IntColumn get computedAt => integer()();
  @override
  Set<Column> get primaryKey => {url};
}

@DataClassName('YtCacheRow')
class YtCache extends Table {
  TextColumn get key => text()();
  TextColumn get json => text()();
  IntColumn get fetchedAt => integer()();
  IntColumn get ttlMs => integer()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('ResolvedStreamRow')
class ResolvedStreams extends Table {
  TextColumn get trackId => text()();
  TextColumn get json => text()();
  IntColumn get expiresAt => integer()();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('LocalFolderRow')
class LocalFolders extends Table {
  TextColumn get path => text()();
  IntColumn get addedAt => integer()();
  IntColumn get lastScanAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {path};
}

@DataClassName('LocalFileRow')
class LocalFilesIndex extends Table {
  TextColumn get trackId => text()();
  TextColumn get path => text()();
  IntColumn get size => integer()();
  IntColumn get mtime => integer()();
  @override
  Set<Column> get primaryKey => {trackId};
}

@DataClassName('MixRow')
class Mixes extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().withDefault(const Constant(''))();
  TextColumn get trackIdsJson => text()();
  TextColumn get builtForDate => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InsightsCacheRow')
class InsightsCache extends Table {
  TextColumn get period => text()();
  TextColumn get json => text()();
  IntColumn get computedAt => integer()();
  @override
  Set<Column> get primaryKey => {period};
}

@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get tableName_ => text().named('table_name')();
  TextColumn get rowId => text()();
  TextColumn get payloadJson => text()();
  TextColumn get hlc => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get enqueuedAt => integer()();
}

@DataClassName('SyncStateRow')
class SyncState extends Table {
  TextColumn get tableName_ => text().named('table_name')();
  IntColumn get cursor => integer().withDefault(const Constant(0))();
  IntColumn get lastPullAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {tableName_};
}

@DataClassName('KvRow')
class Kv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Tracks,
    Albums,
    Artists,
    Likes,
    SavedTracks,
    SavedAlbums,
    FollowedArtists,
    Playlists,
    PlaylistItems,
    History,
    LyricsEdits,
    Bookmarks,
    EqPresets,
    SavedQueues,
    SearchHistory,
    TasteSeeds,
    SettingsSynced,
    Devices,
    PlaybackSnapshots,
    SettingsDevice,
    Downloads,
    StreamCache,
    LyricsCache,
    ArtworkPalettes,
    YtCache,
    ResolvedStreams,
    LocalFolders,
    LocalFilesIndex,
    Mixes,
    InsightsCache,
    Outbox,
    SyncState,
    Kv,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens `yfmp.sqlite` in the app support directory (drift_flutter).
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'yfmp',
      // Not the Documents folder: it is user-visible on iOS/Android and
      // missing on Linux desktops without XDG user dirs.
      native: const DriftNativeOptions(shareAcrossIsolates: true, databaseDirectory: getApplicationSupportDirectory),
    ),
  );

  @override
  int get schemaVersion => 1;

  /// Synced table names, in dependency-safe push order.
  static const syncedTables = [
    'tracks',
    'albums',
    'artists',
    'likes',
    'saved_tracks',
    'saved_albums',
    'followed_artists',
    'playlists',
    'playlist_items',
    'history',
    'lyrics_edits',
    'bookmarks',
    'eq_presets',
    'saved_queues',
    'search_history',
    'taste_seeds',
    'settings_synced',
    'devices',
    'playback_snapshots',
  ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createFts();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA synchronous = NORMAL');
    },
  );

  Future<void> _createFts() async {
    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS tracks_fts USING fts5(
        title, artists, album_title,
        content='', tokenize='unicode61 remove_diacritics 2'
      )''');
    // Contentless FTS keyed by the tracks rowid, maintained by triggers.
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS tracks_ai AFTER INSERT ON tracks BEGIN
        INSERT INTO tracks_fts(rowid, title, artists, album_title)
        VALUES (new.rowid, new.title, new.artists_json, coalesce(new.album_title, ''));
      END''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS tracks_ad AFTER DELETE ON tracks BEGIN
        INSERT INTO tracks_fts(tracks_fts, rowid, title, artists, album_title)
        VALUES ('delete', old.rowid, old.title, old.artists_json, coalesce(old.album_title, ''));
      END''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS tracks_au AFTER UPDATE ON tracks BEGIN
        INSERT INTO tracks_fts(tracks_fts, rowid, title, artists, album_title)
        VALUES ('delete', old.rowid, old.title, old.artists_json, coalesce(old.album_title, ''));
        INSERT INTO tracks_fts(rowid, title, artists, album_title)
        VALUES (new.rowid, new.title, new.artists_json, coalesce(new.album_title, ''));
      END''');
  }

  /// Track ids matching [query] with prefix matching (spec 04 §13).
  Future<List<String>> searchTrackIds(String query, {int limit = 50}) async {
    final terms = query.split(RegExp(r'\s+')).map((t) => t.replaceAll(RegExp('["*^:()]'), '')).where((t) => t.isNotEmpty).map((t) => '"$t"*').join(' ');
    if (terms.isEmpty) return const [];
    final rows = await customSelect(
      'SELECT t.id AS id FROM tracks_fts f JOIN tracks t ON t.rowid = f.rowid '
      'WHERE tracks_fts MATCH ? AND t.deleted = 0 ORDER BY rank LIMIT ?',
      variables: [Variable.withString(terms), Variable.withInt(limit)],
      readsFrom: {tracks},
    ).get();
    return [for (final r in rows) r.read<String>('id')];
  }

  Future<String?> kvGet(String key) async => (await (select(kv)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> kvSet(String key, String value) => into(kv).insertOnConflictUpdate(KvCompanion.insert(key: key, value: value));

  Future<void> kvDelete(String key) => (delete(kv)..where((t) => t.key.equals(key))).go();
}
