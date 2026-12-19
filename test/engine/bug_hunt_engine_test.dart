import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/cache_repository.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/lyrics/lrclib.dart';
import 'package:yfmp/engine/lyrics/lyrics_service.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/recommendations/home_feed.dart';
import 'package:yfmp/engine/update/update_checker.dart';
import 'package:yfmp/engine/youtube/transport.dart';
import 'package:yfmp/engine/youtube/youtube_music.dart';

http.Client _offline() => MockClient((_) async => throw const SocketException('Network is unreachable'));

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('lyrics', () {
    LyricsService service(http.Client client) => LyricsService(
      library: LibraryRepository(db, SyncWriter(db, 'test')),
      cache: CacheRepository(db),
      lrclib: LrcLib(userAgent: 'test', client: client),
      yt: YouTubeMusic(InnerTube(httpClient: client)),
    );
    const local = Track(id: 'local:1', title: 'Tum Hi Ho', artists: [ArtistRef('Arijit Singh')], durationMs: 262000);

    test('offline is not remembered as "no lyrics"', () async {
      final s = service(_offline());
      await expectLater(s.forTrack(local), throwsA(isA<LyricsUnreachable>()));
      expect(await CacheRepository(db).lyrics(local.id), isNull);
    });

    test('a real "not found" is still remembered', () async {
      final s = service(MockClient((r) async => r.url.path.endsWith('/search') ? http.Response('[]', 200) : http.Response('{}', 404)));
      expect(await s.forTrack(local), isNull);
      expect((await CacheRepository(db).lyrics(local.id))!.notFound, isTrue);
    });

    test('misses remembered by older versions are forgotten once', () async {
      final cache = CacheRepository(db);
      await cache.putLyrics('local:1', text: null, lrc: false, provider: 'LRCLIB');
      await cache.putLyrics('local:2', text: 'la la', lrc: false, provider: 'LRCLIB');
      await cache.forgetOldLyricsMisses();
      expect(await cache.lyrics('local:1'), isNull);
      expect((await cache.lyrics('local:2'))!.body, 'la la');
      // Only once: a real miss after that stays remembered.
      await cache.putLyrics('local:1', text: null, lrc: false, provider: 'LRCLIB');
      await cache.forgetOldLyricsMisses();
      expect((await cache.lyrics('local:1'))!.notFound, isTrue);
    });

    test('lyrics found online after an offline try', () async {
      await expectLater(service(_offline()).forTrack(local), throwsA(isA<LyricsUnreachable>()));
      final online = service(MockClient((r) async => http.Response(jsonEncode({'plainLyrics': 'Hum tere bin'}), 200)));
      expect((await online.forTrack(local))!.plain, 'Hum tere bin');
    });
  });

  group('update check', () {
    test('a failed check is an error, never "up to date"', () async {
      final u = UpdateChecker(db, '0.3.2', client: _offline());
      await expectLater(u.check(beta: false, force: true), throwsA(isA<UpdateCheckFailed>()));
      final down = UpdateChecker(db, '0.3.2', client: MockClient((_) async => http.Response('oops', 502)));
      await expectLater(down.check(beta: false, force: true), throwsA(isA<UpdateCheckFailed>()));
    });

    test('finds a newer stable release, and none when this is the newest', () async {
      final newer = UpdateChecker(
        db,
        '0.3.2-beta.1',
        client: MockClient((_) async => http.Response(jsonEncode({'tag_name': 'v0.4.0', 'html_url': 'https://x', 'assets': <Object>[]}), 200)),
      );
      expect((await newer.check(beta: false, force: true))!.version, '0.4.0');
      final same = UpdateChecker(db, '0.4.0', client: MockClient((_) async => http.Response(jsonEncode({'tag_name': 'v0.4.0', 'html_url': 'https://x'}), 200)));
      expect(await same.check(beta: false, force: true), isNull);
      // The earlier find is cleared, so the badge goes away.
      expect(await same.lastFound(), isNull);
    });

    test('a beta found earlier is not offered once betas are off', () async {
      final u = UpdateChecker(
        db,
        '0.3.2',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode([
              {'tag_name': 'v0.4.0-beta.1', 'prerelease': true, 'html_url': 'https://x'},
            ]),
            200,
          ),
        ),
      );
      expect((await u.check(beta: true, force: true))!.version, '0.4.0-beta.1');
      expect(await u.lastFound(beta: false), isNull);
      expect(await u.lastFound(beta: true), isNotNull);
    });

    test('no stable release yet is "up to date", not a failure', () async {
      final u = UpdateChecker(db, '0.3.2', client: MockClient((_) async => http.Response('{"message":"Not Found"}', 404)));
      expect(await u.check(beta: false, force: true), isNull);
    });
  });

  group('home feed', () {
    test('offline with nothing cached is an error, not an empty Home', () async {
      final home = HomeService(YouTubeMusic(InnerTube(httpClient: _offline())), CacheRepository(db));
      await expectLater(home.refresh('IN'), throwsA(anything));
    });
  });
}
