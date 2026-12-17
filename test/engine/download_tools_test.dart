import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/downloads/download_tools.dart';
import 'package:yfmp/engine/models.dart';

void main() {
  group('exportPath', () {
    test('uses Artist/Album/NN Title.ext', () {
      const t = Track(id: 'a', title: 'Song', artists: [ArtistRef('Daft Punk')], albumTitle: 'Discovery', trackNo: 3);
      expect(exportPath(t, 'opus'), ['Daft Punk', 'Discovery', '03 Song.opus']);
    });

    test('prefixes the disc number when there is more than one disc', () {
      const t = Track(id: 'a', title: 'Song', artists: [ArtistRef('A')], albumTitle: 'B', trackNo: 7, discNo: 2);
      expect(exportPath(t, 'm4a').last, '2-07 Song.m4a');
    });

    test('songs without an album go under Singles and have no number', () {
      const t = Track(id: 'a', title: 'Song', artists: [ArtistRef('A')]);
      expect(exportPath(t, 'opus'), ['A', 'Singles', 'Song.opus']);
    });

    test('characters that break file systems are replaced', () {
      const t = Track(id: 'a', title: 'What? / Why: "now"*', artists: [ArtistRef('AC/DC')], albumTitle: 'Back.');
      final p = exportPath(t, 'opus');
      for (final part in p) {
        expect(part, isNot(matches(RegExp(r'[<>:"/\\|?*]'))), reason: part);
        expect(part.endsWith('.') && !part.endsWith('.opus'), isFalse, reason: part);
        expect(part.trim(), isNotEmpty);
      }
      expect(p[0], 'AC_DC');
    });

    test('a missing artist and an empty title still give a path', () {
      const t = Track(id: 'xyz', title: '  ');
      expect(exportPath(t, 'opus'), ['Unknown artist', 'Singles', 'xyz.opus']);
    });
  });

  group('mostPlayed', () {
    test('ranks by plays, needs at least two, breaks ties by most recent', () {
      final plays = [
        ('a', 10), ('a', 20), ('a', 30), // 3 plays
        ('b', 5), ('b', 40), // 2 plays, newest
        ('c', 15), ('c', 16), // 2 plays, older
        ('d', 50), // 1 play: not enough
      ];
      expect(mostPlayed(plays, limit: 10), ['a', 'b', 'c']);
      expect(mostPlayed(plays, limit: 2), ['a', 'b']);
      expect(mostPlayed(plays, limit: 0), isEmpty);
    });
  });

  group('byAlbum', () {
    test('groups downloads by album, largest first, singles together', () {
      const x = Track(id: 'x', title: 'X', artists: [ArtistRef('A')], albumId: 'al1', albumTitle: 'One');
      const y = Track(id: 'y', title: 'Y', artists: [ArtistRef('A')], albumId: 'al1', albumTitle: 'One');
      const z = Track(id: 'z', title: 'Z', artists: [ArtistRef('B')]);
      final g = byAlbum([(x, 10), (z, 50), (y, 30)]);
      expect([for (final a in g) a.title], ['Singles', 'One']);
      expect(g.last.bytes, 40);
      expect([for (final t in g.last.tracks) t.id], ['x', 'y']);
    });
  });
}
