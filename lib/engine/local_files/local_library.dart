import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import '../../data/repositories/library_repository.dart';
import '../models.dart';

const audioExtensions = {'.mp3', '.m4a', '.aac', '.flac', '.ogg', '.opus', '.wav', '.webm', '.wma', '.aiff', '.alac'};

/// Tags read off one file inside an isolate.
class _Scanned {
  _Scanned(this.path, this.size, this.mtime, this.track, this.art);
  final String path;
  final int size;
  final int mtime;
  final Map<String, Object?> track;
  final List<int>? art;
}

String localTrackId(String path, int size) => 'local:${sha1.convert(utf8.encode('$path|$size'))}';

String normalizeForGrouping(String s) => s.toLowerCase().replaceAll(RegExp('[̀-ͯ]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

// The isolate entry points live at top level: a closure built inside a
// LocalLibrary method can capture `this` (with its timers and database),
// which can't be sent to another isolate.
Future<List<(String, int, int)>> _listAudio(String folder) => Isolate.run(() {
  final out = <(String, int, int)>[];
  final d = Directory(folder);
  if (!d.existsSync()) return out;
  for (final e in d.listSync(recursive: true, followLinks: false)) {
    if (e is File && audioExtensions.contains(p.extension(e.path).toLowerCase())) {
      final st = e.statSync();
      out.add((e.path, st.size, st.modified.millisecondsSinceEpoch));
    }
  }
  return out;
});

Future<List<_Scanned>> _scan(List<String> paths) {
  final list = List<String>.of(paths);
  return Isolate.run(
    () => [
      for (final path in list)
        if (File(path).existsSync())
          () {
            final st = File(path).statSync();
            final id = localTrackId(path, st.size);
            return _Scanned(path, st.size, st.modified.millisecondsSinceEpoch, _readTags(path, id), _readArt(path));
          }(),
    ],
  );
}

Map<String, Object?> _readTags(String path, String id) {
  final f = File(path);
  String base() => p.basenameWithoutExtension(path);
  try {
    final m = readMetadata(f);
    final artist = m.artist ?? m.albumArtist;
    final albumArtist = m.albumArtist ?? artist ?? '';
    return Track(
      id: id,
      title: (m.title?.trim().isNotEmpty ?? false) ? m.title!.trim() : base(),
      artists: [
        for (final a in (artist ?? '').split(RegExp(r'\s*[;/]\s*|\s+feat\.?\s+', caseSensitive: false)))
          if (a.trim().isNotEmpty) ArtistRef(a.trim()),
      ],
      albumId: m.album == null ? null : 'localalb:${sha1.convert(utf8.encode('${normalizeForGrouping(m.album!)}|${normalizeForGrouping(albumArtist)}'))}',
      albumTitle: m.album,
      durationMs: m.duration?.inMilliseconds,
      year: m.year?.year,
      trackNo: m.trackNumber,
      discNo: m.discNumber,
      localPath: path,
    ).toJson();
  } on Object {
    return Track(id: id, title: base(), localPath: path).toJson();
  }
}

List<int>? _readArt(String path) {
  try {
    final m = readMetadata(File(path), getImage: true);
    return m.pictures.isEmpty ? null : m.pictures.first.bytes;
  } on Object {
    return null;
  }
}

/// Your own music (spec 04 §11): mobile imports copy files into the app;
/// desktop folders are indexed in place and watched for changes.
class LocalLibrary {
  LocalLibrary({required this.db, required this.library, required this.musicDir, required this.artDir, required this.deviceId, required this.copyOnImport});

  final AppDatabase db;
  final LibraryRepository library;
  final Directory musicDir;
  final Directory artDir;
  final String deviceId;

  /// Mobile: true (copy into the sandbox). Desktop: false (index in place).
  final bool copyOnImport;
  final _watchers = <String, StreamSubscription<FileSystemEvent>>{};
  Timer? _rescanDebounce;

  Stream<List<Track>> watchTracks() {
    final q = db.select(db.tracks)
      ..where((t) => t.source.equals('local') & t.deleted.equals(false) & t.localDeviceId.equals(deviceId))
      ..orderBy([(t) => OrderingTerm.asc(t.title)]);
    return q.watch().map((rows) => [for (final r in rows) LibraryRepository.rowToTrack(r)]);
  }

  Stream<List<LocalFolderRow>> watchFolders() => db.select(db.localFolders).watch();

  Future<void> init() async {
    await musicDir.create(recursive: true);
    await artDir.create(recursive: true);
    if (!copyOnImport) {
      for (final f in await db.select(db.localFolders).get()) {
        _watch(f.path);
      }
      // Files changed while the app was closed: catch up once startup is done.
      Timer(const Duration(seconds: 8), () => unawaited(rescanAll().catchError((Object e) => Log.w('local', 'startup rescan failed', e))));
    }
  }

  /// Matches files inside [folder] only, not `/music2` for `/music`.
  static String _under(String folder) => '${folder.endsWith(p.separator) ? folder : '$folder${p.separator}'}%';

  /// Imports picked files. Returns the number of tracks added.
  Future<int> importFiles(List<String> paths) async {
    final targets = <String>[];
    for (final src in paths) {
      if (!audioExtensions.contains(p.extension(src).toLowerCase())) continue;
      if (copyOnImport) {
        final dest = p.join(musicDir.path, '${newId()}${p.extension(src)}');
        await File(src).copy(dest);
        targets.add(dest);
      } else {
        targets.add(src);
      }
    }
    return _index(targets);
  }

  Future<void> addFolder(String path) async {
    await db.into(db.localFolders).insertOnConflictUpdate(LocalFolderRow(path: path, addedAt: nowMs()));
    _watch(path);
    await rescan(path);
  }

  Future<void> removeFolder(String path) async {
    await _watchers.remove(path)?.cancel();
    await (db.delete(db.localFolders)..where((f) => f.path.equals(path))).go();
    final rows = await (db.select(db.localFilesIndex)..where((f) => f.path.like(_under(path)))).get();
    await _forget(rows.map((r) => r.trackId).toList());
  }

  Future<void> rescanAll() async {
    for (final f in await db.select(db.localFolders).get()) {
      await rescan(f.path);
    }
  }

  /// Re-reads only files whose size or mtime changed (ANM parity).
  Future<void> rescan(String folder) async {
    final known = {for (final r in await (db.select(db.localFilesIndex)..where((f) => f.path.like(_under(folder)))).get()) r.path: r};
    final files = await _listAudio(folder);
    final changed = [
      for (final (path, size, mtime) in files)
        if (known[path] == null || known[path]!.size != size || known[path]!.mtime != mtime) path,
    ];
    final present = {for (final f in files) f.$1};
    final gone = [
      for (final k in known.values)
        if (!present.contains(k.path)) k.trackId,
    ];
    if (gone.isNotEmpty) await _forget(gone);
    if (changed.isNotEmpty) await _index(changed);
    await (db.update(db.localFolders)..where((f) => f.path.equals(folder))).write(LocalFoldersCompanion(lastScanAt: Value(nowMs())));
  }

  Future<int> _index(List<String> paths) async {
    if (paths.isEmpty) return 0;
    final scanned = await _scan(paths);
    final tracks = <Track>[];
    for (final s in scanned) {
      var t = Track.fromJson(s.track);
      if (s.art != null) {
        final artPath = p.join(artDir.path, '${t.id.substring(6)}.jpg');
        await File(artPath).writeAsBytes(s.art!);
        t = t.copyWith(artworkUrl: Uri.file(artPath).toString());
      }
      tracks.add(t);
      await db.into(db.localFilesIndex).insertOnConflictUpdate(LocalFileRow(trackId: t.id, path: s.path, size: s.size, mtime: s.mtime));
    }
    await library.ensureTracks(tracks, localDeviceId: deviceId);
    await library.db.batch((b) {
      for (final t in tracks) {
        b.update(library.db.tracks, TracksCompanion(localRelPath: Value(p.basename(t.localPath ?? ''))), where: (x) => x.id.equals(t.id));
      }
    });
    Log.i('local', 'indexed ${tracks.length} files');
    return tracks.length;
  }

  Future<void> _forget(List<String> ids) async {
    await (db.delete(db.localFilesIndex)..where((f) => f.trackId.isIn(ids))).go();
    for (final id in ids) {
      final row = await (db.select(db.tracks)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null) continue;
      final s = library.sync.stamp();
      await library.put(db.tracks, row.copyWith(deleted: true, hlc: s.hlc, updatedBy: s.device), 'tracks', id);
    }
  }

  /// Removes a track from YFMP. On mobile the copied file is deleted; on
  /// desktop the file is only deleted when [deleteFile] is set.
  Future<void> removeTrack(Track t, {bool deleteFile = false}) async {
    final idx = await (db.select(db.localFilesIndex)..where((f) => f.trackId.equals(t.id))).getSingleOrNull();
    if (idx != null && (copyOnImport || deleteFile)) {
      final f = File(idx.path);
      if (f.existsSync()) await f.delete();
    }
    await _forget([t.id]);
  }

  void _watch(String folder) {
    if (_watchers.containsKey(folder) || !Directory(folder).existsSync()) return;
    try {
      _watchers[folder] = Directory(folder).watch(recursive: true).listen((_) {
        _rescanDebounce?.cancel();
        _rescanDebounce = Timer(const Duration(seconds: 2), () => unawaited(rescan(folder)));
      });
    } on FileSystemException catch (e) {
      Log.w('local', 'cannot watch $folder', e);
    }
  }
}
