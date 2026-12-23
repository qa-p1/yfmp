import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/recommendations/taste_service.dart';

void main() {
  late AppDatabase db;
  late LibraryRepository library;
  var now = DateTime.now();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepository(db, SyncWriter(db, 'test'));
    now = DateTime.now();
  });
  tearDown(() => db.close());

  const a = Track(id: 'yt:a', title: 'A', artists: [ArtistRef('Fav')], durationMs: 200000);
  const b = Track(id: 'yt:b', title: 'B', artists: [ArtistRef('Other')], durationMs: 200000);

  test('reads plays, skips and likes from the database', () async {
    final played = await library.startListen(a);
    await library.updateListen(played, msPlayed: 199000, counted: true);
    final skipped = await library.startListen(b);
    await library.updateListen(skipped, msPlayed: 4000, counted: false);
    await library.setLiked(b, true);

    final p = await TasteService(db: db, library: library, clock: () => now).profile();
    expect(p.trackScore('yt:a'), closeTo(1.5, 0.01));
    expect(p.trackScore('yt:b'), closeTo(2, 0.01)); // like (+3) outweighs one skip (-1)
    expect(p.playedWithin('yt:a', const Duration(minutes: 5)), isTrue);
  });

  test('keeps the profile for ten minutes, then rebuilds it', () async {
    final svc = TasteService(db: db, library: library, clock: () => now);
    final first = await svc.profile();
    await library.setLiked(a, true);
    expect(identical(await svc.profile(), first), isTrue);
    now = now.add(const Duration(minutes: 11));
    expect((await svc.profile()).trackScore('yt:a'), 3);
  });

  test('"Not interested" keeps a song, or every song by an artist, out of picks', () async {
    final svc = TasteService(db: db, library: library, clock: () => now);
    await svc.notInterested(a);
    await svc.notInterestedInArtist('other');
    const c = Track(id: 'yt:c', title: 'C', artists: [ArtistRef('Third')]);
    const d = Track(id: 'yt:d', title: 'D', artists: [ArtistRef('Third'), ArtistRef('Other')]);
    final p = await svc.profile();
    expect(p.hides(a), isTrue);
    expect(p.hides(b), isTrue, reason: 'artist names match whatever their case');
    expect(p.hides(c), isFalse);
    expect(p.hides(d), isTrue, reason: 'a featured artist counts too');
    // It outlives the service: a fresh one reads it back.
    final again = await TasteService(db: db, library: library, clock: () => now).profile();
    expect(again.hides(a), isTrue);
  });
}
