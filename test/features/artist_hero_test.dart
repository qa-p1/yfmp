import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/features/common/art_glow.dart';
import 'package:yfmp/features/detail/artist_screen.dart';

void main() {
  group('artistHeroHeight', () {
    test('phones get a tall photo, capped both ways', () {
      expect(artistHeroHeight(390), closeTo(397.8, 0.01));
      expect(artistHeroHeight(300), 320);
      expect(artistHeroHeight(560), 440);
    });
    test('wide windows use a fixed band', () => expect(artistHeroHeight(1200), 380));
  });

  test('glowFromSeed gives two different mid-tone colours', () {
    final g = glowFromSeed(0xFF3366CC, 80);
    expect(g, hasLength(2));
    expect(g[0], isNot(g[1]));
  });

  for (final width in [320.0, 390.0, 1100.0]) {
    testWidgets('hero lays out at $width wide with a long name', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(YColors.dark(AccentChoice.values.first)),
          home: const Scaffold(
            body: Column(
              children: [ArtistHero(name: 'A Really Quite Long Artist Name Here', subtitle: '12M subscribers')],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('12M subscribers'), findsOneWidget);
      expect(tester.getSize(find.byType(ArtistHero)).height, artistHeroHeight(width));
    });
  }
}
