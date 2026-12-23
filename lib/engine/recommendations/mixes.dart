import 'dart:convert';
import 'dart:math';

import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import '../../data/repositories/library_repository.dart';
import '../models.dart';
import '../youtube/youtube_music.dart';

class Mix {
  const Mix({required this.id, required this.title, required this.subtitle, required this.tracks});
  final String id;
  final String title;
  final String subtitle;
  final List<Track> tracks;
}

class TodaysPick {
  const TodaysPick({required this.item, required this.why});
  final MediaItem item;
  final String why;
}

/// Today's picks from artists' release lists, in the order the artists come
/// (your most played first, then the ones you follow): up to two releases
/// each that you haven't played or skipped, [limit] in all. Popular albums
/// fill in only when there is nothing personal yet.
List<TodaysPick> collectTodaysPicks({
  required List<({String why, List<AlbumRef> releases})> sources,
  required Set<String> played,
  required Set<String> skipped,
  List<AlbumRef> fallback = const [],
  String fallbackWhy = 'Popular right now',
  int limit = 6,
}) {
  final out = <TodaysPick>[];
  final seen = <String>{};
  for (final src in sources) {
    var taken = 0;
    for (final a in src.releases) {
      if (taken >= 2 || out.length >= limit) break;
      if (played.contains(a.id) || skipped.contains(a.id) || !seen.add(a.id)) continue;
      out.add(TodaysPick(item: AlbumItem(a), why: src.why));
      taken++;
    }
    if (out.length >= limit) break;
  }
  if (out.isEmpty) {
    for (final a in fallback) {
      if (out.length >= 3) break;
      if (skipped.contains(a.id) || !seen.add(a.id)) continue;
      out.add(TodaysPick(item: AlbumItem(a), why: fallbackWhy));
    }
  }
  return out;
}

/// On-device mixes and Today's pick (spec 04 §12). Built once per local
/// day (after 04:00), deterministic with the date as seed, never synced.
class MixesBuilder {
  MixesBuilder({required this.db, required this.library, required this.yt});

  final AppDatabase db;
  final LibraryRepository library;
  final YouTubeMusic yt;

  static String dayKey(DateTime now) {
    final d = now.hour < 4 ? now.subtract(const Duration(days: 1)) : now;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<List<Mix>> load() async {
    final rows = await db.select(db.mixes).get();
    final out = <Mix>[];
    for (final r in rows.where((r) => r.id != 'picked')) {
      final ids = (jsonDecode(r.trackIdsJson) as List<Object?>).cast<String>();
      final tracks = await library.tracksByIds(ids);
      if (tracks.isNotEmpty) out.add(Mix(id: r.id, title: r.title, subtitle: r.subtitle, tracks: tracks));
    }
    const order = ['daily_1', 'daily_2', 'daily_3', 'on_repeat', 'discover', 'forgotten', 'seeded'];
    out.sort((a, b) => order.indexOf(a.id).compareTo(order.indexOf(b.id)));
    return out;
  }

  Future<bool> needsRebuild() async {
    final any = await (db.select(db.mixes)..limit(1)).getSingleOrNull();
    return any == null || any.builtForDate != dayKey(DateTime.now());
  }

  Future<void> _save(String id, String title, String subtitle, List<Track> tracks, String day) async {
    await library.ensureTracks(tracks);
    await db.into(db.mixes).insertOnConflictUpdate(MixRow(id: id, title: title, subtitle: subtitle, trackIdsJson: jsonEncode([for (final t in tracks) t.id]), builtForDate: day));
  }

  /// Rebuilds every mix. Network parts degrade gracefully.
  Future<void> rebuild() async {
    final day = dayKey(DateTime.now());
    final rnd = Random(day.hashCode);
    final now = DateTime.now().millisecondsSinceEpoch;
    const dayMs = 86400000;
    await db.delete(db.mixes).go();

    final hist = await library.historySince(now - 90 * dayMs);
    final counted = hist.where((h) => h.counted).toList();
    final allTrackIds = {for (final h in hist) h.trackId}.toList();
    final tracks = {for (final t in await library.tracksByIds(allTrackIds)) t.id: t};

    if (counted.length < 20) {
      await _seeded(day);
      return;
    }

    // On repeat: ≥3 counted plays in 30 days, ranked by plays × recency.
    final recent = counted.where((h) => h.startedAt >= now - 30 * dayMs);
    final score = <String, double>{};
    final plays = <String, int>{};
    for (final h in recent) {
      plays[h.trackId] = (plays[h.trackId] ?? 0) + 1;
      final ageDays = (now - h.startedAt) / dayMs;
      score[h.trackId] = (score[h.trackId] ?? 0) + 1 / (1 + ageDays / 7);
    }
    final onRepeat = (plays.entries.where((e) => e.value >= 3).map((e) => e.key).toList()..sort((a, b) => score[b]!.compareTo(score[a]!))).map((id) => tracks[id]).whereType<Track>().take(50).toList();
    if (onRepeat.isNotEmpty) await _save('on_repeat', 'On repeat', 'Songs you can’t stop playing', onRepeat, day);

    // Forgotten favourites: liked or ≥5 lifetime plays, not played in 60 days.
    final lifetime = await library.playCounts();
    final liked = await (db.select(db.likes)..where((l) => l.deleted.equals(false))).get();
    final lastPlayed = <String, int>{};
    for (final h in await library.historySince(0)) {
      lastPlayed[h.trackId] = max(lastPlayed[h.trackId] ?? 0, h.startedAt);
    }
    final forgottenIds = {...liked.map((l) => l.trackId), ...lifetime.entries.where((e) => e.value >= 5).map((e) => e.key)}.where((id) => (lastPlayed[id] ?? 0) < now - 60 * dayMs).toList()
      ..shuffle(rnd);
    final forgotten = await library.tracksByIds(forgottenIds.take(50).toList());
    if (forgotten.length >= 5) await _save('forgotten', 'Forgotten favourites', 'Songs you loved a while ago', forgotten, day);

    // Daily mixes: cluster top artists by co-listening sessions.
    final clusters = _clusterArtists(counted, tracks);
    for (final (i, cluster) in clusters.indexed) {
      final mine = counted.map((h) => tracks[h.trackId]).whereType<Track>().where((t) => cluster.contains(t.primaryArtist)).toSet().toList()..shuffle(rnd);
      final topIds = mine.take(5).map((t) => t.videoId).whereType<String>().toList();
      final related = <Track>[];
      for (final vid in topIds) {
        try {
          related.addAll(await yt.related(vid));
        } on Object catch (e) {
          Log.i('mixes', 'related failed: $e');
        }
      }
      final mix = _interleave(mine.take(25).toList(), related.toSet().toList()..shuffle(rnd), 50);
      if (mix.length >= 10) {
        final names = cluster.take(3).join(', ');
        await _save('daily_${i + 1}', 'Daily Mix ${i + 1}', '$names and more', mix, day);
      }
    }

    // Discover: related to your top 10 recent, not in library/history; ≤2/artist.
    final known = {...lastPlayed.keys, ...liked.map((l) => l.trackId)};
    final top10 = (plays.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(10);
    final perArtist = <String, int>{};
    final discover = <Track>[];
    for (final e in top10) {
      final vid = tracks[e.key]?.videoId;
      if (vid == null) continue;
      try {
        for (final t in await yt.related(vid)) {
          final a = t.primaryArtist ?? '';
          if (known.contains(t.id) || (perArtist[a] ?? 0) >= 2 || discover.any((d) => d.id == t.id)) continue;
          perArtist[a] = (perArtist[a] ?? 0) + 1;
          discover.add(t);
        }
      } on Object catch (e) {
        Log.i('mixes', 'discover related failed: $e');
      }
    }
    if (discover.length >= 10) await _save('discover', 'Discover', 'New to you, picked daily', (discover..shuffle(rnd)).take(50).toList(), day);
  }

  /// Before 20 counted plays: "Picked for you" from onboarding artists.
  Future<void> _seeded(String day) async {
    // Every artist you picked gets a turn, not just the first six: up to 12
    // a day (a different 12 each day when you picked more), fewer songs
    // each the more artists there are.
    final seeds = (await library.tasteSeeds()).toList()..shuffle(Random(day.hashCode));
    final chosen = seeds.take(12).toList();
    final each = chosen.isEmpty ? 0 : (36 / chosen.length).ceil().clamp(3, 8);
    final pages = await Future.wait([
      for (final s in chosen)
        yt.artist(s.artistId.substring(3)).then<ArtistPage?>((p) => p).catchError((Object e) {
          Log.i('mixes', 'seed artist failed: $e');
          return null;
        }),
    ]);
    final picked = <Track>[
      for (final p in pages)
        if (p != null) ...p.topSongs.take(each),
    ];
    if (picked.isNotEmpty) {
      await _save('seeded', 'Picked for you', 'From artists you chose', (picked..shuffle(Random(day.hashCode))).take(50).toList(), day);
    }
  }

  List<Set<String>> _clusterArtists(List<HistoryRow> hist, Map<String, Track> tracks) {
    final artistPlays = <String, int>{};
    final sessions = <Set<String>>[];
    var current = <String>{};
    var last = 0;
    for (final h in hist) {
      final a = tracks[h.trackId]?.primaryArtist;
      if (a == null) continue;
      if (h.startedAt - last > 30 * 60000 && current.isNotEmpty) {
        sessions.add(current);
        current = <String>{};
      }
      last = h.startedAt;
      current.add(a);
      artistPlays[a] = (artistPlays[a] ?? 0) + 1;
    }
    if (current.isNotEmpty) sessions.add(current);
    final top = (artistPlays.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(30).map((e) => e.key).toList();
    if (top.isEmpty) return const [];
    // Artist → sessions it appears in.
    final occ = {
      for (final a in top)
        a: {
          for (var i = 0; i < sessions.length; i++)
            if (sessions[i].contains(a)) i,
        },
    };
    double jaccard(Set<int> x, Set<int> y) {
      final u = x.union(y).length;
      return u == 0 ? 0 : x.intersection(y).length / u;
    }

    var clusters = [
      for (final a in top) {a},
    ];
    Set<int> sessionsOf(Set<String> c) => c.expand((a) => occ[a]!).toSet();
    while (clusters.length > 3) {
      var best = (0, 1, -1.0);
      for (var i = 0; i < clusters.length; i++) {
        for (var j = i + 1; j < clusters.length; j++) {
          final s = jaccard(sessionsOf(clusters[i]), sessionsOf(clusters[j]));
          if (s > best.$3) best = (i, j, s);
        }
      }
      final merged = clusters[best.$1].union(clusters[best.$2]);
      clusters = [
        for (var k = 0; k < clusters.length; k++)
          if (k != best.$1 && k != best.$2) clusters[k],
        merged,
      ];
    }
    clusters.sort((a, b) => b.length.compareTo(a.length));
    return clusters;
  }

  /// Interleaves two lists, never the same artist twice in a row.
  static List<Track> _interleave(List<Track> a, List<Track> b, int limit) {
    final pool = <Track>[];
    for (var i = 0; i < max(a.length, b.length); i++) {
      if (i < a.length) pool.add(a[i]);
      if (i < b.length) pool.add(b[i]);
    }
    final out = <Track>[];
    final seen = <String>{};
    while (pool.isNotEmpty && out.length < limit) {
      final lastArtist = out.isEmpty ? null : out.last.primaryArtist;
      final idx = pool.indexWhere((t) => t.primaryArtist != lastArtist);
      final t = pool.removeAt(idx < 0 ? 0 : idx);
      if (seen.add(t.id)) out.add(t);
    }
    return out;
  }

  // ------------------------------------------------------- Today's pick

  /// Today's picks: several releases you can flip through on Home, built
  /// once a day. From your most played artists of the last 30 days, then
  /// the artists you follow or picked; popular albums in your region only
  /// when neither gives anything.
  Future<List<TodaysPick>> todaysPicks({required String region, List<AlbumRef> regionAlbums = const [], List<Track> trending = const []}) async {
    final day = dayKey(DateTime.now());
    final cachedRaw = await db.kvGet('todays_picks');
    if (cachedRaw != null) {
      final j = (jsonDecode(cachedRaw) as Map).cast<String, Object?>();
      if (j['day'] == day) {
        return [
          for (final e in (j['picks']! as List<Object?>).cast<Map<Object?, Object?>>()) TodaysPick(item: MediaItem.fromJson((e['item']! as Map).cast()), why: e['why']! as String),
        ];
      }
    }
    final skipped = (jsonDecode(await db.kvGet('todays_pick_skip') ?? '[]') as List<Object?>).cast<String>().toSet();
    final now = DateTime.now().millisecondsSinceEpoch;

    final hist = await library.historySince(now - 30 * 86400000);
    final tracks = {
      for (final t in await library.tracksByIds({for (final h in hist) h.trackId}.toList())) t.id: t,
    };
    final artistCount = <String, (int, Track)>{};
    for (final h in hist.where((h) => h.counted)) {
      final t = tracks[h.trackId];
      final a = t?.artists.firstOrNull;
      if (t == null || a?.id == null) continue;
      artistCount[a!.id!] = ((artistCount[a.id!]?.$1 ?? 0) + 1, t);
    }
    final playedAlbums = {for (final t in tracks.values) ?t.albumId};
    final top = (artistCount.entries.toList()..sort((a, b) => b.value.$1.compareTo(a.value.$1))).take(5).toList();
    final followed = await library.watchFollowedArtists().first;
    final seeds = await library.tasteSeeds();
    final more = <(String, String)>[
      for (final a in followed) (a.id, a.name),
      for (final s in seeds) (s.artistId, s.name),
    ].where((e) => !artistCount.containsKey(e.$1)).toList()..shuffle(Random(day.hashCode));
    final wanted = <(String, String)>[
      for (final e in top) (e.key, 'More like ${e.value.$2.title}'),
      for (final e in more.take(5)) (e.$1, 'From ${e.$2}'),
    ];
    var failed = false;
    final pages = await Future.wait([
      for (final (id, _) in wanted)
        yt.artist(id.startsWith('yt:') ? id.substring(3) : id).then<ArtistPage?>((p) => p).catchError((Object err) {
          Log.i('pick', 'artist lookup failed: $err');
          failed = true;
          return null;
        }),
    ]);
    final sources = [
      for (final (i, (_, why)) in wanted.indexed)
        if (pages[i] case final p?) (why: why, releases: [...p.albums, ...p.singles]),
    ];
    final fallback = [
      ...regionAlbums,
      for (final t in trending)
        if (t.albumId != null) AlbumRef(id: t.albumId!, title: t.albumTitle ?? t.title, artists: t.artists, artworkUrl: t.artworkUrl),
    ];
    final picks = collectTodaysPicks(sources: sources, played: playedAlbums, skipped: skipped, fallback: fallback, fallbackWhy: 'Popular in $region');
    // Kept for the day only when every lookup worked: picks made offline
    // would otherwise hold Home to the fallback until tomorrow.
    if (picks.isNotEmpty && !failed) {
      await db.kvSet(
        'todays_picks',
        jsonEncode({
          'day': day,
          'picks': [
            for (final p in picks) {'item': p.item.toJson(), 'why': p.why},
          ],
        }),
      );
    }
    return picks;
  }

  /// "Not interested": remember and pick the next candidate.
  Future<void> skipTodaysPick(String id) async {
    final skipped = (jsonDecode(await db.kvGet('todays_pick_skip') ?? '[]') as List<Object?>).cast<String>().toList()..add(id);
    await db.kvSet('todays_pick_skip', jsonEncode(skipped.reversed.take(100).toList()));
    await db.kvDelete('todays_picks');
  }
}
