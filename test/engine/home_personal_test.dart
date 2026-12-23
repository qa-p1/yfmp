import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/recommendations/home_order.dart';
import 'package:yfmp/engine/recommendations/personal_home.dart';

AlbumRef _a(String id, int? year) => AlbumRef(id: 'yt:$id', title: id, year: year);

void main() {
  group('new from your artists', () {
    test('this year and last only, newest first, two per artist, nothing you played', () {
      final out = collectNewReleases(
        [
          [_a('a1', 2026), _a('a2', 2026), _a('a3', 2025), _a('aOld', 2019)],
          [_a('b1', 2025), _a('bNone', null)],
          [_a('c1', 2026)],
        ],
        played: {'yt:a2'},
        year: 2026,
      );
      expect(out.map((a) => a.id), ['yt:a1', 'yt:c1', 'yt:a3', 'yt:b1']);
    });

    test('caps the row and drops repeats across artists', () {
      final out = collectNewReleases(
        [
          for (var i = 0; i < 10; i++) [_a('x$i', 2026), _a('shared', 2026)],
        ],
        played: const {},
        year: 2026,
        limit: 6,
      );
      expect(out, hasLength(6));
      expect(out.where((a) => a.id == 'yt:shared'), hasLength(1));
    });
  });

  group('learned order', () {
    const day = 86400000;
    final now = 100 * day;
    const all = ['quick', 'jump', 'new', 'because', 'artists', 'forgotten'];

    test('with no taps yet, the default order', () {
      final o = orderHomeSections(all, const HomeUsage(), nowMs: now);
      expect(o.visible, all);
      expect(o.hidden, isEmpty);
    });

    test('sections you play from move up, Quick picks stays first', () {
      final usage = HomeUsage(
        uses: {
          'forgotten': [now - day, now - 2 * day, now - 3 * day],
          'new': [now - day],
        },
        firstSeen: {for (final s in all) s: now - 30 * day},
      );
      final o = orderHomeSections(all, usage, nowMs: now);
      expect(o.visible.first, 'quick');
      expect(o.visible.indexOf('forgotten'), 1);
      expect(o.visible.indexOf('new'), 2);
    });

    test('a section untouched for three weeks is tucked away, Quick picks and Jump back in never are', () {
      final usage = HomeUsage(
        uses: {
          'new': [now - day],
        },
        firstSeen: {for (final s in all) s: now - 30 * day},
      );
      final o = orderHomeSections(all, usage, nowMs: now);
      expect(o.hidden, containsAll(['because', 'artists', 'forgotten']));
      expect(o.visible, containsAll(['quick', 'jump', 'new']));
    });

    test('a new section gets three weeks before it can be tucked away', () {
      final usage = HomeUsage(firstSeen: {'because': now - 5 * day});
      expect(orderHomeSections(['quick', 'because'], usage, nowMs: now).hidden, isEmpty);
    });

    test('usage survives a round trip and forgets taps older than 60 days', () {
      final u = HomeUsage(
        uses: {
          'new': [now - 70 * day, now - day],
        },
        firstSeen: {'new': now - 80 * day},
      ).recorded('jump', now).seen(['new', 'jump'], now);
      final back = HomeUsage.fromJson(u.toJson()).pruned(now);
      expect(back.uses['new'], [now - day]);
      expect(back.uses['jump'], [now]);
      expect(back.firstSeen['jump'], now);
      expect(back.firstSeen['new'], now - 80 * day);
    });
  });
}
