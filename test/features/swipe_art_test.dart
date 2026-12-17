import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/features/player/swipe_art.dart';

void main() {
  Future<(List<String>, Widget Function(Object))> setUp(WidgetTester tester) async {
    final calls = <String>[];
    Widget app(Object key) => MaterialApp(
      home: Center(
        child: SizedBox(
          width: 300,
          height: 300,
          child: SwipeArt(
            trackKey: key,
            onNext: () => calls.add('next'),
            onPrevious: () => calls.add('previous'),
            child: const ColoredBox(key: Key('art'), color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app('a'));
    return (calls, app);
  }

  double artX(WidgetTester tester) => tester.getTopLeft(find.byKey(const Key('art'))).dx;

  testWidgets('a short drag springs back and skips nothing', (tester) async {
    final (calls, _) = await setUp(tester);
    final start = artX(tester);
    await tester.timedDrag(find.byKey(const Key('art')), const Offset(-40, 0), const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    expect(artX(tester), moreOrLessEquals(start, epsilon: 0.5));
  });

  testWidgets('the art follows the finger during a drag', (tester) async {
    await setUp(tester);
    final start = artX(tester);
    final g = await tester.startGesture(tester.getCenter(find.byKey(const Key('art'))));
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // 60 px of finger, minus the drag slop before the gesture claims it.
    expect(artX(tester), lessThan(start - 30));
    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a long swipe left skips to the next song and the new art lands centred', (tester) async {
    final (calls, app) = await setUp(tester);
    final start = artX(tester);
    await tester.timedDrag(find.byKey(const Key('art')), const Offset(-180, 0), const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(calls, ['next']);
    await tester.pumpWidget(app('b'));
    await tester.pump(const Duration(milliseconds: 16));
    expect(artX(tester), greaterThan(start), reason: 'new art enters from the right');
    await tester.pumpAndSettle();
    expect(artX(tester), moreOrLessEquals(start, epsilon: 0.5));
  });

  testWidgets('a quick flick right goes to the previous song', (tester) async {
    final (calls, _) = await setUp(tester);
    await tester.fling(find.byKey(const Key('art')), const Offset(60, 0), 1500);
    await tester.pumpAndSettle();
    expect(calls, ['previous']);
  });

  testWidgets('at the end of the queue the art comes back', (tester) async {
    final (calls, _) = await setUp(tester);
    final start = artX(tester);
    await tester.fling(find.byKey(const Key('art')), const Offset(-60, 0), 1500);
    await tester.pumpAndSettle();
    expect(calls, ['next']);
    // The song didn't change: after a moment the art returns.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(artX(tester), moreOrLessEquals(start, epsilon: 0.5));
  });
}
