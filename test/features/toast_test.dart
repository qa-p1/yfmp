import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/features/common/toast.dart';

void main() {
  Widget app() => MaterialApp(
    theme: buildTheme(YColors.dark(AccentChoice.values.first)),
    home: const Scaffold(body: Stack(children: [SizedBox.expand(), ToastLayer(bottom: 120)])),
  );

  tearDown(() => toastNotifier.value = null);

  testWidgets('a toast floats in above the given clearance and leaves on its own', (tester) async {
    await tester.pumpWidget(app());
    showToast('Added to Liked');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Added to Liked'), findsOneWidget);
    final box = tester.getRect(find.text('Added to Liked'));
    expect(box.bottom, lessThan(tester.view.physicalSize.height / tester.view.devicePixelRatio - 120));

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Added to Liked'), findsNothing);
  });

  testWidgets('Undo runs once and closes the toast', (tester) async {
    await tester.pumpWidget(app());
    var undone = 0;
    showToast('Removed from queue', onUndo: () => undone++);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Removed from queue'), findsNothing);
  });

  testWidgets('a new toast replaces the one on screen', (tester) async {
    await tester.pumpWidget(app());
    showToast('First');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    showToast('Second');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('swiping down dismisses it', (tester) async {
    await tester.pumpWidget(app());
    showToast('Saved');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.drag(find.text('Saved'), const Offset(0, 80));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });
}
