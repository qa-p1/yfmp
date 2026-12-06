import 'dart:ui' show Brightness;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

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
    required this.onAccent,
    required this.danger,
    required this.success,
    required this.scrim,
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

  /// Accent used for text, icons, progress bars and focus rings. Equals
  /// [accent] in dark mode; a darker shade in light mode (contrast).
  final Color accentText;
  final Color onAccent;
  final Color danger;
  final Color success;
  final Color scrim;

  bool get isDark => brightness == Brightness.dark;

  static YColors dark(AccentChoice a) => YColors(
    brightness: Brightness.dark,
    bg: const Color(0xFF0B0B0E),
    surface1: const Color(0xFF151519),
    surface2: const Color(0xFF1D1D22),
    surface3: const Color(0xFF26262C),
    line: const Color(0xFF2A2A30),
    text1: const Color(0xFFF5F5F5),
    text2: const Color(0xFFA9A9B2),
    text3: const Color(0xFF74747E),
    accent: a.dark,
    accentPressed: a.darkPressed,
    accentText: a.dark,
    onAccent: a.onAccent,
    danger: const Color(0xFFFF6A5F),
    success: const Color(0xFF3DD68C),
    scrim: const Color(0x8C000000),
  );

  static YColors light(AccentChoice a) => YColors(
    brightness: Brightness.light,
    bg: const Color(0xFFFBFAF7),
    surface1: const Color(0xFFFFFFFF),
    surface2: const Color(0xFFF2F0EB),
    surface3: const Color(0xFFE8E5DE),
    line: const Color(0x171A1204),
    text1: const Color(0xFF17140F),
    text2: const Color(0xFF57534C),
    text3: const Color(0xFF857F76),
    accent: a.dark,
    accentPressed: a.darkPressed,
    accentText: a.lightText,
    onAccent: a.onAccent,
    danger: const Color(0xFFC2352B),
    success: const Color(0xFF167A48),
    scrim: const Color(0x6617140F),
  );
}

/// Accent choices (spec 02 §2.3). Light-text values are verified by
/// `test/design/contrast_test.dart`.
enum AccentChoice {
  crimson('Crimson', Color(0xFFF33561), Color(0xFFE0244F), Color(0xFFB8143D), Color(0xFFFFFFFF)),
  marigold('Marigold', Color(0xFFF5A524), Color(0xFFE3931A), Color(0xFF9A5B00)),
  tomato('Tomato', Color(0xFFFF7A59), Color(0xFFEB6847), Color(0xFFB23A1A)),
  fern('Fern', Color(0xFF7BCB5A), Color(0xFF69B84A), Color(0xFF2F7A1F)),
  lagoon('Lagoon', Color(0xFF3FB6C9), Color(0xFF32A2B4), Color(0xFF0E6E7E)),
  rose('Rose', Color(0xFFF27BA0), Color(0xFFE0688E), Color(0xFFA3305A)),
  slate('Slate', Color(0xFFB9C2CF), Color(0xFFA6AFBC), Color(0xFF47505C));

  const AccentChoice(this.label, this.dark, this.darkPressed, this.lightText, [this.onAccent = const Color(0xFF1A1204)]);

  final String label;
  final Color dark;
  final Color darkPressed;
  final Color lightText;

  /// Text/icons drawn on an [dark] fill.
  final Color onAccent;

  static AccentChoice byName(String? name) => AccentChoice.values.firstWhere((a) => a.name == name, orElse: () => AccentChoice.crimson);
}

/// WCAG 2.x contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
