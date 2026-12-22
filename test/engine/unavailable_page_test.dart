import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yfmp/core/errors/app_failure.dart';
import 'package:yfmp/engine/youtube/transport.dart';
import 'package:yfmp/engine/youtube/youtube_music.dart';

void main() {
  // What YouTube Music really answers for an album blocked in your country:
  // status 200 and a page without a header or contents.
  YouTubeMusic blocked() => YouTubeMusic(
    InnerTube(
      httpClient: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'responseContext': <String, Object?>{},
            'trackingParams': 'x',
            'microformat': {
              'microformatDataRenderer': {'noindex': true},
            },
          }),
          200,
        ),
      ),
    ),
  );

  test('a blocked album says so instead of opening empty', () => expectLater(blocked().album('MPREb_x'), throwsA(isA<NotAvailableFailure>())));
  test('a blocked playlist says so', () => expectLater(blocked().playlist('PLx'), throwsA(isA<NotAvailableFailure>())));
  test('a blocked artist says so', () => expectLater(blocked().artist('UCx'), throwsA(isA<NotAvailableFailure>())));

  test('one empty answer is asked again', () async {
    var asked = 0;
    final yt = YouTubeMusic(
      InnerTube(
        httpClient: MockClient((r) async {
          if (!r.url.path.endsWith('/browse')) return http.Response('', 200);
          asked++;
          return http.Response(jsonEncode(asked == 1 ? <String, Object?>{} : {'contents': <String, Object?>{}}), 200);
        }),
      ),
    );
    await yt.album('MPREb_x');
    expect(asked, 2);
  });
}
