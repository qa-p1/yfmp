import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/features/shell/app_shell.dart';

class _Counter extends StatefulWidget {
  const _Counter();
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int n = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => n++),
    child: Text('n=$n', textDirection: TextDirection.ltr),
  );
}

void main() {
  testWidgets('switching tabs fades the page in and keeps its state', (tester) async {
    Widget app(int i) => MediaQuery(
      data: const MediaQueryData(),
      child: TabFade(index: i, child: const _Counter()),
    );
    await tester.pumpWidget(app(0));
    await tester.tap(find.text('n=0'));
    await tester.pump();
    await tester.pumpWidget(app(1));
    await tester.pump(const Duration(milliseconds: 60));
    final mid = tester.widget<Opacity>(find.byType(Opacity)).opacity;
    expect(mid, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    expect(find.text('n=1'), findsOneWidget);
  });
}
