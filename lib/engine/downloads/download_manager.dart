import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import '../../data/repositories/cache_repository.dart';
import '../../data/repositories/library_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../artwork/artwork_store.dart';
import '../lyrics/lyrics_service.dart';
import '../models.dart';
import '../youtube/parsing/nav.dart' show upscaleArtwork;
import '../youtube/playback_resolver.dart';
import 'download_tools.dart';
import 'finish_download.dart';

enum DownloadState { queued, running, paused, done, failed }

/// Downloads (spec 04 §10): DB-backed queue, N parallel workers, ranged
/// chunks with resume from `.part`, a fresh URL from another client when
/// YouTube rejects one, 3 retries (5 s / 30 s / 2 min).
class DownloadManager {
  DownloadManager({
    required this.db,
    required this.library,
    required this.settings,
    required this.resolver,
    required this.lyrics,
    required this.dir,
    this.cache,
    this.allowedNow,
    this.artwork,
    this.stall = const Duration(seconds: 30),
    http.Client? client,
  }) : _http = client ?? http.Client();

  /// Where a downloaded song's cover is kept, so it shows offline.
  final ArtworkStore? artwork;

  /// The stream cache: a song that was already streamed in full is copied
  /// from there instead of being fetched again.
  final CacheRepository? cache;

  final AppDatabase db;
  final LibraryRepository library;
  final SettingsRepository settings;
  final PlaybackResolver resolver;
  final LyricsService lyrics;
  final Directory dir;

  /// False while on mobile data and downloads must wait for Wi-Fi.
  final bool Function()? allowedNow;

  /// A download that gets no bytes for this long is dropped and tried
  /// again. Otherwise one dead connection kept its place in the queue for ever.
  final Duration stall;
  final http.Client _http;
  final _running = <String>{};
  final _retries = <String, Timer>{};
  final _cancelled = <String>{};
  bool _pumping = false;
  static const int _chunk = 4 * 1024 * 1024;
  static const _backoff = [Duration(seconds: 5), Duration(seconds: 30), Duration(minutes: 2)];

  Stream<List<DownloadRow>> watchAll() => (db.select(db.downloads)..orderBy([(d) => OrderingTerm.desc(d.createdAt)])).watch();

  Stream<Map<String, DownloadRow>> watchMap() => watchAll().map((l) => {for (final d in l) d.trackId: d});

  Future<void> init() async {
    await dir.create(recursive: true);
    // Anything that was running when the app died resumes.
    await (db.update(db.downloads)..where((d) => d.state.equals('running'))).write(const DownloadsCompanion(state: Value('queued')));
    // So does anything that waited for another try: its timer is gone.
    await (db.update(db.downloads)..where((d) => d.state.equals('paused') & d.errorCode.isNotNull())).write(const DownloadsCompanion(state: Value('queued')));
    unawaited(_pump());
  }

  /// Nothing is tried again after this. For tests, which close the database.
  void close() {
    for (final t in _retries.values) {
      t.cancel();
    }
    _retries.clear();
  }

  Future<void> enqueue(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    await library.ensureTracks(tracks);
    final now = nowMs();
    await db.batch((b) {
      for (final t in tracks) {
        if (t.isLocal) continue;
        b.insert(
          db.downloads,
          DownloadsCompanion.insert(trackId: t.id, state: 'queued', quality: Value(settings.get(Settings.downloadQuality)), createdAt: now, updatedAt: now),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
    // Re-queue failed ones explicitly requested again.
    await (db.update(
      db.downloads,
    )..where((d) => d.trackId.isIn(tracks.map((t) => t.id)) & d.state.equals('failed'))).write(DownloadsCompanion(state: const Value('queued'), retries: const Value(0), updatedAt: Value(now)));
    unawaited(_pump());
  }

  Future<void> remove(String trackId) async {
    _cancelled.add(trackId);
    final row = await (db.select(db.downloads)..where((d) => d.trackId.equals(trackId))).getSingleOrNull();
    for (final p in [row?.filePath, '${_base(trackId)}.part']) {
      if (p != null && File(p).existsSync()) await File(p).delete();
    }
    for (final ext in const ['webm', 'm4a']) {
      final part = File('${_base(trackId)}.$ext.part');
      if (part.existsSync()) await part.delete();
    }
    await (db.delete(db.downloads)..where((d) => d.trackId.equals(trackId))).go();
  }

  Future<void> removeMany(Iterable<String> trackIds) async {
    for (final id in trackIds) {
      await remove(id);
    }
  }

  /// Smart downloads: keeps your most played songs (Settings) downloaded.
  /// Songs that fall out of the top are left alone; you remove them.
  Future<int> syncSmart() async {
    final n = settings.get(Settings.smartDownloads);
    if (n <= 0) return 0;
    final since = DateTime.now().subtract(const Duration(days: 90)).millisecondsSinceEpoch;
    final rows = await db.customSelect('SELECT track_id, started_at FROM history WHERE counted = 1 AND deleted = 0 AND started_at >= ?', variables: [Variable.withInt(since)]).get();
    final ids = mostPlayed([for (final r in rows) (r.read<String>('track_id'), r.read<int>('started_at'))], limit: n);
    final have = (await watchMap().first).keys.toSet();
    final missing = [
      for (final t in await library.tracksByIds(ids.where((id) => !have.contains(id)).toList()))
        if (!t.isLocal) t,
    ];
    if (missing.isNotEmpty) {
      Log.i('download', 'smart downloads: ${missing.length} new');
      await enqueue(missing);
    }
    return missing.length;
  }

  /// Finished downloads with their tracks, for storage and export.
  Future<List<(Track, DownloadRow)>> finished() async {
    final rows = await (db.select(db.downloads)..where((d) => d.state.equals('done'))).get();
    final tracks = {
      for (final t in await library.tracksByIds([for (final r in rows) r.trackId])) t.id: t,
    };
    return [
      for (final r in rows)
        if (tracks[r.trackId] case final t?) (t, r),
    ];
  }

  /// Copies every finished download into [folder] as `Artist/Album/NN Title.ext`.
  /// Existing files of the same size are skipped. Returns how many were copied.
  Future<int> exportTo(String folder, {void Function(int done, int total)? onProgress}) async {
    final items = await finished();
    var copied = 0;
    for (final (i, (t, r)) in items.indexed) {
      onProgress?.call(i + 1, items.length);
      final src = r.filePath;
      if (src == null || !File(src).existsSync()) continue;
      final dot = src.lastIndexOf('.');
      final ext = dot < 0 ? (r.format ?? 'opus') : src.substring(dot + 1);
      final parts = exportPath(t, ext);
      final dest = File([folder, ...parts].join(Platform.pathSeparator));
      if (dest.existsSync() && dest.lengthSync() == File(src).lengthSync()) continue;
      await dest.parent.create(recursive: true);
      await File(src).copy(dest.path);
      copied++;
    }
    return copied;
  }

  Future<void> retry(String trackId) async {
    await (db.update(
      db.downloads,
    )..where((d) => d.trackId.equals(trackId))).write(DownloadsCompanion(state: const Value('queued'), retries: const Value(0), errorCode: const Value(null), updatedAt: Value(nowMs())));
    unawaited(_pump());
  }

  Future<void> pauseAll() async {
    // Also those that wait for another try, or they would start again by themselves.
    await (db.update(
      db.downloads,
    )..where((d) => d.state.isIn(['queued', 'running', 'paused']))).write(const DownloadsCompanion(state: Value('paused'), retries: Value(0), errorCode: Value(null)));
    _cancelled.addAll(_running);
  }

  Future<void> resumeAll() async {
    await (db.update(db.downloads)..where((d) => d.state.equals('paused'))).write(const DownloadsCompanion(state: Value('queued')));
    unawaited(_pump());
  }

  Future<int> totalBytes() async {
    final r = await db.customSelect("SELECT COALESCE(SUM(bytes_done),0) AS b FROM downloads WHERE state = 'done'").getSingle();
    return r.read<int>('b');
  }

  /// Settings › Downloads › folder (desktop) or the app's own folder.
  Directory get _dir {
    final custom = settings.get(Settings.downloadFolder);
    return custom.isEmpty ? dir : (Directory(custom)..createSync(recursive: true));
  }

  String _base(String trackId) => '${_dir.path}/${trackId.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_')}';

  Future<void> _pump() async {
    if (_pumping) return;
    _pumping = true;
    try {
      while (true) {
        if (allowedNow != null && !allowedNow!()) return;
        final limit = settings.get(Settings.parallelDownloads).clamp(1, 6);
        if (_running.length >= limit) return;
        final next =
            await (db.select(db.downloads)
                  ..where((d) => d.state.equals('queued') & d.trackId.isNotIn(_running))
                  ..orderBy([(d) => OrderingTerm.asc(d.createdAt)])
                  ..limit(1))
                .getSingleOrNull();
        if (next == null) return;
        _running.add(next.trackId);
        unawaited(
          _run(next).whenComplete(() {
            _running.remove(next.trackId);
            unawaited(_pump());
          }),
        );
      }
    } finally {
      _pumping = false;
    }
  }

  Future<void> _set(String id, DownloadsCompanion c) => (db.update(db.downloads)..where((d) => d.trackId.equals(id))).write(c.copyWith(updatedAt: Value(nowMs())));

  Future<void> _run(DownloadRow row) async {
    final id = row.trackId;
    _cancelled.remove(id);
    await _set(id, const DownloadsCompanion(state: Value('running')));
    try {
      final quality = row.quality == 'normal' ? StreamQuality.normal : StreamQuality.high;
      final fromCache = await _copyFromStreamCache(id);
      if (fromCache != null) {
        final len = await File(fromCache).length();
        await _set(
          id,
          DownloadsCompanion(
            state: const Value('done'),
            filePath: Value(fromCache),
            format: Value(fromCache.endsWith('.webm') ? 'webm' : 'm4a'),
            bytesDone: Value(len),
            bytesTotal: Value(len),
            progress: const Value(1),
          ),
        );
      } else {
        await _fetchTo(id, quality);
      }
      await _finish(id);
    } on _Cancelled {
      final still = await (db.select(db.downloads)..where((d) => d.trackId.equals(id))).getSingleOrNull();
      if (still != null && still.state == 'running') await _set(id, const DownloadsCompanion(state: Value('paused')));
    } on Object catch (e) {
      final f = e is AppFailure ? e : DownloadFailure('$e');
      Log.w('download', 'failed $id', f);
      if (e is FileSystemException && (e.osError?.errorCode == 28)) {
        await _set(id, const DownloadsCompanion(state: Value('failed'), errorCode: Value('storageFull')));
        await pauseAll();
        return;
      }
      final retries = row.retries + 1;
      final retriable = f is NetworkFailure || f is OfflineFailure || f is DownloadFailure;
      if (retriable && retries <= _backoff.length) {
        await _set(id, DownloadsCompanion(state: const Value('paused'), retries: Value(retries), errorCode: Value(f.code)));
        _retries[id]?.cancel();
        _retries[id] = Timer(_backoff[retries - 1], () async {
          _retries.remove(id);
          // Only if nothing else (remove, pause all, retry) touched it since.
          await (db.update(
            db.downloads,
          )..where((d) => d.trackId.equals(id) & d.state.equals('paused') & d.retries.equals(retries))).write(DownloadsCompanion(state: const Value('queued'), updatedAt: Value(nowMs())));
          unawaited(_pump());
        });
      } else {
        await _set(id, DownloadsCompanion(state: const Value('failed'), errorCode: Value(f.code), retries: Value(retries)));
      }
    }
  }

  /// Turns the raw download into a tagged `.opus`/`.m4a` (yfmp_core) with
  /// the cover and, when the setting is on, lyrics.
  Future<void> _finish(String id) async {
    final row = await (db.select(db.downloads)..where((d) => d.trackId.equals(id))).getSingleOrNull();
    final path = row?.filePath;
    final t = await library.trackById(id);
    if (path == null || t == null || !File(path).existsSync()) return;
    String? lyricsLrc;
    if (settings.get(Settings.downloadLyrics)) {
      try {
        lyricsLrc = lyricsText(await lyrics.forTrack(t).timeout(const Duration(seconds: 10)));
      } on Object {
        // Lyrics are optional.
      }
    }
    final cover = await _fetchCover(id, t.artworkUrl);
    if (cover != null && artwork != null) await artwork!.keep(t.artworkUrl!, await cover.readAsBytes());
    try {
      final done = await finishDownload(path, tagsFor(t, lyrics: lyricsLrc, coverPath: cover?.path));
      if (done.path != path) {
        final len = await File(done.path).length();
        await _set(id, DownloadsCompanion(filePath: Value(done.path), format: Value(done.format), bytesDone: Value(len), bytesTotal: Value(len)));
      }
    } on Object catch (e) {
      Log.w('download', 'finishing $id failed, keeping the raw file', e);
    } finally {
      if (cover != null && cover.existsSync()) await cover.delete();
    }
  }

  Future<File?> _fetchCover(String id, String? url) async {
    if (url == null || !url.startsWith('http')) return null;
    try {
      final res = await _http.get(Uri.parse(upscaleArtwork(url, 1200))).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) return null;
      final f = File('${_base(id)}.cover');
      await f.writeAsBytes(res.bodyBytes);
      return f;
    } on Object {
      return null;
    }
  }

  /// Copies a complete stream-cache file into the downloads folder.
  Future<String?> _copyFromStreamCache(String id) async {
    final cached = await cache?.cachedFile(id);
    if (cached == null) return null;
    final ext = cached.endsWith('.webm') ? 'webm' : 'm4a';
    final path = '${_base(id)}.$ext';
    try {
      await File(cached).copy('$path.part');
      await File('$path.part').rename(path);
      return path;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> _fetchTo(String id, StreamQuality quality) async {
    var s = await resolver.resolve(id.substring(3), quality: quality);
    final total = s.contentLength;
    final path = '${_base(id)}.${s.extension}';
    final part = File('$path.part');
    // A leftover .part from another format would corrupt the file.
    for (final ext in const ['webm', 'm4a']) {
      final other = File('${_base(id)}.$ext.part');
      if (ext != s.extension && other.existsSync()) await other.delete();
    }
    var done = part.existsSync() ? await part.length() : 0;
    if (total != null && done > total) {
      await part.delete();
      done = 0;
    }
    final sink = part.openWrite(mode: FileMode.append);
    var rejections = 0;
    var stale = false;
    try {
      await _set(id, DownloadsCompanion(bytesTotal: Value(total), format: Value(s.extension)));
      var lastReport = DateTime(0);
      while (total == null || done < total) {
        if (_cancelled.contains(id)) throw const _Cancelled();
        final end = total == null ? done + _chunk - 1 : (done + _chunk - 1).clamp(0, total - 1);
        final uri = Uri.parse(s.url);
        final req = http.Request('GET', uri.replace(queryParameters: {...uri.queryParameters, 'range': '$done-$end'}))..headers.addAll(streamHeaders(s.userAgent));
        final res = await _http.send(req).timeout(const Duration(seconds: 30));
        if (res.statusCode == 403 || res.statusCode == 410) {
          await res.stream.drain<void>();
          if (++rejections > 2) throw NetworkFailure('download ${res.statusCode}');
          // Same format from another client: the bytes already on disk stay valid.
          resolver.reportRejected(s.client, served: done > 0);
          final fresh = await resolver.resolve(id.substring(3), quality: quality);
          if (fresh.itag != s.itag || fresh.contentLength != total) {
            // The bytes on disk belong to the old format: start over next
            // time instead of appending the new format to them.
            stale = true;
            throw const DownloadFailure('format changed');
          }
          s = fresh;
          continue;
        }
        if (res.statusCode >= 400) {
          await res.stream.drain<void>();
          throw NetworkFailure('download ${res.statusCode}');
        }
        var got = 0;
        await for (final b in res.stream.timeout(stall)) {
          sink.add(b);
          got += b.length;
        }
        if (got == 0) break;
        done += got;
        if (DateTime.now().difference(lastReport) > const Duration(milliseconds: 400)) {
          lastReport = DateTime.now();
          await _set(id, DownloadsCompanion(bytesDone: Value(done), progress: Value(total == null ? 0 : done / total)));
        }
      }
    } finally {
      await sink.close();
      if (stale && part.existsSync()) await part.delete();
    }
    if (total != null && await part.length() != total) {
      await part.delete();
      throw const DownloadFailure('size mismatch');
    }
    await part.rename(path);
    await _set(id, DownloadsCompanion(state: const Value('done'), filePath: Value(path), bytesDone: Value(done), progress: const Value(1)));
  }
}

class _Cancelled implements Exception {
  const _Cancelled();
}
