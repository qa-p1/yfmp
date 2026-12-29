import 'dart:isolate';

import '../../data/db/database.dart';
import '../../data/repositories/library_repository.dart';
import '../models.dart';

enum InsightsPeriod {
  week(7, '7 days'),
  month(30, '30 days'),
  quarter(90, '90 days'),
  year(365, 'Year'),
  all(null, 'All time');

  const InsightsPeriod(this.days, this.label);
  final int? days;
  final String label;
}

class RankedTrack {
  const RankedTrack(this.track, this.plays, this.ms);
  final Track track;
  final int plays;
  final int ms;
}

class RankedName {
  const RankedName(this.id, this.name, this.plays, this.artworkUrl);
  final String? id;
  final String name;
  final int plays;
  final String? artworkUrl;
}

class Insights {
  const Insights({
    required this.totalMs,
    required this.previousMs,
    required this.streakDays,
    required this.topTracks,
    required this.topArtists,
    required this.topAlbums,
    required this.dailyMinutes,
    required this.clock,
    required this.newTracks,
  });

  final int totalMs;
  final int? previousMs;
  final int streakDays;
  final List<RankedTrack> topTracks;
  final List<RankedName> topArtists;
  final List<RankedName> topAlbums;

  /// Minutes per day, oldest first (at most 90 bars).
  final List<(DateTime, int)> dailyMinutes;

  /// 7 × 24 grid of minutes (weekday 0 = Monday).
  final List<List<int>> clock;
  final List<Track> newTracks;

  static const empty = Insights(totalMs: 0, previousMs: null, streakDays: 0, topTracks: [], topArtists: [], topAlbums: [], dailyMinutes: [], clock: [], newTracks: []);
}

typedef _H = (String trackId, int startedAt, int msPlayed, bool counted);

/// Listening insights (spec 03 §10). Counting happens in an isolate.
class InsightsService {
  InsightsService(this.db, this.library);
  final AppDatabase db;
  final LibraryRepository library;

  Future<Insights> compute(InsightsPeriod period, {DateTime? now}) async {
    final n = now ?? DateTime.now();
    final all = await library.historySince(0);
    if (all.isEmpty) return Insights.empty;
    final rows = <_H>[for (final h in all) (h.trackId, h.startedAt, h.msPlayed, h.counted)];
    final nowMs = n.millisecondsSinceEpoch;
    final since = period.days == null ? 0 : nowMs - period.days! * 86400000;
    final prevSince = period.days == null ? null : since - period.days! * 86400000;
    final tz = n.timeZoneOffset.inMilliseconds;

    final r = await _crunchInIsolate(rows, since, prevSince, nowMs, tz);
    final ids = {...r.topTracks.map((e) => e.$1), ...r.newIds, ...r.artistSample.values, ...r.albumSample.values};
    final tracks = {for (final t in await library.tracksByIds(ids.toList())) t.id: t};

    final artistPlays = <String, (String?, int, String?)>{};
    final albumPlays = <String, (String?, int, String?)>{};
    for (final (id, plays) in r.trackPlays) {
      final t = tracks[id] ?? await library.trackById(id);
      if (t == null) continue;
      tracks[id] = t;
      final a = t.artists.firstOrNull;
      if (a != null) {
        final prev = artistPlays[a.name];
        artistPlays[a.name] = (a.id, (prev?.$2 ?? 0) + plays, prev?.$3 ?? t.artworkUrl);
      }
      if (t.albumTitle != null) {
        final prev = albumPlays[t.albumTitle!];
        albumPlays[t.albumTitle!] = (t.albumId, (prev?.$2 ?? 0) + plays, prev?.$3 ?? t.artworkUrl);
      }
    }
    List<RankedName> rank(Map<String, (String?, int, String?)> m) =>
        (m.entries.toList()..sort((a, b) => b.value.$2.compareTo(a.value.$2))).take(50).map((e) => RankedName(e.value.$1, e.key, e.value.$2, e.value.$3)).toList();

    return Insights(
      totalMs: r.totalMs,
      previousMs: r.previousMs,
      streakDays: r.streak,
      topTracks: [
        for (final (id, plays, ms) in r.topTracks)
          if (tracks[id] != null) RankedTrack(tracks[id]!, plays, ms),
      ],
      topArtists: rank(artistPlays),
      topAlbums: rank(albumPlays),
      dailyMinutes: [for (final (d, m) in r.daily) (DateTime.fromMillisecondsSinceEpoch(d), m)],
      clock: r.clock,
      newTracks: [for (final id in r.newIds) ?tracks[id]],
    );
  }

  /// Minutes listened in the last 7 days (shown on the You page).
  Future<int> weekMinutes() async {
    final h = await library.historySince(DateTime.now().millisecondsSinceEpoch - 7 * 86400000);
    return h.fold<int>(0, (a, b) => a + b.msPlayed) ~/ 60000;
  }

  /// The same, and again each time something was listened to.
  Stream<int> watchWeekMinutes() => (db.select(db.history)..limit(1)).watch().asyncMap((_) => weekMinutes()).distinct();
}

class _Crunched {
  _Crunched(this.totalMs, this.previousMs, this.streak, this.topTracks, this.trackPlays, this.daily, this.clock, this.newIds, this.artistSample, this.albumSample);
  final int totalMs;
  final int? previousMs;
  final int streak;
  final List<(String, int, int)> topTracks;
  final List<(String, int)> trackPlays;
  final List<(int, int)> daily;
  final List<List<int>> clock;
  final List<String> newIds;
  final Map<String, String> artistSample;
  final Map<String, String> albumSample;
}

// Top level so the isolate closure can't capture the service's `this`.
Future<_Crunched> _crunchInIsolate(List<_H> rows, int since, int? prevSince, int now, int tz) => Isolate.run(() => _crunch(rows, since, prevSince, now, tz));

/// Whole minutes, rounded down like the total, but never 0 for a day or hour that had music.
int _minutes(int ms) => ms <= 0 ? 0 : (ms ~/ 60000).clamp(1, 1 << 31);

_Crunched _crunch(List<_H> rows, int since, int? prevSince, int now, int tz) {
  const day = 86400000;
  int dayOf(int ms) => (ms + tz) ~/ day;
  var total = 0;
  var prev = prevSince == null ? null : 0;
  final plays = <String, int>{};
  final ms = <String, int>{};
  final perDay = <int, int>{};
  // Summed in milliseconds and turned into minutes once at the end: rounding
  // every play down first lost up to a minute per song.
  final clockMs = List.generate(7, (_) => List.filled(24, 0));
  final firstHeard = <String, int>{};
  final activeDays = <int>{};
  for (final (id, at, played, counted) in rows) {
    firstHeard[id] = firstHeard[id] == null || at < firstHeard[id]! ? at : firstHeard[id]!;
    if (played > 0) activeDays.add(dayOf(at));
    if (at >= since) {
      total += played;
      ms[id] = (ms[id] ?? 0) + played;
      if (counted) plays[id] = (plays[id] ?? 0) + 1;
      perDay[dayOf(at)] = (perDay[dayOf(at)] ?? 0) + played;
      final local = DateTime.fromMillisecondsSinceEpoch(at + tz, isUtc: true);
      clockMs[local.weekday - 1][local.hour] += played;
    } else if (prevSince != null && at >= prevSince) {
      prev = prev! + played;
    }
  }
  var streak = 0;
  // Today isn't over: a streak only ends after a whole day without music.
  final today = dayOf(now);
  for (var d = activeDays.contains(today) ? today : today - 1; activeDays.contains(d); d--) {
    streak++;
  }
  final ranked = plays.entries.toList()..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : (ms[b.key] ?? 0).compareTo(ms[a.key] ?? 0));
  final firstDay = since == 0 ? (perDay.keys.isEmpty ? dayOf(now) : perDay.keys.reduce((a, b) => a < b ? a : b)) : dayOf(since) + 1;
  final start = firstDay < dayOf(now) - 89 ? dayOf(now) - 89 : firstDay;
  return _Crunched(
    total,
    prev,
    streak,
    [for (final e in ranked.take(50)) (e.key, e.value, ms[e.key] ?? 0)],
    [for (final e in ranked) (e.key, e.value)],
    [for (var d = start; d <= dayOf(now); d++) (d * day - tz, _minutes(perDay[d] ?? 0))],
    [
      for (final hours in clockMs) [for (final v in hours) _minutes(v)],
    ],
    [
      for (final e in firstHeard.entries)
        if (e.value >= since && since > 0) e.key,
    ].take(50).toList(),
    const {},
    const {},
  );
}
