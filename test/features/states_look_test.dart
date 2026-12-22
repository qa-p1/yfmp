import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/icons.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/widgets/basics.dart';
import 'package:yfmp/features/you/insights_screen.dart';

void main() {
  test('day bars: tallest fills the chart, quiet days stay visible, zero days are a stub', () {
    const size = Size(300, 120);
    const v = [0, 1, 60, 30];
    expect(DayBarsPainter.barRect(v, 2, size).height, 120);
    expect(DayBarsPainter.barRect(v, 3, size).height, 60);
    expect(DayBarsPainter.barRect(v, 1, size).height, 4);
    expect(DayBarsPainter.barRect(v, 0, size).height, 3);
    // Every bar sits on the baseline and keeps a gap from its neighbour.
    for (var i = 0; i < v.length; i++) {
      expect(DayBarsPainter.barRect(v, i, size).bottom, 120);
    }
    expect(DayBarsPainter.barRect(v, 1, size).left - DayBarsPainter.barRect(v, 0, size).right, greaterThanOrEqualTo(2));
  });

  test('the shimmer sweep is the same for every block at a given moment', () {
    const t = Duration(milliseconds: 375);
    expect(Skeleton.phase(t), closeTo(0.25, 1e-9));
    expect(Skeleton.phase(t + Skeleton.period), closeTo(0.25, 1e-9));
  });

  testWidgets('an empty page shows its title, message and one main action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(YColors.dark(AccentChoice.values.first)),
        home: Scaffold(
          body: EmptyState(icon: YIcons.history, title: 'No plays yet', message: 'Songs you play show up here.', actionLabel: 'Search', onAction: () => taps++),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No plays yet'), findsOneWidget);
    await tester.tap(find.text('Search'));
    expect(taps, 1);
    expect(tester.widget<YButton>(find.byType(YButton)).kind, YButtonKind.primary);
  });

  testWidgets('a failed load offers to try again', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(YColors.dark(AccentChoice.values.first)),
        home: Scaffold(
          body: ErrorState(message: 'No connection.', onRetry: () => retries++),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });
}
