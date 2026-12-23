import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/audio/stream_proxy.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/youtube/clients.dart';
import 'package:yfmp/engine/youtube/playback_resolver.dart';

/// Fake googlevideo: serves [body] honouring `&range=a-b`. URLs whose
/// `id` is in [dieAfter] answer 403 for any range starting at or past that
/// byte (PO-token enforcement after the first chunk).
class _FakeVideo {
  _FakeVideo(this.body);
  final Uint8List body;
  final dieAfter = <String, int>{};
  final requests = <String>[];
  bool slow = false;
  late HttpServer server;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final id = req.uri.queryParameters['id']!;
      final range = req.uri.queryParameters['range']!.split('-').map(int.parse).toList();
      requests.add('$id ${range[0]}');
      final limit = dieAfter[id];
      if (limit != null && range[0] >= limit) {
        req.response.statusCode = 403;
        await req.response.close();
        return;
      }
      final end = range[1].clamp(0, body.length - 1);
      req.response.contentLength = end - range[0] + 1;
      try {
        for (var p = range[0]; p <= end; p += 64 * 1024) {
          req.response.add(body.sublist(p, (p + 64 * 1024).clamp(0, end + 1)));
          if (slow) {
            await req.response.flush();
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        }
        await req.response.close();
      } on Object {
        // Client gone.
      }
    });
  }

  String url(String id) => 'http://127.0.0.1:${server.port}/videoplayback?id=$id&expire=9999999999';
}

ResolvedStream _stream(String url, String client, int len) => ResolvedStream(
  url: url,
  client: client,
  itag: 251,
  mimeType: 'audio/webm; codecs="opus"',
  bitrate: 160000,
  contentLength: len,
  expiresAt: DateTime.now().add(const Duration(hours: 6)),
  userAgent: 'test',
);

void main() {
  group('selectAudioFormat', () {
    test('skips formats that only carry a signature cipher', () {
      final player = <String, Object?>{
        'streamingData': {
          'adaptiveFormats': [
            {'itag': 251, 'mimeType': 'audio/webm; codecs="opus"', 'bitrate': 160000, 'audioQuality': 'AUDIO_QUALITY_MEDIUM', 'signatureCipher': 's=abc&url=x'},
            {'itag': 140, 'mimeType': 'audio/mp4; codecs="mp4a.40.2"', 'bitrate': 130000, 'audioQuality': 'AUDIO_QUALITY_MEDIUM', 'url': 'https://example/140'},
          ],
        },
      };
      expect(selectAudioFormat(player, StreamQuality.high)?['itag'], 140);
    });

    test('returns null when every audio format is ciphered', () {
      final player = <String, Object?>{
        'streamingData': {
          'adaptiveFormats': [
            {'itag': 251, 'mimeType': 'audio/webm; codecs="opus"', 'signatureCipher': 's=abc&url=x'},
          ],
        },
      };
      expect(selectAudioFormat(player, StreamQuality.high), isNull);
    });
  });

  group('YtClients', () {
    test('VISIONOS is tried first by default', () {
      expect(YtClients.defaults.playerClients.first.name, 'VISIONOS');
    });

    test('ignores schema 1 remote config (old IOS/ANDROID order)', () {
      const doc = '{"schema":1,"clients":{},"playerClientsOrder":["IOS","ANDROID"]}';
      expect(identical(YtClients.defaults.applyRemote(doc), YtClients.defaults), isTrue);
    });

    test('applies schema 2 order and rejects unknown clients', () {
      final ok = YtClients.defaults.applyRemote('{"schema":2,"clients":{"IOS":{"version":"22.1.0"}},"playerClientsOrder":["IOS","VISIONOS"]}');
      expect(ok.playerClients.map((c) => c.name), ['IOS', 'VISIONOS']);
      expect(ok.players['IOS']!.version, '22.1.0');
      final bad = YtClients.defaults.applyRemote('{"schema":2,"clients":{},"playerClientsOrder":["EVIL"]}');
      expect(bad.playerOrder, YtClients.defaults.playerOrder);
    });
  });

  group('StreamProxy', () {
    late _FakeVideo video;
    late Directory tmp;
    final body = Uint8List.fromList(List.generate(9 * 1024 * 1024 + 123, (i) => i % 251));

    setUp(() async {
      video = _FakeVideo(body);
      await video.start();
      tmp = await Directory.systemTemp.createTemp('yfmp_proxy');
    });

    tearDown(() async {
      await video.server.close(force: true);
      await tmp.delete(recursive: true);
    });

    test('switches to a fresh URL when the first one is rejected mid-song', () async {
      video.dieAfter['bad'] = 1024 * 1024;
      final rejectedClients = <String>[];
      String? storedPath;
      final proxy = StreamProxy(
        resolve: (id, {ResolvedStream? rejected}) async {
          if (rejected == null) return _stream(video.url('bad'), 'IOS', body.length);
          rejectedClients.add(rejected.client);
          return _stream(video.url('good'), 'VISIONOS', body.length);
        },
        cacheLookup: (_) async => null,
        cacheStored: (id, path, bytes) async => storedPath = path,
        cacheDir: tmp,
      );
      await proxy.start();
      final client = HttpClient();
      final res = await (await client.getUrl(proxy.urlFor('yt:abc'))).close();
      final got = BytesBuilder(copy: false);
      await res.forEach(got.add);
      expect(res.statusCode, 200);
      expect(got.length, body.length);
      expect(got.takeBytes(), body);
      expect(rejectedClients, ['IOS']);
      // The complete sequential read was teed into the stream cache.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(storedPath, isNotNull);
      expect(File(storedPath!).lengthSync(), body.length);
      client.close();
      await proxy.stop();
    });

    test('stops fetching upstream once the player hangs up', () async {
      video.slow = true;
      final proxy = StreamProxy(
        resolve: (id, {ResolvedStream? rejected}) async => _stream(video.url('ok'), 'VISIONOS', body.length),
        cacheLookup: (_) async => null,
        cacheStored: (_, _, _) async {},
        cacheDir: tmp,
      );
      await proxy.start();
      final sock = await Socket.connect(InternetAddress.loopbackIPv4, proxy.urlFor('yt:x').port);
      sock.write('GET ${proxy.urlFor('yt:x').path} HTTP/1.1\r\nHost: 127.0.0.1\r\n\r\n');
      // Read a little, then hang up like mpv does on a seek.
      final first = Completer<void>();
      final sub = sock.listen((_) {
        if (!first.isCompleted) first.complete();
      });
      await first.future;
      await sub.cancel();
      sock.destroy();
      await Future<void>.delayed(const Duration(milliseconds: 800));
      final before = video.requests.length;
      await Future<void>.delayed(const Duration(milliseconds: 800));
      // Ranges already in flight finish; nothing new starts.
      expect(video.requests.length, before);
      await proxy.stop();
    });
  });
}
