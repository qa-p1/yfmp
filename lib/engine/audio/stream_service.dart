import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../core/errors/app_failure.dart';
import '../../data/db/database.dart';
import '../../data/repositories/cache_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../models.dart';
import '../youtube/playback_resolver.dart';
import 'playback_controller.dart';
import 'stream_proxy.dart';

/// Finds the best source for a track: download → own file → stream cache →
/// loopback proxy (spec 04 §6). Resolutions are cached until 30 min before
/// expiry; concurrent resolves of one track share a future.
class StreamService implements TrackLocator {
  StreamService({required this.db, required this.cache, required this.resolver, required this.settings, required Directory cacheDir, this.onMobileData}) {
    proxy = StreamProxy(resolve: _resolve, cacheLookup: cache.cachedFile, cacheStored: cache.putCached, cacheDir: cacheDir);
  }

  final AppDatabase db;
  final CacheRepository cache;
  final PlaybackResolver resolver;
  final SettingsRepository settings;

  /// Whether the phone is on mobile data, which has its own quality.
  final Future<bool> Function()? onMobileData;
  late final StreamProxy proxy;
  final _inflight = <String, Future<ResolvedStream>>{};
  final _loudness = <String, double?>{};

  Future<void> start() => proxy.start();

  Future<StreamQuality> _quality() async {
    final key = (await onMobileData?.call() ?? false) ? Settings.streamQualityMobile : Settings.streamQuality;
    return StreamQuality.values.asNameMap()[settings.get(key)] ?? StreamQuality.high;
  }

  /// Resolves [trackId], sharing concurrent calls. With [rejected] (YouTube
  /// answered 403/410 for that URL) the cached row is dropped, and its client
  /// demoted if the song broke off, so a different one is tried first.
  Future<ResolvedStream> _resolve(String trackId, {ResolvedStream? rejected}) {
    final force = rejected != null;
    if (!force) {
      final f = _inflight[trackId];
      if (f != null) return f;
    } else {
      resolver.reportRejected(rejected.client, served: (proxy.fetcher.peek(trackId)?.have.total ?? 0) > 0);
    }
    final fut = () async {
      if (!force) {
        final c = await cache.resolved(trackId);
        // A song that just gave up on this very link needs another one.
        final tried = proxy.fetcher.peek(trackId);
        if (c != null && !(tried?.error != null && tried!.stream.url == c.url)) return c;
      } else {
        await cache.dropResolved(trackId);
      }
      if (!trackId.startsWith('yt:')) throw const UnplayableFailure('not a YouTube track');
      final r = await resolver.resolve(trackId.substring(3), quality: await _quality(), preferItag: rejected?.itag);
      _loudness[trackId] = r.loudnessDb;
      await cache.putResolved(trackId, r);
      return r;
    }();
    _inflight[trackId] = fut;
    return fut.whenComplete(() {
      if (identical(_inflight[trackId], fut)) _inflight.remove(trackId);
    });
  }

  /// A finished download or indexed own file for [t], if present.
  Future<String?> localFileFor(Track t) async {
    final d = await (db.select(db.downloads)..where((x) => x.trackId.equals(t.id) & x.state.equals('done'))).getSingleOrNull();
    if (d?.filePath != null && File(d!.filePath!).existsSync()) return d.filePath;
    if (t.isLocal) {
      final p = t.localPath ?? (await (db.select(db.localFilesIndex)..where((x) => x.trackId.equals(t.id))).getSingleOrNull())?.path;
      if (p != null && File(p).existsSync()) return p;
      final row = await (db.select(db.tracks)..where((x) => x.id.equals(t.id))).getSingleOrNull();
      if (row?.localDeviceId != null) throw OnOtherDeviceFailure(row!.localDeviceId!);
      throw const LocalFileMissingFailure();
    }
    return null;
  }

  @override
  Future<String> urlFor(Track t, {bool playNow = false}) async {
    if (playNow) proxy.fetcher.focus(t.id);
    final local = await localFileFor(t);
    if (local != null) return local;
    final cached = await cache.cachedFile(t.id);
    if (cached != null) return cached;
    // Resolve before handing the URL to mpv so errors surface here.
    await _resolve(t.id);
    // Start the first bytes now, while mpv is still opening.
    if (playNow) unawaited(proxy.fetcher.want(t.id, priority: FetchPriority.playing));
    return proxy.urlFor(t.id).toString();
  }

  @override
  Future<void> warm(Track t) async {
    try {
      if (await localFileFor(t) != null || await cache.cachedFile(t.id) != null) return;
      await _resolve(t.id);
    } on Object {
      // Warming is best effort.
    }
  }

  /// Fetches the next song ahead of time: all of it on unmetered networks,
  /// the first MiB on mobile data, so a skip starts from disk.
  @override
  Future<void> prebuffer(Track t) async {
    if (t.isLocal) return;
    final metered = await onMobileData?.call() ?? false;
    await proxy.prebuffer(t.id, bytes: metered ? 1024 * 1024 : null);
  }

  /// The user pressed or hovered a song: get its link and first bytes so a
  /// tap starts at once.
  Future<void> intent(Track t) async {
    if (t.isLocal || !t.id.startsWith('yt:')) return;
    try {
      if (await cache.cachedFile(t.id) != null) return;
      if (await localFileFor(t) != null) return;
      await proxy.prebuffer(t.id, bytes: 256 * 1024, priority: FetchPriority.intent);
    } on Object {
      // Best effort.
    }
  }

  @override
  void onNow(Track t) => proxy.fetcher.focus(t.id, alone: false);

  @override
  void release(String trackId) => proxy.fetcher.release(trackId);

  @override
  Future<double?> loudnessFor(Track t) async {
    if (_loudness.containsKey(t.id)) return _loudness[t.id];
    if (t.loudnessDb != null) return t.loudnessDb;
    final r = await cache.resolved(t.id);
    return r?.loudnessDb;
  }
}
