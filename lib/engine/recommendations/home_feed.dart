import 'dart:async';
import 'dart:convert';

import '../../core/logging/log.dart';
import '../../data/repositories/cache_repository.dart';
import '../models.dart';
import '../youtube/youtube_music.dart';
import 'taste.dart';
import 'taste_service.dart';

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

  bool get isEmpty => shelves.isEmpty && quickPicks.isEmpty && global.isEmpty && regional.isEmpty && newReleases.isEmpty && popularArtists.isEmpty;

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
  HomeService(this.yt, this.cache, {this.taste});
  final YouTubeMusic yt;
  final CacheRepository cache;
  final TasteService? taste;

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
  Future<HomeFeed> refresh(String region, {List<Track> recent = const [], List<String> seedArtistIds = const []}) async {
    final old = await cached() ?? const HomeFeed();
    Object? firstError;
    // Not catchError: it takes no fallback of a wider type than the future's, and throws instead.
    Future<T> safe<T>(Future<T> f, T fallback) async {
      try {
        return await f;
      } on Object catch (e) {
        Log.i('home', 'section failed: $e');
        firstError ??= e;
        return fallback;
      }
    }

    final homeF = safe(yt.home(), old.shelves);
    final globalF = safe(yt.chart('ZZ'), ChartResult(title: '', tracks: old.global));
    final regionF = safe(yt.chart(region), ChartResult(title: old.regionTitle, tracks: old.regional, topArtists: old.popularArtists));
    final newF = safe(yt.newReleases(), old.newReleases);
    // Seed Quick picks from the recent song you like most, not just the last one.
    final profile = await taste?.profile().catchError((Object _) => TasteProfile.empty) ?? TasteProfile.empty;
    final seeds = [...recent.where((t) => t.videoId != null)]..sort((x, y) => profile.scoreOf(y).compareTo(profile.scoreOf(x)));
    final seed = seeds.firstOrNull;
    // Nothing played yet: start from the artists you follow or picked, a
    // different three each day, so Quick picks isn't empty on day one.
    final quickF = seed != null ? safe(yt.related(seed.videoId!), old.quickPicks) : _fromArtists(seedArtistIds, safe);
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
    if (quick.isEmpty && seed != null) {
      quick = await safe(yt.radio(seed.videoId!), const <Track>[]);
      quick = [
        for (final t in quick)
          if (t.videoId != seed.videoId) t,
      ];
    }
    // Not reached, rather than nothing to show: keep the last ones.
    if (quick.isEmpty && firstError != null) quick = old.quickPicks;
    // Last resort: chart songs below the ten Trending already shows, so the
    // two sections never repeat each other.
    if (quick.isEmpty) quick = global.tracks.skip(10).take(20).toList();
    // Ranked by your taste with artists spread out, minus what you played
    // this morning (plan D2).
    quick = rankTracks(quick, profile, skipPlayedWithin: const Duration(hours: 12));

    final feed = HomeFeed(
      shelves: shelves.where((s) => s.key != 'quick-picks').toList(),
      quickPicks: quick.take(20).toList(),
      global: global.tracks.take(10).toList(),
      regional: regional.tracks.take(10).toList(),
      regionTitle: regional.title,
      newReleases: await newF,
      popularArtists: regional.topArtists.isNotEmpty
          ? regional.topArtists
          : global.topArtists.isNotEmpty
          ? global.topArtists
          : _artistsOf([...regional.tracks, ...global.tracks]),
      fetchedAt: DateTime.now(),
    );
    // Every section failed and nothing was cached (offline on first run):
    // say so, instead of an empty Home that suggests searching.
    if (feed.isEmpty && firstError != null) throw firstError!;
    // With a section missing it is shown, but asked for again next time.
    if (!feed.isEmpty) await cache.putPage(_key, jsonEncode(feed.toJson()), firstError == null ? const Duration(minutes: 30) : Duration.zero);
    return feed;
  }

  Future<List<Track>> _fromArtists(List<String> ids, Future<T> Function<T>(Future<T>, T) safe) async {
    if (ids.isEmpty) return const [];
    final day = DateTime.now().day;
    final pick = [for (var i = 0; i < ids.length && i < 3; i++) ids[(day * 3 + i) % ids.length]];
    final pages = await Future.wait([
      for (final id in pick) safe<ArtistPage?>(yt.artist(id.startsWith('yt:') ? id.substring(3) : id), null),
    ]);
    final tops = [
      for (final p in pages)
        if (p != null) ...p.topSongs.take(4),
    ];
    final first = tops.where((t) => t.videoId != null).firstOrNull;
    if (first == null) return tops;
    final related = await safe(yt.related(first.videoId!), const <Track>[]);
    // Their own songs and songs like them, interleaved.
    final out = <Track>[];
    for (var i = 0; i < tops.length || i < related.length; i++) {
      if (i < tops.length) out.add(tops[i]);
      if (i < related.length) out.add(related[i]);
    }
    return out;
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
