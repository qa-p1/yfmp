import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:yf_kit/yf_kit.dart' show YfRadii, YfType;

export 'package:yf_kit/yf_kit.dart' show YfTypeWeight;

/// Spacing scale (spec 02 §4), 4-pt grid.
abstract final class Space {
  static const double xxs = 2;
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double x3 = 32;
  static const double x4 = 40;
  static const double x5 = 56;
}

/// Corner radii: the kit's, plus three sizes for covers.
abstract final class Radii {
  static const double artSmall = 10;
  static const double art = 14;
  static const double artLarge = 20;
  static const double card = YfRadii.card;
  static const double sheet = YfRadii.picture;

  /// Bottom sheets and dialogs that rise over the page.
  static const double modal = YfRadii.sheet;

  /// Buttons, fields, list rows.
  static const double control = YfRadii.quiet;
  static const double chip = YfRadii.chip;
  static const double pill = 999;
}

/// Breakpoints and layout sizes.
abstract final class Layout {
  static const double compactMax = 600;
  static const double expandedMin = 1024;
  static const double contentMax = 1280;
  static const double tabBarHeight = 64;
  static const double miniPlayerHeight = 64;

  /// Largest text scale inside the fixed-height bars (mini player, tab
  /// bar). Bigger system text sizes still apply everywhere else; these bars
  /// stop growing here so nothing overflows or gets cut off, as iOS does.
  static const double barMaxTextScale = 1.3;

  /// Floating glass tab bar (compact): height and gap above the screen edge.
  static const double navHeight = 66;
  static const double navBottom = 22;

  /// Gap between the floating mini player and the floating tab bar.
  static const double floatGap = 8;

  /// Scroll padding that clears the floating mini player and tab bar.
  static const double scrollEnd = navBottom + navHeight + floatGap + miniPlayerHeight + 32;
  static const double playerBarHeight = 84;
  static const double sidebarWidth = 248;
  static const double rightPanelWidth = 340;
  static const double rowArt = 48;
  static const double rowArtDense = 40;
  static const double tileCompact = 148;
  static const double tileExpanded = 184;
  static const double heroArtCompact = 112;
  static const double heroArtExpanded = 160;
  static const double minTap = 48;

  static double gutter(double width) => width < compactMax ? 16 : (width < expandedMin ? 24 : 32);
}

/// Motion tokens (spec 02 §7).
abstract final class Motion {
  static const micro = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 220);
  static const emphasis = Duration(milliseconds: 320);
  static const player = Duration(milliseconds: 420);
  static const exit = Duration(milliseconds: 180);
  static const fadeIn = Duration(milliseconds: 150);

  static const Curve microCurve = Curves.easeOut;
  static const Curve standardCurve = Cubic(0.2, 0, 0, 1);
  static const Curve emphasisCurve = Cubic(0.05, 0.7, 0.1, 1);
  static const Curve exitCurve = Cubic(0.3, 0, 1, 1);
}

TextStyle _type(double size, double height, double weight, {double width = 100, double tracking = 0, bool tabular = false}) =>
    YfType.make(size, weight, width: width, height: height / size, tracking: size * tracking, tabular: tabular).copyWith(leadingDistribution: TextLeadingDistribution.even);

/// Type scale: the family's font, narrow and heavy at display sizes, wide
/// and light at reading sizes. Colours are applied by the theme / widgets;
/// change a weight with `.weight(700)`, never `copyWith(fontWeight:)`, which
/// the font ignores.
abstract final class TypeScale {
  static final TextStyle display = _type(44, 46, 760, width: 78, tracking: -0.027);
  static final TextStyle largeTitle = _type(36, 40, 760, width: 79, tracking: -0.025);
  static final TextStyle title1 = _type(26, 29, 710, width: 82, tracking: -0.02);
  static final TextStyle title2 = _type(22, 26, 690, width: 84, tracking: -0.018);
  static final TextStyle headline = _type(18, 22, 650, width: 90, tracking: -0.01);
  static final TextStyle body = _type(15, 22, 430);
  static final TextStyle bodyStrong = _type(15, 21, 600);
  static final TextStyle callout = _type(14, 20, 520);
  static final TextStyle subhead = _type(13, 18, 460, tracking: 0.004);
  static final TextStyle footnote = _type(12, 16, 520, tracking: 0.006);
  static final TextStyle micro = _type(11, 14, 600, tracking: 0.01);
  static final TextStyle lyricPhone = _type(28, 36, 720, width: 88, tracking: -0.012);
  static final TextStyle lyricDesktop = _type(34, 44, 720, width: 88, tracking: -0.012);
  static final TextStyle time = _type(12, 16, 520, tabular: true);
}
