import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/recommendations/mixes.dart';

AlbumRef _a(String id) => AlbumRef(id: 'yt:$id', title: id);

void main() {
  test('takes up to two unplayed releases per artist, in the order the artists come', () {
    final picks = collectTodaysPicks(
      sources: [
        (why: 'More like Harvey', releases: [_a('p1'), _a('p2'), _a('p3')]),
        (why: 'From Mac, who you follow', releases: [_a('m1'), _a('p1')]),
      ],
      played: {'yt:p2'},
      skipped: const {},
    );
    expect(picks.map((p) => p.item.id), ['yt:p1', 'yt:p3', 'yt:m1']);
    expect(picks.first.why, 'More like Harvey');
  });

  test('leaves out skipped picks and stops at the limit', () {
    final picks = collectTodaysPicks(
      sources: [
        for (var i = 0; i < 5; i++) (why: 'w$i', releases: [_a('r${i}a'), _a('r${i}b')]),
      ],
      played: const {},
      skipped: {'yt:r0a'},
      limit: 4,
    );
    expect(picks.map((p) => p.item.id), ['yt:r0b', 'yt:r1a', 'yt:r1b', 'yt:r2a']);
  });

  test('falls back to popular albums only when there is nothing personal', () {
    final popular = collectTodaysPicks(sources: const [], played: const {}, skipped: const {}, fallback: [_a('t1')], fallbackWhy: 'Popular in India');
    expect(popular.single.why, 'Popular in India');
    final personal = collectTodaysPicks(
      sources: [
        (why: 'w', releases: [_a('x')]),
      ],
      played: const {},
      skipped: const {},
      fallback: [_a('t1')],
      fallbackWhy: 'Popular in India',
    );
    expect(personal.map((p) => p.item.id), ['yt:x']);
  });
}
