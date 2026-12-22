import 'dart:ui' show Brightness;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';
import 'package:yf_kit/yf_kit.dart' show YfBrand, YfPalette;

/// Colour tokens from spec 02 §2.2. Feature code reads these through
/// [YColors.of]; literal colours outside `core/design` fail `check_imports`.
@immutable
class YColors {
  const YColors({
    required this.brightness,
    required this.bg,
    required this.surface1,
    required this.surface2,
    required this.surface3,
    required this.line,
    required this.text1,
    required this.text2,
    required this.text3,
    required this.accent,
    required this.accentPressed,
    required this.accentText,
    required this.accentSoft,
    required this.onAccent,
    required this.danger,
    required this.dangerSoft,
    required this.success,
    required this.scrim,
    required this.palette,
  });

  final Brightness brightness;
  final Color bg;
  final Color surface1;
  final Color surface2;
  final Color surface3;
  final Color line;
  final Color text1;
  final Color text2;
  final Color text3;

  /// Fill colour for buttons, selected chips, the play circle.
  final Color accent;
  final Color accentPressed;

  /// Accent used for text and icons: lighter than [accent] in dark mode,
  /// darker in light mode, so it always reads.
  final Color accentText;

  /// Icon badges and quiet highlights, with [accentText] on top.
  final Color accentSoft;
  final Color onAccent;
  final Color danger;
  final Color dangerSoft;
  final Color success;
  final Color scrim;

  /// The same colours as the kit names them, for its own widgets.
  final YfPalette palette;

  bool get isDark => brightness == Brightness.dark;

  static YColors dark(AccentChoice a) => YColors._from(
    a.palette(Brightness.dark),
    pressed: a.pressed,
    surface3: const Color(0xFF2C2735),
    text3: const Color(0xFF938F99),
    success: const Color(0xFF3DD68C),
    scrim: const Color(0x8C000000),
  );

  static YColors light(AccentChoice a) => YColors._from(
    a.palette(Brightness.light),
    pressed: a.pressed,
    // The kit's raised tone is lighter than the page; fills here also sit on
    // the page itself, so they go one step darker.
    surface2: const Color(0xFFEDE8DD),
    surface3: const Color(0xFFE6E0D3),
    text3: const Color(0xFF605C55),
    success: const Color(0xFF167A48),
    scrim: const Color(0x6617140F),
  );

  /// The kit's palette under this app's names.
  static YColors _from(YfPalette p, {required Color pressed, required Color surface3, required Color text3, required Color success, required Color scrim, Color? surface2}) => YColors(
    brightness: p.brightness,
    bg: p.bg,
    surface1: p.surface,
    surface2: surface2 ?? p.raised,
    surface3: surface3,
    line: p.line,
    text1: p.ink,
    text2: p.inkSoft,
    text3: text3,
    accent: p.accent,
    accentPressed: pressed,
    accentSoft: p.accentSoft,
    accentText: p.accentText,
    onAccent: p.onAccent,
    danger: p.warn,
    dangerSoft: p.warnSoft,
    success: success,
    scrim: scrim,
    palette: p,
  );
}

/// Accent choices (spec 02 §2.3). Marigold is the family's colour for this
/// app; the others swap the accent and leave everything else alone.
/// `test/core/text_contrast_test.dart` checks each one in both modes.
enum AccentChoice {
  marigold('Marigold', Color(0xFFF5A524), Color(0xFFE3931A), Color(0xFF7A4800)),
  crimson('Crimson', Color(0xFFE01D4B), Color(0xFFC91540), Color(0xFFA81036), Color(0xFFFFFFFF)),
  tomato('Tomato', Color(0xFFFF7A59), Color(0xFFEB6847), Color(0xFF9A2F13)),
  fern('Fern', Color(0xFF7BCB5A), Color(0xFF69B84A), Color(0xFF256318)),
  lagoon('Lagoon', Color(0xFF3FB6C9), Color(0xFF32A2B4), Color(0xFF0B5A67)),
  rose('Rose', Color(0xFFF27BA0), Color(0xFFE0688E), Color(0xFF8F274D)),
  slate('Slate', Color(0xFFB9C2CF), Color(0xFFA6AFBC), Color(0xFF414A55));

  const AccentChoice(this.label, this.fill, this.pressed, this.lightText, [this.onAccent = const Color(0xFF1A1204)]);

  final String label;

  /// Buttons, the selected tab, progress. The same in light and dark.
  final Color fill;
  final Color pressed;

  /// Accent-coloured text in light mode, where [fill] is too pale to read.
  final Color lightText;

  /// Text/icons drawn on a [fill].
  final Color onAccent;

  /// The kit's yfmp palette in this accent.
  YfPalette palette(Brightness b) {
    final base = YfBrand.yfmp.of(b);
    if (this == marigold) return base;
    return b == Brightness.dark
        ? base.copyWith(accent: fill, onAccent: onAccent, accentSoft: Color.lerp(base.surface, fill, 0.18), accentText: Color.lerp(fill, base.ink, 0.42))
        : base.copyWith(accent: fill, onAccent: onAccent, accentSoft: Color.lerp(base.surface, fill, 0.24), accentText: lightText);
  }

  static AccentChoice byName(String? name) => AccentChoice.values.firstWhere((a) => a.name == name, orElse: () => AccentChoice.marigold);
}

/// WCAG 2.x contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
