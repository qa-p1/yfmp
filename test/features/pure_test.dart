import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/features/common/credits.dart';
import 'package:yfmp/features/common/m3u.dart';
import 'package:yfmp/features/detail/artist_screen.dart';
import 'package:yfmp/features/detail/detail_common.dart';
import 'package:yfmp/features/shell/shortcuts.dart';

Track tr(String title, {String artist = 'Ar', String? album, int? ms, String? id}) =>
    Track(id: id ?? 'yt:${title.padRight(11, 'x').substring(0, 11)}', title: title, artists: [ArtistRef(artist)], albumTitle: album, durationMs: ms);

void main() {
  group('trackView', () {
    final list = [tr('Bravo', artist: 'Zed', ms: 300), tr('alpha', artist: 'Yan', album: 'Hits', ms: 100), tr('Charlie', artist: 'Xu', ms: 200)];

    test('custom order keeps the list, find filters by title/artist/album', () {
      expect(trackView(list), [0, 1, 2]);
      expect(trackView(list, query: 'hit'), [1]);
      expect(trackView(list, query: 'XU'), [2]);
      expect(trackView(list, query: 'nothing'), isEmpty);
    });

    test('sorts are case-insensitive and return indices', () {
      expect(trackView(list, sort: TrackSort.title), [1, 0, 2]);
      expect(trackView(list, sort: TrackSort.artist), [2, 1, 0]);
      expect(trackView(list, sort: TrackSort.length), [1, 2, 0]);
      expect(trackView(list, sort: TrackSort.added, addedAt: [5, 9, 1]), [1, 0, 2]);
    });
  });

  test('latestRelease picks the newest year, first on ties', () {
    const a = AlbumRef(id: 'a', title: 'A', year: 2019);
    const b = AlbumRef(id: 'b', title: 'B', year: 2023);
    const c = AlbumRef(id: 'c', title: 'C', year: 2023);
    const d = AlbumRef(id: 'd', title: 'D');
    expect(latestRelease([a, b, c, d])!.id, 'b');
    expect(latestRelease([d]), isNull);
    expect(latestRelease([]), isNull);
  });

  group('credits', () {
    test('album hidden when it repeats the title', () {
      expect(sameName(' Song ', 'song'), isTrue);
      expect(albumCredit(tr('Song', album: 'Song')), isNull);
      expect(albumCredit(tr('Song', album: 'Record')), 'Record');
      expect(albumCredit(tr('Song', album: 'Record'), hideAlbum: true), isNull);
      expect(albumCredit(tr('Song')), isNull);
    });
  });

  group('M3U', () {
    test('writes EXTINF lines, local files and song pages', () {
      final text = buildM3u('Mix\nOne', [
        tr('First', artist: 'A', ms: 61400, id: 'yt:dQw4w9WgXcQ'),
        const Track(id: 'local:1', title: 'Second', localPath: '/m/2.mp3'),
      ]);
      expect(text, '#EXTM3U\n#PLAYLIST:Mix One\n#EXTINF:61,A - First\nhttps://music.youtube.com/watch?v=dQw4w9WgXcQ\n#EXTINF:-1,Second\n/m/2.mp3\n');
    });

    test('downloaded files win over the song page', () {
      final text = buildM3u('x', [tr('First', id: 'yt:dQw4w9WgXcQ')], files: {'yt:dQw4w9WgXcQ': '/d/f.m4a'});
      expect(text, contains('/d/f.m4a'));
      expect(text, isNot(contains('music.youtube.com')));
    });

    test('file names are safe', () {
      expect(m3uFileName('Road: trip/2024?'), 'Road trip2024.m3u8');
      expect(m3uFileName('***'), 'playlist.m3u8');
    });
  });

  group('quickFindScore', () {
    test('exact > prefix > word prefix > substring > fuzzy > miss', () {
      final exact = quickFindScore('home', 'Home');
      final prefix = quickFindScore('hom', 'Home');
      final word = quickFindScore('set', 'Open settings');
      final sub = quickFindScore('tting', 'Open settings');
      final fuzzy = quickFindScore('ostg', 'Open settings');
      expect(exact, greaterThan(prefix));
      expect(prefix, greaterThan(word));
      expect(word, greaterThan(sub));
      expect(sub, greaterThan(fuzzy));
      expect(fuzzy, greaterThanOrEqualTo(0));
      expect(quickFindScore('zzz', 'Home'), -1);
    });
  });
}
