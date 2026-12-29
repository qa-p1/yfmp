import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yfmp/core/errors/app_failure.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/cache_repository.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/data/repositories/playlist_repository.dart';
import 'package:yfmp/data/repositories/settings_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/audio/queue.dart';
import 'package:yfmp/engine/audio/stream_service.dart';
import 'package:yfmp/engine/downloads/download_manager.dart';
import 'package:yfmp/engine/insights/insights.dart';
import 'package:yfmp/engine/lyrics/lyrics_service.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/platform/mobile_data.dart';
import 'package:yfmp/engine/recommendations/home_feed.dart';
import 'package:yfmp/engine/sync/secure_store.dart';
import 'package:yfmp/engine/sync/sync_engine.dart';
import 'package:yfmp/engine/youtube/playback_resolver.dart';
import 'package:yfmp/engine/youtube/transport.dart';
import 'package:yfmp/engine/youtube/youtube_music.dart';

Track _t(String id) => Track(id: 'yt:$id', title: id, artists: const []);
QueueContext _ctx(String id) => QueueContext(type: 'album', id: id, title: id);

void main() {
  late AppDatabase db;
  late SyncWriter writer;
  late LibraryRepository library;
  late SettingsRepository settings;
  late Directory dir;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    writer = SyncWriter(db, 'test');
    library = LibraryRepository(db, writer);
    settings = SettingsRepository(db, writer);
    await settings.load();
    dir = await Directory.systemTemp.createTemp('yfmp_small');
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  group('Previous', () {
    test('back into another album leaves this one where it was', () {
      final q = PlayQueue()
        ..playContext(_ctx('A'), [for (var i = 0; i < 9; i++) _t('a$i')], startIndex: 7)
        ..playContext(_ctx('B'), [_t('b0'), _t('b1')]);
      expect(q.previous()!.title, 'a7');
      expect(q.remainingCount, 2);
      expect(q.upcoming.map((u) => u.track.title), ['b0', 'b1']);
      q
        ..setShuffle(true)
        ..setShuffle(false);
      expect(q.next()!.title, 'b0');
      expect(q.next()!.title, 'b1');
      expect(q.next(), isNull);
    });

    test('back to a song from Up next does not lose the album song after it', () {
      final q = PlayQueue()
        ..playContext(_ctx('A'), [_t('a0'), _t('a1'), _t('a2')])
        ..playNext([_t('u')]);
      expect(q.next()!.title, 'u');
      expect(q.next()!.title, 'a1');
      expect(q.previous()!.title, 'u');
      expect(q.next()!.title, 'a1');
      expect(q.next()!.title, 'a2');
    });

    test('back after shuffle was turned off goes on from that song', () {
      final q = PlayQueue()..playContext(_ctx('A'), [for (var i = 0; i < 6; i++) _t('a$i')], shuffled: true, seed: 3);
      final first = q.current!.title;
      q
        ..next()
        ..setShuffle(false);
      expect(q.previous()!.title, first);
      final n = int.parse(first.substring(1));
      expect(q.upcoming.map((u) => u.track.title), [for (var i = n + 1; i < 6; i++) 'a$i']);
    });
  });

  test('Undo puts a removed song back in its place', () {
    final q = PlayQueue()
      ..playContext(_ctx('A'), [for (var i = 0; i < 5; i++) _t('a$i')])
      ..addToQueue([_t('u0'), _t('u1'), _t('u2')]);
    List<String> up() => [for (final u in q.upcoming) u.track.title];
    final before = up();
    for (final i in [1, 4]) {
      final undo = q.remove(q.upcoming[i]);
      expect(up(), [...before]..removeAt(i));
      undo();
      expect(up(), before);
    }
  });

  test('the rest of a long list joins behind it, unless something else is on', () {
    final ctx = _ctx('A');
    final q = PlayQueue()..playContext(ctx, [_t('a0'), _t('a1')]);
    q.next();
    q.extendContext(ctx, [_t('a2'), _t('a3')]);
    expect(q.upcoming.map((u) => u.track.title), ['a2', 'a3']);
    expect(q.previous()!.title, 'a0');
    expect(q.remainingCount, 3);
    q
      ..playContext(_ctx('B'), [_t('b0')])
      ..extendContext(ctx, [_t('a4')]);
    expect(q.remainingCount, 0);
  });

  test('a streak goes on until a whole day passed without music', () async {
    final now = DateTime(2026, 12, 29, 8);
    for (final daysAgo in [1, 2, 3, 5]) {
      final id = await library.startListen(_t('a'));
      await (db.update(db.history)..where((h) => h.id.equals(id))).write(
        HistoryCompanion(
          startedAt: Value(now.subtract(Duration(days: daysAgo)).millisecondsSinceEpoch),
          msPlayed: const Value(60000),
        ),
      );
    }
    final insights = InsightsService(db, library);
    expect((await insights.compute(InsightsPeriod.values.first, now: now)).streakDays, 3);
    expect((await insights.compute(InsightsPeriod.values.first, now: now.add(const Duration(days: 1)))).streakDays, 0);
  });

  group('two devices made the same row', () {
    test('a search is still remembered', () async {
      for (final id in ['1', '2']) {
        await db.into(db.searchHistory).insert(SearchHistoryRow(id: id, kind: 'query', value: 'x', label: 'x', at: int.parse(id), hlc: '', deleted: false, updatedBy: 'd'));
      }
      await library.addSearch('query', 'x', 'x');
      expect((await library.watchSearchHistory().first).first.at, greaterThan(2));
    });

    test('a saved YouTube playlist is still found', () async {
      final p = PlaylistRepository(db, writer, library);
      await p.create('one', sourceRef: 'ytpl:x');
      await p.create('two', sourceRef: 'ytpl:x');
      expect(await p.playlistBySource('ytpl:x'), isNotNull);
    });
  });

  group('a YouTube playlist', () {
    Map<String, Object?> page(int from, int n, {String? more, bool first = false}) => {
      if (first) 'header': <String, Object?>{},
      if (first) 'contents': _shelf(from, n, more) else 'continuationContents': _shelf(from, n, more),
    };
    YouTubeMusic yt(List<Map<String, Object?>?> pages) {
      var i = 0;
      final c = MockClient((q) async {
        if (!q.url.path.endsWith('/browse')) return http.Response('', 404);
        final p = pages[i < pages.length ? i++ : pages.length - 1];
        return p == null ? http.Response('', 403) : http.Response(jsonEncode(p), 200);
      });
      return YouTubeMusic(InnerTube(httpClient: c, visitorData: 'v'));
    }

    test('comes whole, not only its first page', () async {
      final seen = await yt([page(0, 3, more: 'c1', first: true), page(3, 3, more: 'c2'), page(6, 1)]).wholePlaylist('PL1').toList();
      expect(seen.map((p) => p.tracks.length), [3, 6, 7], reason: 'the first page shows at once');
      expect(seen.last.tracks.map((t) => t.id).toSet(), hasLength(7));
    });

    test('keeps what came when a later page fails, or repeats itself', () async {
      expect((await yt([page(0, 3, more: 'c1', first: true), null]).wholePlaylist('PL1').last).tracks, hasLength(3));
      expect((await yt([page(0, 3, more: 'c1', first: true), page(0, 3, more: 'c1')]).wholePlaylist('PL1').last).tracks, hasLength(3));
    });
  });

  test('an empty search answer is not remembered', () async {
    var n = 0;
    final c = MockClient((q) async {
      if (q.url.path.endsWith('/search')) n++;
      return http.Response('{}', 200);
    });
    final yt = YouTubeMusic(InnerTube(httpClient: c, visitorData: 'v'));
    await yt.search('x');
    await yt.search('x');
    expect(n, 2);
  });

  group('Home', () {
    test('that could not be refreshed asks again soon', () async {
      final cache = CacheRepository(db);
      final feed = HomeFeed(quickPicks: [_t('a')]);
      await cache.putPage('home_feed_v1', jsonEncode(feed.toJson()), Duration.zero);
      final home = HomeService(_Offline(), cache);
      expect((await home.refresh('US')).quickPicks, hasLength(1));
      expect(await home.isStale(), isTrue);
    });
  });

  group('downloads', () {
    DownloadManager manager({http.Client? client, PlaybackResolver? links}) => DownloadManager(
      db: db,
      library: library,
      settings: settings,
      resolver: links ?? _NoLinks(),
      lyrics: _NoLyrics(),
      dir: dir,
      client: client,
      stall: const Duration(milliseconds: 200),
    );
    Future<void> row(String id, String state, {int retries = 0, String? error}) =>
        db.into(db.downloads).insert(DownloadsCompanion.insert(trackId: id, state: state, quality: const Value('high'), createdAt: 1, updatedAt: 1, retries: Value(retries), errorCode: Value(error)));
    Future<DownloadRow> get(String id) => (db.select(db.downloads)..where((d) => d.trackId.equals(id))).getSingle();

    test('that waited for another try when the app closed go on at the next start', () async {
      await row('yt:retry', 'paused', retries: 1, error: 'network');
      await row('yt:mine', 'paused');
      await manager().init();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect((await get('yt:retry')).state, isNot('paused'));
      expect((await get('yt:mine')).state, 'paused');
    });

    test('Pause all also holds back the ones that wait for another try', () async {
      await row('yt:retry', 'paused', retries: 1, error: 'network');
      await manager().pauseAll();
      final d = await get('yt:retry');
      expect((d.state, d.retries, d.errorCode), ('paused', 0, null));
    });

    test('that stop getting bytes are tried again instead of hanging for ever', () async {
      final never = StreamController<List<int>>();
      final c = MockClient.streaming((q, _) async => http.StreamedResponse(q.url.host == 'v.example' ? never.stream : const Stream.empty(), q.url.host == 'v.example' ? 206 : 404));
      final m = manager(client: c, links: _OneLink());
      await m.enqueue([_t('a')]);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      final d = await get('yt:a');
      expect((d.state, d.retries), ('paused', 1));
      m.close();
      await never.close();
    });
  });

  group('mobile data', () {
    test('is told by the names of the networks that are up', () {
      expect(onlyMobileData(['pdp_ip0', 'pdp_ip1']), isTrue);
      expect(onlyMobileData(['rmnet_data2', 'lo']), isTrue);
      expect(onlyMobileData(['ccmni0', 'tun0']), isTrue);
      expect(onlyMobileData(['en0', 'pdp_ip0']), isFalse, reason: 'iPhone on Wi-Fi');
      expect(onlyMobileData(['wlan0', 'rmnet0']), isFalse);
      expect(onlyMobileData(['eth0']), isFalse);
      expect(onlyMobileData(['who_knows0']), isFalse, reason: 'not sure: play as before');
      expect(onlyMobileData([]), isFalse);
    });

    test('uses its own quality', () async {
      final links = _OneLink();
      await settings.set(Settings.streamQualityMobile, 'low');
      var mobile = true;
      final s = StreamService(db: db, cache: CacheRepository(db), resolver: links, settings: settings, cacheDir: dir, onMobileData: () async => mobile);
      await s.start();
      await s.warm(_t('a'));
      mobile = false;
      await s.warm(_t('b'));
      expect(links.asked, [StreamQuality.low, StreamQuality.high]);
      await s.proxy.stop();
    });
  });

  test('sync that starts without internet keeps your changes and signs in later', () async {
    final store = _Secrets();
    String part(Map<String, Object?> m) => base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    final old = '${part({'alg': 'HS256', 'typ': 'JWT'})}.${part({'sub': 'u', 'exp': 1000})}.c2ln';
    store.all.addAll({
      'sb_url': 'http://127.0.0.1:9',
      'sb_key': 'k',
      'sb_session': jsonEncode({
        'access_token': old,
        'refresh_token': 'r',
        'token_type': 'bearer',
        'expires_in': 1,
        'expires_at': 1000,
        'user': {'id': 'u', 'aud': 'a', 'app_metadata': <String, Object?>{}, 'user_metadata': <String, Object?>{}, 'created_at': '2026-01-01T00:00:00Z'},
      }),
    });
    final sync = SyncEngine(db: db, writer: writer, store: store, deviceId: 'd');
    final started = sync.start();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await library.setLiked(_t('a'), true);
    expect(await db.select(db.outbox).get(), isNotEmpty, reason: 'liked before the answer came');
    await started;
    expect(sync.status.phase, SyncPhase.offline, reason: 'not "Sign in again"');
    expect(store.all['sb_session'], isNotNull);
    await sync.signOut();
  }, timeout: const Timeout(Duration(minutes: 1)));
}

Map<String, Object?> _shelf(int from, int n, String? more) => {
  'musicPlaylistShelfRenderer': {
    'contents': [
      for (var i = from; i < from + n; i++)
        {
          'musicResponsiveListItemRenderer': {
            'playlistItemData': {'videoId': 'video${'$i'.padLeft(6, '0')}'},
            'flexColumns': [
              {
                'musicResponsiveListItemFlexColumnRenderer': {
                  'text': {
                    'runs': [
                      {
                        'text': 'Song $i',
                        'navigationEndpoint': {
                          'watchEndpoint': {'videoId': 'video${'$i'.padLeft(6, '0')}'},
                        },
                      },
                    ],
                  },
                },
              },
            ],
          },
        },
      if (more != null)
        {
          'continuationItemRenderer': {
            'continuationEndpoint': {
              'continuationCommand': {'token': more},
            },
          },
        },
    ],
  },
};

class _Offline implements YouTubeMusic {
  @override
  Object? noSuchMethod(Invocation i) => switch (i.memberName) {
    #home => Future<List<Shelf>>.error(const OfflineFailure()),
    #chart => Future<ChartResult>.error(const OfflineFailure()),
    #newReleases => Future<List<AlbumRef>>.error(const OfflineFailure()),
    _ => super.noSuchMethod(i),
  };
}

class _NoLyrics implements LyricsService {
  @override
  Object? noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _NoLinks implements PlaybackResolver {
  @override
  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high, int? preferItag}) => Completer<ResolvedStream>().future;
  @override
  Object? noSuchMethod(Invocation i) => null;
}

class _OneLink implements PlaybackResolver {
  final asked = <StreamQuality>[];
  @override
  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high, int? preferItag}) async {
    asked.add(quality);
    return ResolvedStream(
      url: 'https://v.example/x?id=$videoId',
      client: 'T',
      itag: 251,
      mimeType: 'audio/webm',
      bitrate: 1,
      contentLength: 1000,
      expiresAt: DateTime.now().add(const Duration(hours: 5)),
      userAgent: 't',
    );
  }

  @override
  Object? noSuchMethod(Invocation i) => null;
}

class _Secrets implements SecureStore {
  final all = <String, String>{};
  @override
  Future<String?> read(String key) async => all[key];
  @override
  Future<void> write(String key, String? value) async => value == null ? all.remove(key) : all[key] = value;
  @override
  Object? noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
