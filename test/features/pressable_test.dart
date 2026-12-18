import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/core/widgets/pressable.dart';

double _scale(WidgetTester t) => t.widget<Transform>(find.descendant(of: find.byType(Pressable), matching: find.byType(Transform))).transform.entry(0, 0);

void main() {
  Widget host({VoidCallback? onTap}) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: Pressable(
        child: GestureDetector(
          onTap: onTap,
          child: const SizedBox(width: 100, height: 40, child: ColoredBox(color: Color(0xFF000000))),
        ),
      ),
    ),
  );

  testWidgets('shrinks while held, springs back and still taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(onTap: () => taps++));
    final g = await tester.startGesture(tester.getCenter(find.byType(ColoredBox)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_scale(tester), closeTo(PressScale.button, 0.001));
    await g.up();
    await tester.pumpAndSettle();
    expect(_scale(tester), closeTo(1, 0.001));
    expect(taps, 1);
  });

  testWidgets('a scroll-sized drag lets go of the press', (tester) async {
    await tester.pumpWidget(host());
    final g = await tester.startGesture(tester.getCenter(find.byType(ColoredBox)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await g.moveBy(const Offset(0, 30));
    await tester.pumpAndSettle();
    expect(_scale(tester), closeTo(1, 0.001));
    await g.up();
  });
}
