import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/core/design/colors.dart';

double _ratio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  for (final (name, c) in [('dark', YColors.dark(AccentChoice.values.first)), ('light', YColors.light(AccentChoice.values.first))]) {
    test('$name: every text colour is readable on every surface (WCAG AA 4.5:1)', () {
      for (final text in [c.text1, c.text2, c.text3]) {
        for (final bg in [c.bg, c.surface1, c.surface2, c.surface3]) {
          expect(_ratio(text, bg), greaterThanOrEqualTo(4.5), reason: '$text on $bg');
        }
      }
    });

    test('$name: grey text still reads quieter than secondary text', () {
      expect(_ratio(c.text3, c.surface1), lessThan(_ratio(c.text2, c.surface1)));
    });
  }

  for (final a in AccentChoice.values) {
    for (final (name, c) in [('dark', YColors.dark(a)), ('light', YColors.light(a))]) {
      test('${a.name}, $name: accent text and buttons are readable', () {
        for (final bg in [c.bg, c.surface1, c.surface2, c.accentSoft]) {
          expect(_ratio(c.accentText, bg), greaterThanOrEqualTo(4.5), reason: 'accent text ${c.accentText} on $bg');
        }
        expect(_ratio(c.onAccent, c.accent), greaterThanOrEqualTo(4.5), reason: 'label on a filled button');
      });
    }
  }
}
