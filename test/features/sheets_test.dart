import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/widgets/basics.dart';
import 'package:yfmp/features/common/menus.dart';
import 'package:yfmp/features/common/sheets.dart';

void main() {
  Future<BuildContext> host(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(YColors.dark(AccentChoice.values.first)),
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  testWidgets('confirm answers true on the main button and false on Cancel', (tester) async {
    final ctx = await host(tester);
    var answer = confirm(ctx, title: 'Delete playlist?', message: 'This removes it everywhere.');
    await tester.pumpAndSettle();
    expect(find.text('Delete playlist?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await answer, isTrue);

    answer = confirm(ctx, title: 'Delete playlist?', message: 'x');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await answer, isFalse);
  });

  testWidgets('a name prompt only allows saving once something is typed', (tester) async {
    final ctx = await host(tester);
    final answer = promptText(ctx, title: 'New playlist', confirm: 'Create');
    await tester.pumpAndSettle();
    final create = find.widgetWithText(YButton, 'Create');
    expect(tester.widget<YButton>(create).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Road trip');
    await tester.pump();
    expect(tester.widget<YButton>(create).onPressed, isNotNull);
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(await answer, 'Road trip');
  });

  testWidgets('three answers stack with the main one on top', (tester) async {
    final ctx = await host(tester);
    showYDialog<void>(
      ctx,
      builder: (_) => YDialog(
        title: 'Restore?',
        actions: [
          YButton(label: 'Cancel', onPressed: () {}),
          YButton(label: 'Replace', onPressed: () {}),
          YButton(label: 'Merge', onPressed: () {}),
        ],
      ),
    ).ignore();
    await tester.pumpAndSettle();
    final merge = tester.getTopLeft(find.text('Merge')).dy;
    final cancel = tester.getTopLeft(find.text('Cancel')).dy;
    expect(merge, lessThan(cancel));
  });

  testWidgets('a choice sheet marks the current option and returns the tapped one', (tester) async {
    final ctx = await host(tester);
    final picked = pickOne<int>(ctx, title: 'Quality', value: 2, options: const {1: 'Low', 2: 'Normal', 3: 'High'});
    await tester.pumpAndSettle();
    double checkScale(String label) => tester.widget<AnimatedScale>(find.descendant(of: find.widgetWithText(ChoiceRow, label), matching: find.byType(AnimatedScale))).scale;
    expect(checkScale('Normal'), 1);
    expect(checkScale('High'), 0);
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle();
    expect(await picked, 3);
  });
}
