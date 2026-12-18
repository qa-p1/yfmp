import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/recommendations/radio_seed.dart';

Track _t(String id) => Track(id: 'yt:$id', title: id);

void main() {
  test('picks one of your liked songs first', () {
    final liked = [_t('l1'), _t('l2'), _t('l3')];
    final pick = pickRadioSeed(liked: liked, artistTop: [_t('a1')], recent: [_t('r1')], rnd: Random(1));
    expect(liked, contains(pick));
  });

  test('with no likes, a top song of an artist you picked, then what you played', () {
    expect(pickRadioSeed(liked: const [], artistTop: [_t('a1')], recent: [_t('r1')], rnd: Random(1))!.id, 'yt:a1');
    expect(pickRadioSeed(liked: const [], artistTop: const [], recent: [_t('r1')], rnd: Random(1))!.id, 'yt:r1');
    expect(pickRadioSeed(liked: const [], artistTop: const [], recent: const [], rnd: Random(1)), isNull);
  });

  test('skips your own files, which have no radio', () {
    final pick = pickRadioSeed(
      liked: [const Track(id: 'local:x', title: 'x')],
      artistTop: [_t('a1')],
      recent: const [],
      rnd: Random(1),
    );
    expect(pick!.id, 'yt:a1');
  });

  test('does not pick the same song twice in a row when there is a choice', () {
    final liked = [_t('l1'), _t('l2')];
    for (var i = 0; i < 20; i++) {
      expect(pickRadioSeed(liked: liked, artistTop: const [], recent: const [], rnd: Random(i), avoid: 'yt:l1')!.id, 'yt:l2');
    }
  });
}
