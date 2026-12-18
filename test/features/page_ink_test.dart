import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/widgets/basics.dart';

final shot = GlobalKey();

void main() {
  // On iPhone the page under a pushed one sits a third of the way off to
  // the left. Ink it drew on a Material outside the page kept painting
  // there: an empty grey card stuck over every page pushed from You.
  testWidgets('a covered page leaves no ink behind', (tester) async {
    const card = Color(0xFF123456);
    final nav = GlobalKey<NavigatorState>();
    Future<Color> pixel(WidgetTester t, int x, int y) async {
      final img = await t.runAsync(() => (t.renderObject(find.byKey(shot)) as RenderRepaintBoundary).toImage());
      final data = await t.runAsync(() => img!.toByteData());
      final i = (y * img!.width + x) * 4;
      final b = data!.buffer.asUint8List();
      return Color.fromARGB(b[i + 3], b[i], b[i + 1], b[i + 2]);
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: shot,
        child: MaterialApp(
          theme: buildTheme(YColors.dark(AccentChoice.values.first)).copyWith(platform: TargetPlatform.iOS),
          home: Scaffold(
            body: Navigator(
              key: nav,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => LargeTitlePage(
                  title: 'You',
                  slivers: [
                    SliverToBoxAdapter(
                      child: InkWell(
                        onTap: () {},
                        child: Ink(
                          height: 100,
                          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(await pixel(tester, 100, 158), card, reason: 'the card shows before the push');
    nav.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const LargeTitlePage(title: 'About', slivers: []),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('About'), findsOneWidget);
    expect(await pixel(tester, 100, 158), isNot(card));
  });
}
