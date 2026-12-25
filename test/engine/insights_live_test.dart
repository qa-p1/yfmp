import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/insights/insights.dart';
import 'package:yfmp/engine/models.dart';

void main() {
  test('the minutes of the You page follow the music', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final library = LibraryRepository(db, SyncWriter(db, 'test'));
    const song = Track(id: 'yt:a', title: 'A', artists: [ArtistRef('X')], durationMs: 200000);
    final minutes = <int>[], songs = <int>[];
    final a = InsightsService(db, library).watchWeekMinutes().listen(minutes.add);
    final b = library.watchHistoryCount().listen(songs.add);
    addTearDown(a.cancel);
    addTearDown(b.cancel);
    Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 80));
    await settle();
    final one = await library.startListen(song);
    await settle();
    await library.updateListen(one, msPlayed: 130000, counted: true);
    await settle();
    final two = await library.startListen(song);
    await library.updateListen(two, msPlayed: 60000, counted: true);
    await settle();
    expect(minutes, [0, 2, 3]);
    expect(songs, [0, 1, 2]);
  });
}
