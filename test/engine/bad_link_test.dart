import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yfmp/core/errors/app_failure.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/cache_repository.dart';
import 'package:yfmp/data/repositories/settings_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/audio/stream_fetcher.dart';
import 'package:yfmp/engine/audio/stream_service.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/youtube/playback_resolver.dart';
import 'package:yfmp/engine/youtube/transport.dart';

import 'fake_googlevideo.dart';

/// YouTube as it answers in December 2026: every question gets a link on a
/// server picked by chance. Some servers refuse every byte of it, and the
/// same question a moment later gets a link that plays. Now and then the
/// answer is "not a bot" or "not available" for a song that is fine.
class _MoodyYouTube {
  /// What the next questions get, whichever client asks; then 'ok'.
  /// ok: a link that plays. refused: 403 from the first byte. cut: 403 from
  /// 1 MiB on. Anything else is the reason why the song can't be played.
  final next = <String>[];
  String after = 'ok';
  final asked = <String>[];
  int status = 200;

  late final client = MockClient((q) async {
    if (q.url.path.endsWith('/player')) {
      final body = jsonDecode(q.body) as Map<String, Object?>;
      asked.add(((body['context']! as Map)['client']! as Map)['clientName']! as String);
      if (status != 200) return http.Response('{}', status);
      final say = next.isEmpty ? after : next.removeAt(0);
      if (!const {'ok', 'refused', 'cut'}.contains(say)) {
        return http.Response(
          jsonEncode({
            'playabilityStatus': {'status': 'UNPLAYABLE', 'reason': say},
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response(
        jsonEncode({
          'playabilityStatus': {'status': 'OK'},
          'streamingData': {
            'adaptiveFormats': [
              {'itag': 251, 'mimeType': 'audio/webm; codecs="opus"', 'bitrate': 150000, 'url': 'https://v.example/videoplayback?id=$say&expire=9999999999', 'contentLength': '5000000'},
            ],
          },
        }),
        200,
      );
    }
    if (q.url.host == 'v.example') {
      final id = q.url.queryParameters['id'], from = int.parse(q.url.queryParameters['range']!.split('-').first);
      final no = id == 'refused' || (id == 'cut' && from >= 1048576);
      return http.Response(no ? '' : 'ab', no ? 403 : 206);
    }
    return http.Response('', 404);
  });

  PlaybackResolver resolver() => PlaybackResolver(
    InnerTube(httpClient: client, visitorData: 'known'),
    httpClient: client,
    pause: (_) async {},
  );
}

void main() {
  late _MoodyYouTube yt;
  setUp(() => yt = _MoodyYouTube());

  group('one tap is enough when', () {
    for (final (name, answers) in [
      ('every client first gets a link that is refused', ['refused', 'refused', 'refused']),
      ('it takes three rounds to get a good link', List.filled(8, 'refused')),
      ('YouTube first thinks we are a bot', List.filled(3, 'Sign in to confirm you’re not a bot')),
      ('YouTube first says the song is not available', List.filled(3, 'This video is not available')),
      ('the answers are bad in different ways', ['Sign in to confirm you’re not a bot', 'refused', 'cut', 'This video is not available', 'refused', 'cut']),
    ]) {
      test(name, () async {
        yt.next.addAll(answers);
        expect((await yt.resolver().resolve('a')).url, contains('id=ok'));
      });
    }
  });

  test('a song that really is gone is given up after a few questions', () async {
    yt.after = 'This video is not available';
    await expectLater(yt.resolver().resolve('a'), throwsA(isA<UnplayableFailure>()));
    expect(yt.asked.length, lessThanOrEqualTo(9));
  });

  test('a song blocked in this country is asked for once more, from everyone', () async {
    yt.after = 'The uploader has not made this video available in your country';
    await expectLater(yt.resolver().resolve('a'), throwsA(isA<RegionBlockedFailure>()));
    expect(yt.asked, ['VISIONOS', 'VISIONOS', 'IOS', 'ANDROID_VR']);
  });

  test('the best client is asked again before the others', () async {
    yt.next.add('refused');
    await yt.resolver().resolve('a');
    expect(yt.asked, ['VISIONOS', 'VISIONOS']);
  });

  test('one refused link is bad luck: the best client stays first', () async {
    yt.next.add('refused');
    final r = yt.resolver();
    await r.resolve('a');
    expect(r.isDemoted('VISIONOS'), isFalse);
    expect(r.order.last.name, 'ANDROID_VR');
  });

  test('links that break off after the first part do put a client last', () async {
    yt.next.add('cut');
    final r = yt.resolver();
    await r.resolve('a');
    expect(r.isDemoted('VISIONOS'), isTrue);
    expect(r.order.last.name, 'VISIONOS');
  });

  group('while it loads', () {
    late FakeGoogleVideo video;
    late Directory tmp;
    final body = songBytes(9 * 1024 * 1024 + 11);

    setUp(() async {
      video = FakeGoogleVideo(body, latency: const Duration(milliseconds: 60));
      await video.start();
      tmp = await Directory.systemTemp.createTemp('yfmp_bad_link');
    });
    tearDown(() async {
      await video.close();
      await tmp.delete(recursive: true);
    });

    test('one refused link counts once, not once for each of the parallel requests', () async {
      for (final id in ['bad0', 'bad1', 'bad2']) {
        video.dieAfter[id] = 0;
      }
      var n = 0;
      final f = StreamFetcher(resolve: (id, {ResolvedStream? rejected}) async => video.stream(n < 3 ? 'bad${n++}' : 'good'), cacheDir: tmp, cacheStored: (_, _, _) async {});
      final pf = await f.open('yt:a');
      expect(await collect(pf.read(0, body.length - 1)), body);
      expect(n, 3);
      await f.dispose();
    });

    test('after a song gave up, the next tap gets a new link, not the refused one', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final settings = SettingsRepository(db, SyncWriter(db, 'test'));
      await settings.load();
      video.dieAfter['bad'] = 0;
      final links = _Links(video);
      final s = StreamService(db: db, cache: CacheRepository(db), resolver: links, settings: settings, cacheDir: tmp);
      await s.start();
      const t = Track(id: 'yt:a', title: 'A', artists: []);
      await s.urlFor(t);
      await expectLater(collect((await s.proxy.fetcher.open(t.id)).read(0, 1000)), throwsA(isA<HttpException>()));
      expect(links.served, everyElement(isFalse), reason: 'no byte came, so the client is not to blame');
      links.id = 'good';
      final asked = links.asked;
      await s.urlFor(t);
      expect(await collect((await s.proxy.fetcher.open(t.id)).read(0, 1000)), body.sublist(0, 1001));
      expect(links.asked - asked, 1);
      await s.proxy.stop();
      await db.close();
    });
  });
}

class _Links implements PlaybackResolver {
  _Links(this.video);
  final FakeGoogleVideo video;
  String id = 'bad';
  int asked = 0;
  final served = <bool>[];

  @override
  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high, int? preferItag}) async {
    asked++;
    return video.stream(id);
  }

  @override
  void reportRejected(String clientName, {bool served = true}) => this.served.add(served);

  @override
  Object? noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
