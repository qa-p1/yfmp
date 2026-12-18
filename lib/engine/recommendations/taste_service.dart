import 'dart:convert';

import '../../data/db/database.dart';
import '../models.dart';
import '../../data/repositories/library_repository.dart';
import 'taste.dart';

/// Builds the [TasteProfile] from history and likes, at most once every
/// few minutes; Quick picks and autoplay both read it.
class TasteService {
  TasteService({required this.db, required this.library, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final LibraryRepository library;
  final DateTime Function() _clock;

  static const _fresh = Duration(minutes: 10);
  static const _window = Duration(days: 365);

  TasteProfile? _cached;
  DateTime? _builtAt;
  Future<TasteProfile>? _building;

  Future<TasteProfile> profile() {
    final now = _clock();
    final c = _cached;
    if (c != null && _builtAt != null && now.difference(_builtAt!) < _fresh) return Future.syncValue(c);
    return _building ??= _build(now).whenComplete(() => _building = null);
  }

  /// Call after a like or unlike so the next ranking sees it.
  void invalidate() => _cached = null;

  static const _hiddenKey = 'not_interested';
  static const _hiddenCap = 500;

  Future<({Set<String> tracks, Set<String> artists})> _hidden() async {
    final raw = await db.kvGet(_hiddenKey);
    if (raw == null) return (tracks: <String>{}, artists: <String>{});
    final j = jsonDecode(raw) as Map<String, Object?>;
    Set<String> list(String k) => {...(j[k] as List<Object?>? ?? const []).whereType<String>()};
    return (tracks: list('tracks'), artists: list('artists'));
  }

  Future<void> _saveHidden(Set<String> tracks, Set<String> artists) async {
    List<String> capped(Set<String> s) => s.toList().reversed.take(_hiddenCap).toList().reversed.toList();
    await db.kvSet(_hiddenKey, jsonEncode({'tracks': capped(tracks), 'artists': capped(artists)}));
    invalidate();
  }

  /// "Not interested" on a song: it stops turning up in Quick picks and
  /// autoplay.
  Future<void> notInterested(Track t) async {
    final h = await _hidden();
    await _saveHidden({...h.tracks, t.id}, h.artists);
  }

  /// "Not interested" on an artist: none of their songs turn up in picks.
  Future<void> notInterestedInArtist(String name) async {
    final h = await _hidden();
    await _saveHidden(h.tracks, {...h.artists, name.trim().toLowerCase()});
  }

  Future<TasteProfile> _build(DateTime now) async {
    final hist = await library.historySince(now.subtract(_window).millisecondsSinceEpoch);
    final liked = {for (final l in await (db.select(db.likes)..where((l) => l.deleted.equals(false))).get()) l.trackId};
    final ids = {...hist.map((h) => h.trackId), ...liked}.toList();
    final tracks = {for (final t in await library.tracksByIds(ids)) t.id: t};
    final p = TasteProfile.build(
      listens: [for (final h in hist) Listen(trackId: h.trackId, startedAt: h.startedAt, msPlayed: h.msPlayed, counted: h.counted)],
      liked: liked,
      tracks: tracks,
      now: now,
    );
    final hidden = await _hidden();
    final out = p.hiding(tracks: hidden.tracks, artists: hidden.artists);
    _cached = out;
    _builtAt = now;
    return out;
  }
}
