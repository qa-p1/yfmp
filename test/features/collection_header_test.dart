import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/app/providers.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/features/common/art_glow.dart';
import 'package:yfmp/features/common/tiles.dart';

void main() {
  testWidgets('a playlist header sits in the middle of a phone screen, cover, title and buttons alike', (t) async {
    t.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [glowColorsProvider.overrideWithValue(null), settingsTickProvider.overrideWith((ref) => const Stream<String>.empty())],
        child: MaterialApp(
          theme: buildTheme(YColors.dark(AccentChoice.values.first)),
          home: Scaffold(
            body: ListView(
              children: [
                CollectionHeader(
                  title: 'Goat',
                  eyebrow: 'Playlist',
                  stats: '1 song',
                  glowColors: const [Color(0xFF334455)],
                  art: const SizedBox(key: Key('art'), width: 236, height: 236),
                  actions: [
                    const SizedBox(key: Key('play'), width: 110, height: 48),
                    const SizedBox(width: 130, height: 48),
                    const SizedBox(width: 44, height: 44),
                    const SizedBox(key: Key('more'), width: 44, height: 44),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    const mid = 393 / 2;
    expect(t.getCenter(find.byKey(const Key('art'))).dx, closeTo(mid, 0.5));
    expect(t.getCenter(find.text('Goat')).dx, closeTo(mid, 0.5));
    final left = t.getTopLeft(find.byKey(const Key('play'))).dx;
    final right = t.getTopRight(find.byKey(const Key('more'))).dx;
    expect((left + right) / 2, closeTo(mid, 0.5), reason: 'the button row is centred too');
  });
}
