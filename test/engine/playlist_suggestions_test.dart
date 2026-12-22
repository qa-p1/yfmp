import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/recommendations/playlist_suggestions.dart';

Track _t(String id, String artist) => Track(id: 'yt:$id', title: id, artists: [ArtistRef(artist)]);

void main() {
  final playlist = [_t('a1', 'Ana'), _t('a2', 'Ana'), _t('b1', 'Ben'), _t('c1', 'Cat')];

  group('seeds', () {
    test('start from the newest songs, so an added song changes the picks at once', () {
      expect(suggestionSeeds(playlist, round: 0), ['c1', 'b1', 'a2']);
      expect(suggestionSeeds([...playlist, _t('d1', 'Dan')], round: 0).first, 'd1');
    });

    test('refresh moves on to other songs and wraps around', () {
      expect(suggestionSeeds(playlist, round: 1), ['a1', 'c1', 'b1']);
      expect(suggestionSeeds(const [], round: 0), isEmpty);
    });
  });

  group('rank', () {
    test('skips songs already in the playlist or shown before, and favours its artists', () {
      final related = {
        'c1': [_t('a1', 'Ana'), _t('x1', 'Xia'), _t('a3', 'Ana')],
        'b1': [_t('y1', 'Yuri'), _t('a3', 'Ana'), _t('z1', 'Zed')],
      };
      final picks = rankPlaylistSuggestions(playlist, related, exclude: {'yt:z1'});
      final ids = picks.map((t) => t.id).toList();
      expect(ids.first, 'yt:a3', reason: 'Ana fills half the playlist and shows up twice');
      expect(ids, isNot(contains('yt:a1')));
      expect(ids, isNot(contains('yt:z1')));
      expect(ids.toSet().length, ids.length);
    });

    test('no more than two songs by one artist, ten at most', () {
      final related = {
        'c1': [for (var i = 0; i < 6; i++) _t('n$i', 'Nia'), for (var i = 0; i < 20; i++) _t('o$i', 'Other $i')],
      };
      final picks = rankPlaylistSuggestions(playlist, related);
      expect(picks.where((t) => t.primaryArtist == 'Nia').length, 2);
      expect(picks.length, 10);
    });
  });
}
