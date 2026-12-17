import '../../data/db/database.dart';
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
    _cached = p;
    _builtAt = now;
    return p;
  }
}
