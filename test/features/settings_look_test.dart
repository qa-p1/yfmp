import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/widgets/basics.dart';
import 'package:yfmp/features/settings/settings_screen.dart';

void main() {
  test('groupSettings boxes each run of rows and leaves spacers outside', () {
    final out = groupSettings(const [SizedBox(height: 1), Text('a'), Text('b'), SizedBox(height: 2), Text('c')]);
    expect(out.map((w) => w.runtimeType), [SizedBox, SettingsGroup, SizedBox, SettingsGroup]);
    expect((out[1] as SettingsGroup).children, hasLength(2));
    expect((out[3] as SettingsGroup).children, hasLength(1));
  });

  testWidgets('SwitchTile flips with a tap on the row and on the toggle', (tester) async {
    var value = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(YColors.dark(AccentChoice.values.first)),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, set) => SettingsGroup(
              children: [SwitchTile(title: 'Autoplay', value: value, onChanged: (v) => set(() => value = v))],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Autoplay'));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    await tester.tap(find.byType(YSwitch));
    await tester.pumpAndSettle();
    expect(value, isFalse);
    expect(tester.getSize(find.byType(YSwitch)), const Size(52, 32));
  });
}
