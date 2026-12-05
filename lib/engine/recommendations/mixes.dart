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
    final seeds = await library.tasteSeeds();
    final picked = <Track>[];
    for (final s in seeds.take(6)) {
      try {
        final page = await yt.artist(s.artistId.substring(3));
        picked.addAll(page.topSongs.take(6));
      } on Object catch (e) {
        Log.i('mixes', 'seed artist failed: $e');
      }
    }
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

  Future<TodaysPick?> todaysPick({required String region, List<Shelf> home = const [], List<AlbumRef> regionAlbums = const [], List<Track> trending = const []}) async {
    final day = dayKey(DateTime.now());
    final cachedRaw = await db.kvGet('todays_pick');
    if (cachedRaw != null) {
      final j = (jsonDecode(cachedRaw) as Map).cast<String, Object?>();
      if (j['day'] == day) return TodaysPick(item: MediaItem.fromJson((j['item']! as Map).cast()), why: j['why']! as String);
    }
    final skipped = (jsonDecode(await db.kvGet('todays_pick_skip') ?? '[]') as List<Object?>).cast<String>().toSet();
    final now = DateTime.now().millisecondsSinceEpoch;
    TodaysPick? pick;

    // 1. Unplayed album/single by a top-5 artist of the last 30 days.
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
    final topArtists = (artistCount.entries.toList()..sort((a, b) => b.value.$1.compareTo(a.value.$1))).take(5);
    for (final e in topArtists) {
      try {
        final page = await yt.artist(e.key.substring(3));
        final candidate = [...page.albums, ...page.singles].where((a) => !playedAlbums.contains(a.id) && !skipped.contains(a.id)).firstOrNull;
        if (candidate != null) {
          pick = TodaysPick(item: AlbumItem(candidate), why: 'More like ${e.value.$2.title}');
          break;
        }
      } on Object catch (err) {
        Log.i('pick', 'artist lookup failed: $err');
      }
    }

    // 2. YouTube Music's own picks not played in the last 7 days.
    if (pick == null) {
      final week = {for (final h in hist.where((h) => h.startedAt >= now - 7 * 86400000)) h.trackId};
      for (final s in home) {
        final item = s.items.where((i) => i is! ArtistItem && !week.contains(i.id) && !skipped.contains(i.id)).firstOrNull;
        if (item != null) {
          pick = TodaysPick(item: item, why: 'Picked for you');
          break;
        }
      }
    }

    // 3. Top trending album for the region.
    if (pick == null) {
      final a = regionAlbums.where((a) => !skipped.contains(a.id)).firstOrNull;
      if (a != null) pick = TodaysPick(item: AlbumItem(a), why: 'Trending in $region');
    }
    // 4. The album of a top trending song (new installs whose Home and
    // new-releases pages came back without albums).
    if (pick == null) {
      final t = trending.where((t) => !skipped.contains(t.albumId ?? t.id)).firstOrNull;
      if (t != null) {
        pick = t.albumId != null
            ? TodaysPick(
                item: AlbumItem(AlbumRef(id: t.albumId!, title: t.albumTitle ?? t.title, artists: t.artists, artworkUrl: t.artworkUrl)),
                why: 'Trending now',
              )
            : TodaysPick(item: TrackItem(t), why: 'Trending now');
      }
    }
    if (pick != null) {
      await db.kvSet('todays_pick', jsonEncode({'day': day, 'item': pick.item.toJson(), 'why': pick.why}));
    }
    return pick;
  }

  /// "Not interested": remember and pick the next candidate.
  Future<void> skipTodaysPick(String id) async {
    final skipped = (jsonDecode(await db.kvGet('todays_pick_skip') ?? '[]') as List<Object?>).cast<String>().toList()..add(id);
    await db.kvSet('todays_pick_skip', jsonEncode(skipped.reversed.take(100).toList()));
    await db.kvDelete('todays_pick');
  }
}
