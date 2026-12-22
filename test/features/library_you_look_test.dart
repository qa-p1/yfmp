import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/features/library/library_page.dart';
import 'package:yfmp/features/you/you_page.dart';

Widget _host(Widget child) => MaterialApp(
  theme: buildTheme(YColors.dark(AccentChoice.values.first)),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  test('library art gets rounder as it grows', () {
    expect(LibraryLook.radius(40), 8);
    expect(LibraryLook.radius(LibraryLook.rowArt), 12);
    expect(LibraryLook.radius(160), 18);
    expect(LibraryLook.radius(LibraryLook.quickArt), lessThan(LibraryLook.radius(LibraryLook.rowArt)));
  });

  testWidgets('a quick tile opens on tap and long-press opens its menu', (tester) async {
    var taps = 0;
    var holds = 0;
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 180,
          height: LibraryLook.quickArt,
          child: QuickTile(
            art: const SizedBox.square(dimension: LibraryLook.quickArt),
            title: 'Liked songs',
            onTap: () => taps++,
            onLongPress: () => holds++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Liked songs'));
    await tester.longPress(find.text('Liked songs'));
    expect((taps, holds), (1, 1));
  });

  testWidgets('a long title in a narrow quick tile does not overflow', (tester) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 140,
          height: LibraryLook.quickArt,
          child: QuickTile(
            art: const SizedBox.square(dimension: LibraryLook.quickArt),
            title: 'A very long playlist name that keeps going',
            onTap: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card on the You page is tappable only when it has an action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            YouCard(onTap: () => taps++, child: const Text('This week')),
            const YouCard(child: Text('This device')),
          ],
        ),
      ),
    );
    await tester.tap(find.text('This week'));
    await tester.tap(find.text('This device'));
    expect(taps, 1);
  });
}
