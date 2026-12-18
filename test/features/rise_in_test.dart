import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/widgets/rise_in.dart';

double _opacity(WidgetTester t, String text) {
  final o = t.widgetList<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)));
  return o.isEmpty ? 1 : o.first.opacity;
}

void main() {
  Widget host({bool reduce = false, List<String> rows = const ['a', 'b']}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: RiseScope(
        child: Column(
          children: [for (final (i, r) in rows.indexed) RiseIn(index: i, child: Text(r))],
        ),
      ),
    ),
  );

  testWidgets('rows rise in, later ones a little after earlier ones, then settle', (tester) async {
    await tester.pumpWidget(host());
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacity(tester, 'a'), greaterThan(0));
    expect(_opacity(tester, 'a'), lessThan(1));
    expect(_opacity(tester, 'b'), lessThan(_opacity(tester, 'a')));
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'a'), 1);
    expect(_opacity(tester, 'b'), 1);
  });

  testWidgets('rows that appear after the opening window just show', (tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(RiseScope.window + const Duration(milliseconds: 50)));
    await tester.pumpWidget(host(rows: ['a', 'b', 'late']));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.descendant(of: find.byType(RiseIn).last, matching: find.byType(Opacity)), findsNothing);
  });

  testWidgets('reduce motion shows everything at once', (tester) async {
    await tester.pumpWidget(host(reduce: true));
    expect(find.descendant(of: find.byType(RiseIn).first, matching: find.byType(Opacity)), findsNothing);
  });
}
