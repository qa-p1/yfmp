import 'dart:async';
import 'dart:convert';
import 'dart:math';

import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import '../../data/repositories/library_repository.dart';
import '../models.dart';
import '../youtube/youtube_music.dart';
import 'taste.dart';
import 'taste_service.dart';

/// Releases from this year and last ([year] and [year] - 1) across your
/// artists' release lists (each list newest first, as artist pages give
/// them): newest first, two per artist, none you've played, [limit] in all.
List<AlbumRef> collectNewReleases(List<List<AlbumRef>> byArtist, {required Set<String> played, required int year, int limit = 12}) {
  final picked = <(int, int, AlbumRef)>[];
  final seen = <String>{};
  for (final (ai, list) in byArtist.indexed) {
    var taken = 0;
    for (final a in list) {
      if (taken >= 2) break;
      final y = a.year;
      if (y == null || y < year - 1 || played.contains(a.id) || !seen.add(a.id)) continue;
      picked.add((y, ai, a));
      taken++;
    }
  }
  picked.sort((x, y) {
    final d = y.$1.compareTo(x.$1);
    return d != 0 ? d : x.$2.compareTo(y.$2);
  });
  return [for (final p in picked.take(limit)) p.$3];
}

/// Home's personal sections, built from your artists once a day.
class PersonalHome {
  const PersonalHome({this.newReleases = const [], this.becauseArtist, this.becauseTracks = const [], this.likeArtists = const []});
  final List<AlbumRef> newReleases;

  /// "Because you play [becauseArtist]": songs related to theirs.
  final String? becauseArtist;
  final List<Track> becauseTracks;

  /// Artists that fans of your top artists also play, that you don't follow.
  final List<ArtistSummary> likeArtists;

  Map<String, Object?> toJson() => {
    'new': [for (final a in newReleases) a.toJson()],
    'because': becauseArtist,
    'becauseTracks': [for (final t in becauseTracks) t.toJson()],
    'like': [for (final a in likeArtists) a.toJson()],
  };

  static PersonalHome fromJson(Map<String, Object?> j) {
    List<T> list<T>(String k, T Function(Map<String, Object?>) f) => [for (final e in (j[k] as List<Object?>?) ?? const []) f((e! as Map).cast())];
    return PersonalHome(
      newReleases: list('new', AlbumRef.fromJson),
      becauseArtist: j['because'] as String?,
      becauseTracks: list('becauseTracks', Track.fromJson),
      likeArtists: list('like', ArtistSummary.fromJson),
    );
  }
}

class PersonalHomeService {
  PersonalHomeService({required this.db, required this.library, required this.yt, this.taste});
  final AppDatabase db;
  final LibraryRepository library;
  final YouTubeMusic yt;
  final TasteService? taste;

  static const _key = 'personal_home_v1';

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  bool _failed = false;

  Future<PersonalHome> load({bool force = false}) async {
    final now = DateTime.now();
    PersonalHome? earlier;
    final raw = await db.kvGet(_key);
    if (raw != null) {
      try {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        earlier = PersonalHome.fromJson((j['home']! as Map).cast());
        if (!force && j['day'] == _day(now)) return earlier;
      } on Object {
        // Rebuild below.
      }
    }
    _failed = false;
    final home = await _build(now);
    // Nothing came back (offline): yesterday's sections beat empty ones.
    if (_failed && earlier != null && home.newReleases.isEmpty && home.becauseTracks.isEmpty && home.likeArtists.isEmpty) return earlier;
    // Built offline (or half offline): show it, but build again next time
    // rather than keep the gaps for the rest of the day.
    if (!_failed) await db.kvSet(_key, jsonEncode({'day': _day(now), 'home': home.toJson()}));
    return home;
  }

  Future<PersonalHome> _build(DateTime now) async {
    final ms = now.millisecondsSinceEpoch;
    final hist = await library.historySince(ms - 30 * 86400000);
    final tracks = {
      for (final t in await library.tracksByIds({for (final h in hist) h.trackId}.toList())) t.id: t,
    };
    final count = <String, (int, ArtistRef, Track)>{};
    for (final h in hist.where((h) => h.counted)) {
      final t = tracks[h.trackId];
      final a = t?.artists.firstOrNull;
      if (t == null || a?.id == null) continue;
      final prev = count[a!.id!];
      count[a.id!] = ((prev?.$1 ?? 0) + 1, a, prev?.$3 ?? t);
    }
    final top = count.values.toList()..sort((x, y) => y.$1.compareTo(x.$1));
    final followed = await library.watchFollowedArtists().first;
    final seeds = await library.tasteSeeds();
    final followedIds = {for (final a in followed) a.id};

    // Artists to look at: most played first, then followed and picked.
    final ids = <String, String>{
      for (final e in top.take(8)) e.$2.id!: e.$2.name,
      for (final a in followed) a.id: a.name,
      for (final s in seeds) s.artistId: s.name,
    };
    final wanted = ids.entries.take(12).toList();
    final pages = await Future.wait([
      for (final e in wanted)
        yt.artist(e.key.startsWith('yt:') ? e.key.substring(3) : e.key).then<ArtistPage?>((p) => p).catchError((Object err) {
          Log.i('personal', 'artist ${e.value} failed: $err');
          _failed = true;
          return null;
        }),
    ]);
    final played = {for (final t in tracks.values) ?t.albumId};
    final newReleases = collectNewReleases(
      [
        for (final p in pages)
          if (p != null) [...p.singles, ...p.albums]..sort((a, b) => (b.year ?? 0).compareTo(a.year ?? 0)),
      ],
      played: played,
      year: now.year,
    );

    // Because you play: a different one of your top five each day.
    String? becauseArtist;
    var becauseTracks = const <Track>[];
    final pool = top.isNotEmpty
        ? [for (final e in top.take(5)) (e.$2.name, e.$3)]
        : [
            for (final (i, e) in wanted.indexed)
              if (pages[i]?.topSongs.firstOrNull case final t?) (e.value, t),
          ];
    if (pool.isNotEmpty) {
      final (name, sample) = pool[now.day % pool.length];
      final vid = sample.videoId;
      if (vid != null) {
        try {
          final profile = await taste?.profile() ?? TasteProfile.empty;
          final heard = {for (final h in hist) h.trackId};
          final related = (await yt.related(vid)).where((t) => !heard.contains(t.id)).toList();
          becauseTracks = rankTracks(related, profile).take(15).toList();
          becauseArtist = name;
        } on Object catch (e) {
          Log.i('personal', 'related failed: $e');
          _failed = true;
        }
      }
    }

    // Artists you might like: fans of your top artists also play these.
    final mine = {...followedIds, ...ids.keys};
    final like = <ArtistSummary>[];
    final seenIds = <String>{};
    for (final p in pages.take(3)) {
      for (final a in p?.related ?? const <ArtistSummary>[]) {
        if (mine.contains(a.id) || !seenIds.add(a.id)) continue;
        like.add(a);
      }
    }
    like.shuffle(Random(now.day));
    return PersonalHome(newReleases: newReleases, becauseArtist: becauseArtist, becauseTracks: becauseTracks, likeArtists: like.take(12).toList());
  }
}
