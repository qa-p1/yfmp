import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/features/player/lyrics_view.dart';

void main() {
  test('lyrics have no word or line fill, only the glow', () {
    final src = File('lib/features/player/lyrics_view.dart').readAsStringSync();
    expect(src.contains('Sweep'), isFalse);
    expect(src.contains('lineProgress'), isFalse);
  });

  Future<Text> pumpLine(WidgetTester t, {required bool glowing}) async {
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GlowLine(text: 'hello', style: const TextStyle(fontSize: 28), color: const Color(0xFFFFFFFF), glowing: glowing),
      ),
    );
    await t.pumpAndSettle();
    return t.widget<Text>(find.text('hello'));
  }

  testWidgets('the current line glows; the others are plain', (t) async {
    final on = await pumpLine(t, glowing: true);
    expect(on.style!.color, const Color(0xFFFFFFFF));
    expect(on.style!.shadows, isNotEmpty);
    expect(on.style!.shadows!.first.blurRadius, greaterThan(0));

    final off = await pumpLine(t, glowing: false);
    expect(off.style!.shadows ?? const <Shadow>[], everyElement(predicate<Shadow>((s) => s.color.a == 0)));
  });
}
