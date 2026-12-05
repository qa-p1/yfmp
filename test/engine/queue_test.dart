import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/audio/queue.dart';
import 'package:yfmp/engine/models.dart';

Track t(String id) => Track(id: 'yt:$id', title: id);
List<Track> ts(String ids) => [for (final c in ids.split('')) t(c)];
const ctx = QueueContext(type: 'album', id: 'A', title: 'Album');

void main() {
  group('PlayQueue order (spec 04 §1)', () {
    test('plays the context in order and stops at the end', () {
      final q = PlayQueue()..playContext(ctx, ts('abc'));
      expect(q.current!.title, 'a');
      expect(q.next()!.title, 'b');
      expect(q.next()!.title, 'c');
      expect(q.next(), isNull);
      expect(q.current!.title, 'c');
    });

    test('Up next plays before the rest of the context', () {
      final q = PlayQueue()..playContext(ctx, ts('abc'));
      q.addToQueue([t('x')]);
      q.playNext([t('y')]);
      expect(q.next()!.title, 'y');
      expect(q.next()!.title, 'x');
      expect(q.next()!.title, 'b');
    });

    test('autoplay only after the context and Up next run out', () {
      final q = PlayQueue()..playContext(ctx, ts('ab'));
      q.setAutoplay([t('z')]);
      expect(q.next()!.title, 'b');
      expect(q.next()!.title, 'z');
      expect(q.next(), isNull);
    });

    test('repeat one keeps the track unless skipped by hand', () {
      final q = PlayQueue()..playContext(ctx, ts('ab'));
      q.repeat = RepeatMode.one;
      expect(q.next()!.title, 'a');
      expect(q.next(manual: true)!.title, 'b');
    });

    test('repeat all wraps around', () {
      final q = PlayQueue()..playContext(ctx, ts('ab'));
      q.repeat = RepeatMode.all;
      q.next();
      expect(q.next()!.title, 'a');
    });

    test('previous returns to the last track and re-queues Up next items', () {
      final q = PlayQueue()..playContext(ctx, ts('abc'));
      q.playNext([t('x')]);
      expect(q.next()!.title, 'x');
      expect(q.previous()!.title, 'a');
      expect(q.next()!.title, 'x');
    });

    test('peekNext matches next without changing state', () {
      final q = PlayQueue()..playContext(ctx, ts('abc'));
      q.addToQueue([t('x')]);
      final peek = q.peekNext();
      expect(q.current!.title, 'a');
      expect(q.next(), same(peek));
    });

    test('shuffle keeps every track exactly once', () {
      final q = PlayQueue()..playContext(ctx, ts('abcdefgh'), shuffled: true, seed: 7);
      final seen = <String>{q.current!.title};
      while (true) {
        final n = q.next();
        if (n == null) break;
        seen.add(n.title);
      }
      expect(seen, ts('abcdefgh').map((e) => e.title).toSet());
    });
  });

  group('queue tools', () {
    test('clearUpNext empties only Up next and returns it for Undo', () {
      final q = PlayQueue()..playContext(ctx, ts('abc'));
      q.addToQueue(ts('xy'));
      final removed = q.clearUpNext();
      expect(removed.map((e) => e.title), ['x', 'y']);
      expect(q.upNext, isEmpty);
      expect(q.next()!.title, 'b');
    });

    test('removeDuplicates drops repeats of the current song and earlier items', () {
      final q = PlayQueue()..playContext(ctx, ts('abcb'));
      q.addToQueue(ts('ac'));
      q.setAutoplay(ts('cd'));
      expect(q.removeDuplicates(), 4);
      final order = <String>[];
      while (true) {
        final n = q.next();
        if (n == null) break;
        order.add(n.title);
      }
      expect(order, ['c', 'b', 'd']);
    });

    test('queue survives a JSON round trip', () {
      final q = PlayQueue()..playContext(ctx, ts('abc'));
      q.next();
      q.addToQueue([t('x')]);
      final r = PlayQueue.fromJson(q.toJson());
      expect(r.current!.title, 'b');
      expect(r.next()!.title, 'x');
      expect(r.next()!.title, 'c');
    });
  });
}
