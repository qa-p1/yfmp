@Tags(['mpv'])
@Timeout(Duration(minutes: 3))
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart' show MediaKit;
import 'package:yfmp/core/errors/app_failure.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/cache_repository.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/data/repositories/settings_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/audio/playback_controller.dart';
import 'package:yfmp/engine/audio/queue.dart';
import 'package:yfmp/engine/audio/stream_service.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/youtube/playback_resolver.dart';
import 'package:yfmp/engine/youtube/youtube_music.dart';

/// The whole way of a song, from the button to the sound: queue, link, download, the real libmpv. Only YouTube is played by a small
/// server here, as slow as the real one. Needs YFMP_AUDIO_OUT=null where there is no sound card.
class _Net {
  late HttpServer server;
  final asked = <String>[];
  int bytesPerSecond = 600 * 1024;

  /// No internet: every connection breaks, also the ones that are open.
  bool gone = false;

  /// So many of the next links are refused, from their first byte.
  int badLinks = 0;
  Duration latency = const Duration(milliseconds: 120);

  /// Song n is 60 + n seconds long, so its length tells which one really plays.
  static int seconds(String id) => 60 + int.parse(id.substring(1));
  static Uint8List body(String id) => wav(seconds(id));

  static final _made = <int, Uint8List>{};
  static Uint8List wav(int seconds) => _made[seconds] ??= () {
    const rate = 24000;
    final n = rate * 2 * seconds, b = ByteData(44 + n);
    void s(int at, String t) => [for (var i = 0; i < 4; i++) b.setUint8(at + i, t.codeUnitAt(i))];
    s(0, 'RIFF');
    b.setUint32(4, 36 + n, Endian.little);
    s(8, 'WAVE');
    s(12, 'fmt ');
    b
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, 1, Endian.little)
      ..setUint32(24, rate, Endian.little)
      ..setUint32(28, rate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little);
    s(36, 'data');
    b.setUint32(40, n, Endian.little);
    return b.buffer.asUint8List();
  }();

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((q) async {
      try {
        final id = q.uri.queryParameters['id']!, all = body(id);
        final r = q.uri.queryParameters['range']!.split('-').map(int.parse).toList();
        asked.add(id);
        if (int.parse(q.uri.queryParameters['link'] ?? '99') <= badLinks) {
          q.response.statusCode = 403;
          return await q.response.close();
        }
        await Future<void>.delayed(latency);
        if (gone) return (await q.response.detachSocket(writeHeaders: false)).destroy();
        final end = min(r[1], all.length - 1);
        q.response.contentLength = end - r[0] + 1;
        const piece = 32 * 1024;
        for (var p = r[0]; p <= end; p += piece) {
          q.response.add(Uint8List.sublistView(all, p, min(p + piece, end + 1)));
          await q.response.flush();
          if (gone) return (await q.response.detachSocket(writeHeaders: false)).destroy();
          await Future<void>.delayed(Duration(microseconds: piece * 1000000 ~/ bytesPerSecond));
        }
        await q.response.close();
      } on Object {
        // Hung up.
      }
    });
  }
}

class _Resolver implements PlaybackResolver {
  _Resolver(this.net);
  final _Net net;
  final dice = Random(5);
  final fails = <String, Object>{};
  int asked = 0;

  @override
  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high, int? preferItag}) async {
    asked++;
    await Future<void>.delayed(Duration(milliseconds: 250 + dice.nextInt(900)));
    if (net.gone) throw const OfflineFailure('test');
    if (fails[videoId] case final e?) throw e;
    return ResolvedStream(
      url: 'http://127.0.0.1:${net.server.port}/v?id=$videoId&link=$asked',
      client: 'TEST',
      itag: 251,
      mimeType: 'audio/wav',
      bitrate: 160000,
      contentLength: _Net.body(videoId).length,
      expiresAt: DateTime.now().add(const Duration(hours: 5)),
      userAgent: 'test',
    );
  }

  @override
  Object? noSuchMethod(Invocation i) => null;
}

class _Yt implements YouTubeMusic {
  @override
  Future<List<Track>> radio(String videoId, {String? playlistId}) async => const [];
  @override
  Object? noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Track _t(int n) => Track(id: 'yt:s$n', title: 'Song $n', durationMs: _Net.seconds('s$n') * 1000, artists: const [ArtistRef('X')]);

void main() {
  late AppDatabase db;
  late Directory dir;
  late _Net net;
  late _Resolver resolver;
  late StreamService streams;
  late SettingsRepository settings;
  late PlaybackController p;
  late List<AppFailure> told;

  setUpAll(MediaKit.ensureInitialized);
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('yfmp_use');
    net = _Net();
    await net.start();
    resolver = _Resolver(net);
    final writer = SyncWriter(db, 'test');
    settings = SettingsRepository(db, writer);
    await settings.load();
    streams = StreamService(db: db, cache: CacheRepository(db), resolver: resolver, settings: settings, cacheDir: dir);
    await streams.start();
    p = PlaybackController(locator: streams, library: LibraryRepository(db, writer), settings: settings, yt: _Yt(), db: db);
    await p.init();
    told = [];
    p.errors.listen(told.add);
  });
  tearDown(() async {
    await p.dispose();
    await streams.proxy.stop();
    await net.server.close(force: true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    await db.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  const list = QueueContext(type: 'playlist', id: 'l', title: 'l');

  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

  /// The song that should be on is really heard, and goes on.
  Future<void> plays(String why, {int within = 6000}) async {
    final want = p.queue.current!.id, from = DateTime.now();
    String now() => 'should play $want; shows ${p.state.track?.id}, ${p.state.duration}, at ${p.position.position}, playing ${p.state.playing}, loading ${p.state.buffering}, told $told';
    bool right() => p.state.track?.id == want && p.state.duration.inSeconds == _Net.seconds(want.substring(3)) && p.state.playing;
    Duration? first;
    while (true) {
      final here = p.position.position;
      if (!right() || (first != null && here < first)) first = null;
      if (right() && here > Duration.zero) first ??= here;
      if (first != null && here - first > const Duration(milliseconds: 300)) break;
      if (DateTime.now().difference(from).inMilliseconds > within) fail('$why: ${now()}');
      await wait(30);
    }
    final at = p.position.position;
    await wait(1200);
    if (!right() || p.position.position - at < const Duration(milliseconds: 600)) fail('$why, and then stood still at $at: ${now()}');
    if (p.queue.current!.id != want) fail('$why: went on to ${p.queue.current!.id} by itself');
  }

  for (final fade in [0, 6]) {
    group('crossfade $fade', () {
      setUp(() => settings.set(Settings.crossfadeSec, fade));

      test('Next pressed 25 times as fast as a thumb can', () async {
        await p.playContext(list, [for (var i = 0; i < 40; i++) _t(i)]);
        await plays('the first song');
        for (var i = 0; i < 25; i++) {
          unawaited(p.next());
          await wait(110);
        }
        expect(p.queue.current!.id, 'yt:s25');
        await plays('after 25 skips', within: 5000);
      });

      test('Next all at once', () async {
        await p.playContext(list, [for (var i = 0; i < 40; i++) _t(i)]);
        for (var i = 0; i < 20; i++) {
          unawaited(p.next());
        }
        await plays('after 20 skips at once', within: 5000);
      });

      test('a restless listener', () async {
        final dice = Random(fade + 3);
        await p.playContext(list, [for (var i = 0; i < 60; i++) _t(i)]);
        for (var round = 0; round < 9; round++) {
          for (var i = dice.nextInt(7) + 1; i > 0; i--) {
            switch (dice.nextInt(10)) {
              case 0:
                unawaited(p.previous());
              case 1:
                unawaited(p.toggle());
              case 2:
                unawaited(p.seek(Duration(seconds: dice.nextInt(50))));
              case 3 when p.queue.upcoming.length > 5:
                unawaited(p.skipTo(p.queue.upcoming[dice.nextInt(5)]));
              default:
                unawaited(p.next());
            }
            await wait(dice.nextInt(700));
          }
          if (!p.state.playing) unawaited(p.play());
          await plays('round $round', within: 7000);
        }
        expect(told, isEmpty);
      });
    });
  }

  test('a song from Search whose first links are refused plays all the same', () async {
    net.badLinks = 3;
    await p.startRadio(_t(4));
    await plays('one tap', within: 9000);
    expect(p.queue.current!.id, 'yt:s4');
    expect(told, isEmpty);
    expect(resolver.asked, 4);
  });

  test('skipping over songs whose link fails goes on to one that plays', () async {
    for (var i = 1; i < 6; i++) {
      resolver.fails['s$i'] = TimeoutException('slow');
    }
    await p.playContext(list, [for (var i = 0; i < 10; i++) _t(i)]);
    for (var i = 0; i < 6; i++) {
      unawaited(p.next());
      await wait(150);
    }
    await plays('after the broken ones');
  });

  group('whatever stops the music, it comes back:', () {
    test('a call', () async {
      var free = true;
      p.takeSound = () async => free;
      await p.playContext(list, [_t(0), _t(1)]);
      await plays('before');
      free = false;
      await p.interrupted();
      expect(p.state.playing, isFalse);
      final at = p.position.position;
      expect(await p.interruptionOver(), isFalse);
      await wait(1500);
      expect(p.position.position - at, lessThan(const Duration(milliseconds: 400)));
      free = true;
      expect(await p.interruptionOver(), isTrue);
      await plays('after the call');
    });

    for (final phone in [false, true]) {
      for (final fade in [0, 6]) {
        test('no sound to be had, ${phone ? 'on a phone' : 'on a computer'}, crossfade $fade: no song is lost', () async {
          await settings.set(Settings.crossfadeSec, fade);
          if (phone) p.takeSound = () async => true;
          final d = p.deckNow;
          Future<void> sound(bool on) async {
            await d.setProperty('audio-device', on ? 'auto' : 'alsa/nothing_there');
            await d.setProperty('ao', on ? 'null' : 'alsa');
          }

          await p.playContext(list, [for (var i = 0; i < 20; i++) _t(i)]);
          await plays('before');
          await sound(false);
          unawaited(p.next());
          await wait(5000);
          expect(p.queue.current!.id, 'yt:s1');
          expect(p.state.playing, isFalse);
          expect(told, [isA<NoSoundFailure>()], reason: 'said once');
          await sound(true);
          // What SoundFocus does on a phone, every two seconds.
          if (phone) expect(await p.interruptionOver(), isTrue);
          await plays('after the sound is back', within: 12000);
          expect(p.queue.current!.id, 'yt:s1');
        });
      }
    }

    // mpv does this without a sound output, sometimes, when the next song is ready.
    test('the player moves on before a song of unknown length was heard', () async {
      net.latency = const Duration(milliseconds: 3000);
      unawaited(
        p.playContext(list, [
          for (var i = 0; i < 20; i++) Track(id: 'yt:s$i', title: 'Song $i', artists: const [ArtistRef('X')]),
        ]),
      );
      final d = p.deckNow, from = DateTime.now();
      while (d.nextTrackId != 'yt:s1' || d.player.state.playlist.medias.length < 2) {
        if (DateTime.now().difference(from).inSeconds > 9) fail('no next song was prepared');
        await wait(20);
      }
      expect(p.position.position, Duration.zero);
      await d.player.next();
      await wait(100);
      net.latency = const Duration(milliseconds: 60);
      await plays('the same song', within: 15000);
      expect(p.queue.current!.id, 'yt:s0');
    });

    test('a call while the next song loads', () async {
      await p.playContext(list, [_t(0), _t(1)]);
      await plays('before');
      unawaited(p.next());
      await wait(60);
      await p.interrupted();
      await wait(2500);
      expect(p.state.playing, isFalse);
      expect(p.position.position, lessThan(const Duration(milliseconds: 300)));
      await p.interruptionOver();
      await plays('after the call');
    });

    test('a call in a crossfade', () async {
      await settings.set(Settings.crossfadeSec, 6);
      await p.playContext(list, [_t(0), _t(1), _t(2)]);
      await plays('before');
      await p.seek(const Duration(seconds: 55));
      while (p.queue.current!.id != 'yt:s1') {
        await wait(50);
      }
      await wait(700);
      await p.interrupted();
      await wait(1000);
      await p.interruptionOver();
      await plays('after the call');
    });

    test('but not when it was paused before the call', () async {
      await p.playContext(list, [_t(0)]);
      await plays('before');
      await p.pause();
      await p.interrupted();
      expect(await p.interruptionOver(), isFalse);
      await wait(6000);
      expect(p.state.playing, isFalse);
    });

    test('the system stops the player and tells nobody', () async {
      await p.playContext(list, [_t(0), _t(1)]);
      await plays('before');
      await p.deckNow.player.pause();
      await wait(1000);
      await plays('by itself', within: 9000);
    });

    test('the player loses the song', () async {
      await p.playContext(list, [_t(0), _t(1)]);
      await plays('before');
      await p.deckNow.player.stop();
      await wait(500);
      await plays('by itself', within: 16000);
    });

    test('no internet for a while in the middle of a song', () async {
      net.bytesPerSecond = 100 * 1024;
      await p.playContext(list, [_t(20), _t(21)]);
      await plays('before', within: 15000);
      net.gone = true;
      await wait(9000);
      net.gone = false;
      net.bytesPerSecond = 600 * 1024;
      await plays('after it', within: 40000);
    });

    test('no internet when the next song should begin', () async {
      await p.playContext(list, [for (var i = 0; i < 8; i++) _t(i)]);
      await plays('before');
      net.gone = true;
      unawaited(p.skipTo(p.queue.upcoming[4]));
      await wait(5000);
      expect(p.state.error, isA<OfflineFailure>());
      net.gone = false;
      await plays('after it', within: 14000);
      expect(told.length, 1, reason: 'said once');
    });

    test('songs YouTube does not give are passed by', () async {
      resolver.fails['s1'] = const UnplayableFailure('no');
      resolver.fails['s2'] = const YoutubeChangedFailure('no');
      await p.playContext(list, [for (var i = 0; i < 5; i++) _t(i)]);
      unawaited(p.next());
      for (var i = 0; i < 80 && p.queue.current!.id != 'yt:s3'; i++) {
        await wait(100);
      }
      await plays('the one after them');
    });
  });

  group('buttons while a song loads', () {
    test('pause means pause', () async {
      await p.playContext(list, [_t(0), _t(1)]);
      await plays('before');
      unawaited(p.next());
      await wait(50);
      await p.pause();
      await wait(3000);
      expect(p.state.playing, isFalse);
      expect(p.position.position, lessThan(const Duration(milliseconds: 300)));
      await p.play();
      await plays('then play');
    });

    test('a jump counts', () async {
      await p.playContext(list, [_t(0), _t(1)]);
      await plays('before');
      unawaited(p.next());
      await wait(50);
      await p.seek(const Duration(seconds: 30));
      await plays('after the jump');
      expect(p.position.position, greaterThan(const Duration(seconds: 29)));
    });
  });
}
