import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/core/utils/links.dart';
import 'package:yfmp/engine/update/update_checker.dart';

void main() {
  group('parseLink', () {
    test('song links from every YouTube host', () {
      for (final s in [
        'https://music.youtube.com/watch?v=dQw4w9WgXcQ&list=RDAMVM',
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        'https://m.youtube.com/watch?v=dQw4w9WgXcQ',
        'youtu.be/dQw4w9WgXcQ',
        'https://youtube.com/shorts/dQw4w9WgXcQ',
        'yfmp://song/dQw4w9WgXcQ',
      ]) {
        final l = parseLink(s);
        expect(l, isA<SongLink>(), reason: s);
        expect((l! as SongLink).videoId, 'dQw4w9WgXcQ');
      }
    });

    test('albums, playlists and artists', () {
      expect(parseLink('https://music.youtube.com/browse/MPREb_abc'), isA<AlbumLink>());
      expect((parseLink('https://music.youtube.com/playlist?list=PL123')! as PlaylistLink).playlistId, 'PL123');
      expect((parseLink('https://music.youtube.com/browse/VLPL9')! as PlaylistLink).playlistId, 'PL9');
      expect(parseLink('https://music.youtube.com/channel/UCxyz'), isA<ArtistLink>());
      expect(parseLink('yfmp://album/MPREb_x'), isA<AlbumLink>());
      expect(parseLink('yfmp://pair?code=1'), isA<PairLink>());
    });

    test('search text and other sites are not links', () {
      expect(parseLink('arijit singh'), isNull);
      expect(parseLink('https://example.com/watch?v=dQw4w9WgXcQ'), isNull);
      expect(parseLink('https://youtu.be/short'), isNull);
      expect(parseLink(''), isNull);
    });
  });

  group('compareVersions', () {
    test('orders by major, minor, patch', () {
      expect(compareVersions('1.2.3', '1.2.4'), lessThan(0));
      expect(compareVersions('v2.0.0', '1.9.9'), greaterThan(0));
      expect(compareVersions('1.0', '1.0.0'), 0);
    });

    test('pre-releases sort before the release', () {
      expect(compareVersions('1.0.0-beta.1', '1.0.0'), lessThan(0));
      expect(compareVersions('1.0.0', '1.0.0-beta.2'), greaterThan(0));
      expect(compareVersions('1.0.0-beta.1', '1.0.0-beta.2'), lessThan(0));
      expect(compareVersions('1.0.0-beta.2', '1.0.0-beta.10'), lessThan(0));
      expect(compareVersions('1.0.0-beta', '1.0.0-beta.1'), lessThan(0));
    });

    test('ignores the v prefix and build metadata', () {
      expect(compareVersions('v1.2.3', '1.2.3'), 0);
      expect(compareVersions('1.2.3+45', '1.2.3+46'), 0);
    });
  });

  group('releaseVersion', () {
    test('a beta build knows it is a beta, so the next beta counts as newer', () {
      final v = releaseVersion('0.3.0', tag: 'v0.3.0-beta.2');
      expect(v, '0.3.0-beta.2');
      expect(compareVersions('v0.3.0-beta.3', v), greaterThan(0));
      expect(compareVersions('v0.3.0-beta.2', v), 0);
    });

    test('a build without a release tag uses the app version', () {
      expect(releaseVersion('0.3.0', tag: ''), '0.3.0');
    });
  });
}
