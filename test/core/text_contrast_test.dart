import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/core/design/colors.dart';

double _ratio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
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
}
