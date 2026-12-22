import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/features/home/home_page.dart';

Track _t(String id, String artist, [String? artistId]) => Track(id: 'yt:$id', title: id, artists: [ArtistRef(artist, artistId)]);

void main() {
  test('the radio card goes to the artist you played most lately', () {
    final top = topRecentArtist([_t('a', 'Ana', 'yt:UA'), _t('b', 'Ben'), _t('c', 'Ana', 'yt:UA'), _t('d', 'Ben'), _t('e', 'Ana', 'yt:UA')]);
    expect(top!.artist.name, 'Ana');
    expect(top.track.id, 'yt:a');
  });

  test('no radio card from a single play or your own files', () {
    expect(topRecentArtist([_t('a', 'Ana')]), isNull);
    expect(
      topRecentArtist(const [
        Track(id: 'local:1', title: 'x', artists: [ArtistRef('Me')]),
        Track(id: 'local:2', title: 'y', artists: [ArtistRef('Me')]),
      ]),
      isNull,
    );
    expect(topRecentArtist(const []), isNull);
  });
}
