import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/widgets/basics.dart';

void main() {
  testWidgets('a large-title page paints its own background, so the page under it never shows through a slide', (t) async {
    final colors = YColors.dark(AccentChoice.values.first);
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(colors),
        home: const LargeTitlePage(
          title: 'Insights',
          slivers: [SliverToBoxAdapter(child: SizedBox(height: 40))],
        ),
      ),
    );
    final material = t.widget<Material>(find.descendant(of: find.byType(LargeTitlePage), matching: find.byType(Material)).first);
    expect(material.type, isNot(MaterialType.transparency));
    expect(material.color, colors.bg);
  });
}
