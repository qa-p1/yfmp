import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/recommendations/taste.dart';

final _now = DateTime(2026, 12, 17, 12);
int _ago(Duration d) => _now.subtract(d).millisecondsSinceEpoch;

Track _t(String id, String artist, {int? ms = 200000}) => Track(id: id, title: id, artists: [ArtistRef(artist)], durationMs: ms);

Listen _play(String id, Duration ago, {int ms = 200000, bool counted = true}) => Listen(trackId: id, startedAt: _ago(ago), msPlayed: ms, counted: counted);

void main() {
  group('versions', () {
    test('a song name loses what only says which version it is', () {
      for (final t in [
        'Hotel Room',
        'Hotel Room (slowed + reverb)',
        'hotel room - sped up',
        'Hotel Room slowed and reverbed',
        'Hotel Room [Official Video]',
        'Hotel Room (feat. Someone)',
        'Hotel Room - Live at Home',
      ]) {
        expect(songName(t), 'hotel room', reason: t);
      }
      expect(songName('Room - Service'), 'room service');
      expect(songName('Alive (Again)'), 'alive again');
      expect(songName('तुम ही हो'), isNotEmpty);
    });

    test('altered uploads are known by more than one word, and real names are safe', () {
      for (final t in ['X (slowed)', 'X nightcore', 'X - Karaoke Version', 'X (Instrumental)', 'X - Cover', 'X (1 hour loop)', 'X 8D Audio']) {
        expect(isAltered(t), isTrue, reason: t);
      }
      for (final t in ['Cover Me', 'Slowed Down Heart', 'One Hour', 'Loop', 'Tribute', 'Instrumental Love']) {
        expect(isAltered(t), isFalse, reason: t);
      }
    });
  });

  group('TasteProfile', () {
    test('plays and likes raise a song, quick skips lower it', () {
      final tracks = {
        for (final t in [_t('a', 'A'), _t('b', 'B'), _t('c', 'C')]) t.id: t,
      };
      final p = TasteProfile.build(
        listens: [_play('a', const Duration(days: 2)), _play('b', const Duration(days: 2), ms: 8000, counted: false)],
        liked: {'c'},
        tracks: tracks,
        now: _now,
      );
      expect(p.scoreOf(tracks['a']!), greaterThan(0));
      expect(p.scoreOf(tracks['b']!), lessThan(0));
      expect(p.scoreOf(tracks['c']!), greaterThan(p.scoreOf(tracks['a']!)));
      expect(p.scoreOf(_t('new', 'Nobody')), 0);
    });

    test('a play loses half its weight every 60 days', () {
      final t = _t('a', 'A');
      double score(Duration ago) => TasteProfile.build(listens: [_play('a', ago)], liked: const {}, tracks: {'a': t}, now: _now).trackScore('a');
      expect(score(const Duration(days: 60)) / score(Duration.zero), closeTo(0.5, 0.001));
    });

    test('a finished song counts more than one stopped halfway', () {
      final t = _t('a', 'A');
      double score(int ms) => TasteProfile.build(
        listens: [_play('a', Duration.zero, ms: ms)],
        liked: const {},
        tracks: {'a': t},
        now: _now,
      ).trackScore('a');
      expect(score(195000), greaterThan(score(100000)));
    });

    test('an artist you play often lifts their other songs', () {
      final played = _t('a', 'Fav');
      final p = TasteProfile.build(
        listens: [for (var i = 0; i < 5; i++) _play('a', Duration(days: i))],
        liked: const {},
        tracks: {'a': played},
        now: _now,
      );
      expect(p.scoreOf(_t('other', 'Fav')), greaterThan(0));
    });

    test('songs played in the last few hours are recent', () {
      final p = TasteProfile.build(listens: [_play('a', const Duration(hours: 1)), _play('b', const Duration(days: 3))], liked: const {}, tracks: const {}, now: _now);
      expect(p.playedWithin('a', const Duration(hours: 6)), isTrue);
      expect(p.playedWithin('b', const Duration(hours: 6)), isFalse);
    });
  });

  group('rankTracks', () {
    test('liked songs move up, songs you skip move down', () {
      final cands = [_t('skip', 'A'), _t('mid', 'B'), _t('love', 'C')];
      final p = TasteProfile.build(
        listens: [for (var i = 0; i < 3; i++) _play('skip', Duration(days: i + 1), ms: 5000, counted: false)],
        liked: {'love'},
        tracks: {for (final t in cands) t.id: t},
        now: _now,
      );
      expect(rankTracks(cands, p).map((t) => t.id).toList(), ['love', 'mid', 'skip']);
    });

    test('with no history the source order stays', () {
      final cands = [for (var i = 0; i < 10; i++) _t('$i', 'Artist $i')];
      expect(rankTracks(cands, TasteProfile.empty).map((t) => t.id), [for (var i = 0; i < 10; i++) '$i']);
    });

    test('drops songs played recently and duplicates', () {
      final cands = [_t('a', 'A'), _t('b', 'B'), _t('a', 'A')];
      final p = TasteProfile.build(listens: [_play('b', const Duration(hours: 1))], liked: const {}, tracks: const {}, now: _now);
      expect(rankTracks(cands, p, skipPlayedWithin: const Duration(hours: 6)).map((t) => t.id), ['a']);
    });

    test('spacing carries on from the song playing now', () {
      final cands = [_t('a1', 'A'), _t('b1', 'B'), _t('c1', 'C'), _t('d1', 'D')];
      final out = rankTracks(cands, TasteProfile.empty, after: [_t('now', 'A')]);
      expect(out.first.id, isNot('a1'));
      expect(out.indexWhere((t) => t.id == 'a1'), 3);
    });

    test('properties hold for random inputs', () {
      for (var seed = 0; seed < 300; seed++) {
        final r = Random(seed);
        final artists = 1 + r.nextInt(8);
        final cands = [for (var i = 0; i < r.nextInt(40); i++) _t('t${r.nextInt(60)}', 'A${r.nextInt(artists)}')];
        final tracks = {for (final t in cands) t.id: t};
        final listens = [
          for (var i = 0; i < r.nextInt(30); i++)
            if (cands.isNotEmpty)
              _play(
                cands[r.nextInt(cands.length)].id,
                Duration(hours: r.nextInt(2000)),
                ms: r.nextInt(220000),
                counted: r.nextBool(),
              ),
        ];
        final liked = {
          for (final t in cands)
            if (r.nextInt(5) == 0) t.id,
        };
        final p = TasteProfile.build(listens: listens, liked: liked, tracks: tracks, now: _now);
        final out = rankTracks(cands, p, skipPlayedWithin: const Duration(hours: 6));
        final ids = out.map((t) => t.id).toList();

        // No duplicates, nothing invented, nothing played in the last six hours.
        expect(ids.toSet().length, ids.length, reason: 'seed $seed');
        expect(ids.every(tracks.containsKey), isTrue, reason: 'seed $seed');
        expect(ids.any((id) => p.playedWithin(id, const Duration(hours: 6))), isFalse, reason: 'seed $seed');
        // Every eligible song is kept.
        final eligible = tracks.keys.where((id) => !p.playedWithin(id, const Duration(hours: 6))).toSet();
        expect(ids.toSet(), eligible, reason: 'seed $seed');
        // No artist twice within four songs, unless only that artist is left.
        for (var i = 1; i < out.length; i++) {
          final window = out.sublist(max(0, i - 3), i).map((t) => t.primaryArtist).toSet();
          if (window.contains(out[i].primaryArtist)) {
            final rest = out.sublist(i).map((t) => t.primaryArtist).toSet();
            expect(rest.every(window.contains), isTrue, reason: 'seed $seed at $i: $ids');
          }
        }
      }
    });
  });

  test('rankTracks leaves out what you said you are not interested in', () {
    final p = TasteProfile.empty.hiding(tracks: {'b'}, artists: {'gone'});
    final cands = [_t('a', 'A'), _t('b', 'B'), _t('c', 'Gone')];
    expect(rankTracks(cands, p).map((t) => t.id), ['a']);
  });
}
