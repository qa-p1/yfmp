import 'dart:math';

import '../models.dart';

/// One play from history, reduced to what taste needs.
class Listen {
  const Listen({required this.trackId, required this.startedAt, required this.msPlayed, required this.counted});
  final String trackId;
  final int startedAt;
  final int msPlayed;
  final bool counted;
}

/// On-device taste (plan D1): a score per song and per artist from plays,
/// finishes, quick skips and likes. Every play fades with a 60-day
/// half-life, so what you play now matters more than last year.
class TasteProfile {
  TasteProfile._(this._track, this._artist, this._lastPlayed, this._now, [this._hiddenTracks = const {}, this._hiddenArtists = const {}]);

  static final empty = TasteProfile._(const {}, const {}, const {}, 0);

  static const halfLife = Duration(days: 60);
  static const quickSkip = Duration(seconds: 30);

  static const _play = 1.0;
  static const _finish = 0.5;
  static const _skip = -1.0;
  static const _like = 3.0;
  static const _artistShare = 0.3;

  final Map<String, double> _track;
  final Map<String, double> _artist;
  final Map<String, int> _lastPlayed;
  final int _now;
  final Set<String> _hiddenTracks;
  final Set<String> _hiddenArtists;

  /// The same profile, also leaving out songs and artists marked "Not
  /// interested" (artist names in any case).
  TasteProfile hiding({Set<String> tracks = const {}, Set<String> artists = const {}}) => TasteProfile._(_track, _artist, _lastPlayed, _now, tracks, {for (final a in artists) a.trim().toLowerCase()});

  /// True for a song, or a song by any artist, marked "Not interested".
  bool hides(Track t) => _hiddenTracks.contains(t.id) || t.artists.any((a) => _hiddenArtists.contains(a.name.trim().toLowerCase()));

  factory TasteProfile.build({required Iterable<Listen> listens, required Set<String> liked, required Map<String, Track> tracks, required DateTime now}) {
    final nowMs = now.millisecondsSinceEpoch;
    final track = <String, double>{};
    final artist = <String, double>{};
    final last = <String, int>{};
    void add(String id, double v) {
      track[id] = (track[id] ?? 0) + v;
      final a = tracks[id]?.primaryArtist;
      if (a != null) artist[a] = (artist[a] ?? 0) + v;
    }

    for (final l in listens) {
      last[l.trackId] = max(last[l.trackId] ?? 0, l.startedAt);
      final age = max(0, nowMs - l.startedAt) / halfLife.inMilliseconds;
      final fade = pow(0.5, age).toDouble();
      final dur = tracks[l.trackId]?.durationMs;
      double v;
      if (!l.counted && l.msPlayed < quickSkip.inMilliseconds) {
        v = _skip;
      } else {
        v = _play;
        if (dur != null && dur > 0 && l.msPlayed >= dur * 0.9) v += _finish;
      }
      add(l.trackId, v * fade);
    }
    for (final id in liked) {
      add(id, _like);
    }
    return TasteProfile._(track, artist, last, nowMs);
  }

  bool get isEmpty => _track.isEmpty;

  double trackScore(String id) => _track[id] ?? 0;

  double artistScore(String? name) => name == null ? 0 : _artist[name] ?? 0;

  /// What a song is worth to you: its own score plus a share of its artist's.
  double scoreOf(Track t) => trackScore(t.id) + _artistShare * artistScore(t.primaryArtist);

  bool playedWithin(String id, Duration d) {
    final at = _lastPlayed[id];
    return at != null && _now - at < d.inMilliseconds;
  }
}

/// Orders [candidates] for Quick picks and autoplay (plan D2).
///
/// The source order (YouTube's own relevance) is a soft prior; taste moves
/// songs up or down from there. Duplicates and songs played within
/// [skipPlayedWithin] are dropped. No artist appears twice within [spacing]
/// songs unless only that artist is left; [after] is what plays just before
/// the list (the current song for autoplay), so spacing carries across.
List<Track> rankTracks(List<Track> candidates, TasteProfile taste, {int spacing = 4, Duration? skipPlayedWithin, List<Track> after = const []}) {
  final seen = <String>{};
  final scored = <(Track, double)>[];
  for (final (i, t) in candidates.indexed) {
    if (!seen.add(t.id) || taste.hides(t)) continue;
    if (skipPlayedWithin != null && taste.playedWithin(t.id, skipPlayedWithin)) continue;
    // Prior falls from 1 to about 0.2 down a list of 30; a liked song (3)
    // or a song skipped twice (-2) outweighs its position.
    final prior = 1 / (1 + i * 0.13);
    scored.add((t, prior + taste.scoreOf(t)));
  }
  // Stable sort: equal scores keep the source order.
  final order = [for (var i = 0; i < scored.length; i++) i]
    ..sort((a, b) {
      final c = scored[b].$2.compareTo(scored[a].$2);
      return c != 0 ? c : a.compareTo(b);
    });
  final pool = [for (final i in order) scored[i].$1];

  final out = <Track>[];
  final played = [...after];
  while (pool.isNotEmpty) {
    final recent = played.skip(max(0, played.length - (spacing - 1))).map((t) => t.primaryArtist).toSet();
    var pick = pool.indexWhere((t) => !recent.contains(t.primaryArtist));
    if (pick < 0) pick = 0;
    final t = pool.removeAt(pick);
    out.add(t);
    played.add(t);
  }
  return out;
}

/// A copy with another speed or sound, wherever the title says so.
final _altered = RegExp(r'\b(slowed|reverb(ed)?|sped[\s-]?up|speed(ed)?[\s-]?up|nightcore|daycore|8d audio|bass[\s-]?boost(ed)?|karaoke)\b', caseSensitive: false);

/// The same, for words that are also names of songs: only after the name,
/// in brackets or behind a dash.
final _alteredNote = RegExp(r'\b(instrumental|a?cappella|acapella|lo-?fi|cover(ed)?|tribute|nightcore|8d|loop(ed)?|\d+[\s-]?hours?|one hour)\b', caseSensitive: false);
final _brackets = RegExp(r'\s*[\(\[][^\)\]]*[\)\]]');
final _versionWords = RegExp(r'\b(remaster(ed)?|live|lyrics?|official|video|audio|visuali[sz]er|version|edit|remix|mix|acoustic|demo|extended|feat\.?|ft\.?|with)\b', caseSensitive: false);

final _dash = RegExp(r'\s+[-–|]\s+');

/// True for a slowed, sped up, karaoke or otherwise altered upload.
bool isAltered(String title) {
  final m = _altered.firstMatch(title);
  if (m != null && m.start > 0) return true;
  if (_brackets.allMatches(title).any((b) => _alteredNote.hasMatch(b[0]!))) return true;
  final cut = _dash.firstMatch(title);
  return cut != null && _alteredNote.hasMatch(title.substring(cut.end));
}

/// The song's name without what only says which version it is.
String songName(String title) {
  var s = title.replaceAllMapped(_brackets, (m) => _altered.hasMatch(m[0]!) || _alteredNote.hasMatch(m[0]!) || _versionWords.hasMatch(m[0]!) ? '' : m[0]!);
  // "Song - Slowed", "Song | Live at …", "song slowed and reverbed".
  final cut = _dash.firstMatch(s);
  if (cut != null && cut.start > 0) {
    final note = s.substring(cut.end);
    if (_altered.hasMatch(note) || _alteredNote.hasMatch(note) || _versionWords.hasMatch(note)) s = s.substring(0, cut.start);
  }
  final word = _altered.firstMatch(s);
  if (word != null && word.start > 0) s = s.substring(0, word.start);
  return s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
}

/// Leaves out other versions: of [seed] whoever uploaded them, and of any
/// song in [heard] or earlier in the list by the same artist. Altered
/// uploads only stay when [seed] is one itself.
List<Track> withoutVersions(List<Track> candidates, {required Track seed, List<Track> heard = const []}) {
  String key(Track t) => '${songName(t.title)}|${(t.primaryArtist ?? '').toLowerCase()}';
  final name = songName(seed.title);
  final altered = isAltered(seed.title);
  final seen = {for (final t in heard) key(t)};
  return [
    for (final t in candidates)
      if ((altered || !isAltered(t.title)) && (name.isEmpty || songName(t.title) != name) && seen.add(key(t))) t,
  ];
}
