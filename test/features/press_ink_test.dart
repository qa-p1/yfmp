import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';

void main() {
  // Opening a settings page lit the tapped row as a bright grey bar with a
  // white sparkle, and it stayed lit while the new page slid in. A press now
  // only dims the row slightly, the way iOS lists do.
  for (final dark in [true, false]) {
    test('a press is a soft tint with no sparkle (${dark ? 'dark' : 'light'})', () {
      final c = dark ? YColors.dark(AccentChoice.values.first) : YColors.light(AccentChoice.values.first);
      final t = buildTheme(c);
      expect(t.splashFactory, same(NoSplash.splashFactory));
      expect(t.highlightColor.a, lessThanOrEqualTo(0.08));
      expect(t.splashColor.a, 0);
      expect(t.hoverColor.a, lessThanOrEqualTo(0.06));
    });
  }
}
