import 'dart:async';
import 'dart:convert';

import '../../core/logging/log.dart';
import '../../data/repositories/cache_repository.dart';
import '../models.dart';
import '../youtube/youtube_music.dart';

/// Everything Home shows from YouTube Music, cached for instant paint and
/// offline use (spec 03 §5: refresh on open if older than 30 min).
class HomeFeed {
  const HomeFeed({
    this.shelves = const [],
    this.quickPicks = const [],
    this.global = const [],
    this.regional = const [],
    this.regionTitle = '',
    this.newReleases = const [],
    this.moods = const [],
    this.popularArtists = const [],
    this.fetchedAt,
  });

  final List<Shelf> shelves;
  final List<Track> quickPicks;
  final List<Track> global;
  final List<Track> regional;
  final String regionTitle;
  final List<AlbumRef> newReleases;
  final List<MoodCategory> moods;
  final List<ArtistSummary> popularArtists;
  final DateTime? fetchedAt;

  bool get isEmpty => shelves.isEmpty && global.isEmpty && regional.isEmpty && newReleases.isEmpty && moods.isEmpty;

  Map<String, Object?> toJson() => {
    'shelves': [for (final s in shelves) s.toJson()],
    'quick': [for (final t in quickPicks) t.toJson()],
    'global': [for (final t in global) t.toJson()],
    'regional': [for (final t in regional) t.toJson()],
    'regionTitle': regionTitle,
    'new': [for (final a in newReleases) a.toJson()],
    'moods': [for (final m in moods) m.toJson()],
    'artists': [for (final a in popularArtists) a.toJson()],
    'at': fetchedAt?.millisecondsSinceEpoch,
  };

  static HomeFeed fromJson(Map<String, Object?> j) {
    List<T> list<T>(String k, T Function(Map<String, Object?>) f) => [for (final e in (j[k] as List<Object?>?) ?? const []) f((e! as Map).cast())];
    return HomeFeed(
      shelves: list('shelves', Shelf.fromJson),
      quickPicks: list('quick', Track.fromJson),
      global: list('global', Track.fromJson),
      regional: list('regional', Track.fromJson),
      regionTitle: j['regionTitle'] as String? ?? '',
      newReleases: list('new', AlbumRef.fromJson),
      moods: list('moods', MoodCategory.fromJson),
      popularArtists: list('artists', ArtistSummary.fromJson),
      fetchedAt: j['at'] == null ? null : DateTime.fromMillisecondsSinceEpoch((j['at']! as num).toInt()),
    );
  }
}

class HomeService {
  HomeService(this.yt, this.cache);
  final YouTubeMusic yt;
  final CacheRepository cache;

  static const _key = 'home_feed_v1';

  Future<HomeFeed?> cached() async {
    final c = await cache.getPage(_key);
    if (c == null) return null;
    try {
      return HomeFeed.fromJson((jsonDecode(c.$1) as Map).cast());
    } on Object {
      return null;
    }
  }

  Future<bool> isStale() async => !((await cache.getPage(_key))?.$2 ?? false);

  /// Fetches every section in parallel; a section that fails keeps its
  /// cached value so Home never empties on a partial failure.
  Future<HomeFeed> refresh(String region, {List<Track> recent = const []}) async {
    final old = await cached() ?? const HomeFeed();
    Future<T> safe<T>(Future<T> f, T fallback) => f.catchError((Object e) {
      Log.i('home', 'section failed: $e');
      return fallback;
    });

    final homeF = safe(yt.home(), old.shelves);
    final globalF = safe(yt.chart('ZZ'), ChartResult(title: '', tracks: old.global));
    final regionF = safe(yt.chart(region), ChartResult(title: old.regionTitle, tracks: old.regional, topArtists: old.popularArtists));
    final newF = safe(yt.newReleases(), old.newReleases);
    final moodsF = safe(yt.moods(), old.moods);
    final quickF = recent.isEmpty ? Future.syncValue(<Track>[]) : safe(yt.related(recent.first.videoId ?? ''), old.quickPicks);
    final shelves = await homeF;
    final global = await globalF;
    final regional = await regionF;

    var quick = await quickF;
    if (quick.isEmpty) {
      final qp = shelves.where((s) => s.key == 'quick-picks').firstOrNull;
      quick = [
        for (final i in qp?.items ?? const <MediaItem>[])
          if (i is TrackItem) i.track,
      ];
    }
    if (quick.isEmpty && recent.isNotEmpty) {
      final seed = recent.first.videoId ?? '';
      quick = await safe(yt.radio(seed), const <Track>[]);
      quick = [
        for (final t in quick)
          if (t.videoId != seed) t,
      ];
    }
    // Last resort: chart songs below the ten Trending already shows, so the
    // two sections never repeat each other.
    if (quick.isEmpty) quick = global.tracks.skip(10).take(20).toList();

    final feed = HomeFeed(
      shelves: shelves.where((s) => s.key != 'quick-picks').toList(),
      quickPicks: quick.take(20).toList(),
      global: global.tracks.take(10).toList(),
      regional: regional.tracks.take(10).toList(),
      regionTitle: regional.title,
      newReleases: await newF,
      moods: await moodsF,
      popularArtists: regional.topArtists.isNotEmpty
          ? regional.topArtists
          : global.topArtists.isNotEmpty
          ? global.topArtists
          : _artistsOf([...regional.tracks, ...global.tracks]),
      fetchedAt: DateTime.now(),
    );
    if (!feed.isEmpty) await cache.putPage(_key, jsonEncode(feed.toJson()), const Duration(minutes: 30));
    return feed;
  }

  /// Distinct artists of chart songs, most frequent first (charts don't
  /// always include an artist list).
  static List<ArtistSummary> _artistsOf(List<Track> tracks) {
    final count = <String, (int, ArtistRef)>{};
    for (final t in tracks) {
      for (final a in t.artists) {
        if (a.id == null) continue;
        count[a.id!] = ((count[a.id!]?.$1 ?? 0) + 1, a);
      }
    }
    final sorted = count.values.toList()..sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final (_, a) in sorted.take(24)) ArtistSummary(id: a.id!, name: a.name)];
  }
}
