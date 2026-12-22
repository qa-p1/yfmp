import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/youtube/parsing/items.dart';

Map<String, Object?> _run(String text, [String? browseId]) => {
  'text': text,
  if (browseId != null)
    'navigationEndpoint': {
      'browseEndpoint': {'browseId': browseId},
    },
};

Map<String, Object?> _twoRow(List<Map<String, Object?>> subtitle) => {
  'musicTwoRowItemRenderer': {
    'title': {
      'runs': [_run('Tum Hi Ho')],
    },
    'subtitle': {'runs': subtitle},
    'navigationEndpoint': {
      'watchEndpoint': {
        'videoId': 'abc123def45',
        'watchEndpointMusicSupportedConfigs': {
          'watchEndpointMusicConfig': {'musicVideoType': 'MUSIC_VIDEO_TYPE_ATV'},
        },
      },
    },
  },
};

void main() {
  test('a song card whose artist has no link still keeps the artist name', () {
    final item = itemFromRenderer(_twoRow([_run('Song'), _run(' • '), _run('Arijit Singh'), _run(' • '), _run('4:22')]))!;
    expect(item.artists.map((a) => a.name), ['Arijit Singh']);
  });

  test('a linked artist keeps its page', () {
    final item = itemFromRenderer(_twoRow([_run('Arijit Singh', 'UCabc')]))!;
    expect(item.artists.single.name, 'Arijit Singh');
    expect(item.artists.single.id, 'yt:UCabc');
  });

  test('view counts and years are never taken for the artist', () {
    final item = itemFromRenderer(_twoRow([_run('Song'), _run(' • '), _run('1.2M views'), _run(' • '), _run('2019')]))!;
    expect(item.artists, isEmpty);
  });
}
