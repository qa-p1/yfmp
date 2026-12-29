import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yfmp/engine/youtube/playback_resolver.dart';
import 'package:yfmp/engine/youtube/transport.dart';

/// A fake YouTube: `player` answers OK with one Opus format; byte probes
/// take [probeDelay]; the web page counts how often it was fetched.
class _FakeYouTube {
  _FakeYouTube({this.probeDelay = const Duration(milliseconds: 400), this.pageDelay = Duration.zero});
  final Duration probeDelay;
  final Duration pageDelay;
  int pageGets = 0;
  int probes = 0;
  final players = <String>[];
  bool rejectProbes = false;

  late final client = MockClient((req) async {
    if (req.url.host == 'music.youtube.com' && req.method == 'GET') {
      pageGets++;
      await Future<void>.delayed(pageDelay);
      return http.Response('<script>ytcfg.set({"VISITOR_DATA":"vd1","INNERTUBE_API_KEY":"k"})</script>', 200);
    }
    if (req.url.path.endsWith('/player')) {
      final body = jsonDecode(req.body) as Map<String, Object?>;
      final client = ((body['context']! as Map)['client']! as Map)['clientName']! as String;
      players.add(client);
      final id = body['videoId'];
      return http.Response(
        jsonEncode({
          'playabilityStatus': {'status': 'OK'},
          'streamingData': {
            'adaptiveFormats': [
              {
                'itag': 140,
                'mimeType': 'audio/mp4; codecs="mp4a.40.2"',
                'bitrate': 130000,
                'audioQuality': 'AUDIO_QUALITY_MEDIUM',
                'url': 'https://v.example/videoplayback?id=$id&itag=140&expire=9999999999',
                'contentLength': '5000000',
              },
              {
                'itag': 251,
                'mimeType': 'audio/webm; codecs="opus"',
                'bitrate': 150000,
                'audioQuality': 'AUDIO_QUALITY_MEDIUM',
                'url': 'https://v.example/videoplayback?id=$id&itag=251&expire=9999999999',
                'contentLength': '5000000',
              },
            ],
          },
          'videoDetails': {'lengthSeconds': '200'},
        }),
        200,
      );
    }
    if (req.url.host == 'v.example') {
      probes++;
      await Future<void>.delayed(probeDelay);
      return http.Response(rejectProbes ? '' : 'ab', rejectProbes ? 403 : 206);
    }
    return http.Response('', 404);
  });
}

void main() {
  test('a play never waits for the web page once visitor data is known', () async {
    final yt = _FakeYouTube(probeDelay: Duration.zero, pageDelay: const Duration(seconds: 2));
    final it = InnerTube(httpClient: yt.client, visitorData: 'known');
    final r = PlaybackResolver(it, httpClient: yt.client);
    final sw = Stopwatch()..start();
    await r.resolve('a');
    expect(sw.elapsed, lessThan(const Duration(seconds: 1)));
    expect(yt.pageGets, 1, reason: 'still fetched, in the background');
  });

  test('first launch still bootstraps before the first play', () async {
    final yt = _FakeYouTube();
    final it = InnerTube(httpClient: yt.client);
    await PlaybackResolver(it, httpClient: yt.client).resolve('a');
    expect(yt.pageGets, 1);
    expect(it.visitorData, 'vd1');
  });

  test('a client verified recently skips the blocking probe', () async {
    final yt = _FakeYouTube();
    final it = InnerTube(httpClient: yt.client, visitorData: 'known');
    final r = PlaybackResolver(it, httpClient: yt.client);
    final sw = Stopwatch()..start();
    await r.resolve('a');
    final cold = sw.elapsed;
    expect(cold, greaterThanOrEqualTo(const Duration(milliseconds: 400)));
    expect(r.isTrusted('VISIONOS'), isTrue);
    sw.reset();
    final s = await r.resolve('b');
    expect(sw.elapsed, lessThan(const Duration(milliseconds: 200)));
    expect(s.client, 'VISIONOS');
  });

  test('a background probe that fails takes the trust away', () async {
    final yt = _FakeYouTube(probeDelay: const Duration(milliseconds: 50));
    final it = InnerTube(httpClient: yt.client, visitorData: 'known');
    final r = PlaybackResolver(it, httpClient: yt.client);
    await r.resolve('a');
    yt.rejectProbes = true;
    await r.resolve('b');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    // Its next link is probed again first. Refused from the first byte is
    // the link's fault though, so the client doesn't go last for it.
    expect(r.isTrusted('VISIONOS'), isFalse);
    expect(r.isDemoted('VISIONOS'), isFalse);
  });

  test('a re-resolve after a rejection keeps the same format', () async {
    final yt = _FakeYouTube(probeDelay: Duration.zero);
    final it = InnerTube(httpClient: yt.client, visitorData: 'known');
    final r = PlaybackResolver(it, httpClient: yt.client);
    expect((await r.resolve('a')).itag, 251);
    expect((await r.resolve('a', preferItag: 140)).itag, 140);
  });
}
