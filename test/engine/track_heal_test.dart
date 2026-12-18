import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';

void main() {
  late AppDatabase db;
  late LibraryRepository library;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepository(db, SyncWriter(db, 'test'));
  });
  tearDown(() => db.close());

  test('a song saved without its artist gets the artist the next time it is seen', () async {
    await library.ensureTracks([const Track(id: 'yt:abc', title: 'Tum Hi Ho')]);
    expect((await library.trackById('yt:abc'))!.artists, isEmpty);

    await library.ensureTracks([
      const Track(id: 'yt:abc', title: 'Tum Hi Ho', artists: [ArtistRef('Arijit Singh', 'yt:UCx')]),
    ]);
    expect((await library.trackById('yt:abc'))!.artists.single.name, 'Arijit Singh');
  });

  test('a known artist is never replaced by an empty one', () async {
    await library.ensureTracks([
      const Track(id: 'yt:abc', title: 'Tum Hi Ho', artists: [ArtistRef('Arijit Singh')]),
    ]);
    await library.ensureTracks([const Track(id: 'yt:abc', title: 'Tum Hi Ho')]);
    expect((await library.trackById('yt:abc'))!.artists.single.name, 'Arijit Singh');
  });
}
