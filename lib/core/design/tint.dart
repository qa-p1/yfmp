import 'package:material_ui/material_ui.dart';

import '../../engine/recommendations/palette.dart';
import 'colors.dart';

/// Colours derived from a cover (spec 02 §2.4). Every text/background pair
/// is checked; failures fall back to the theme's neutral text colours.
@immutable
class Tint {
  const Tint({required this.top, required this.bottom, required this.surface, required this.text1, required this.text2, required this.accent, required this.onAccent});

  final Color top;
  final Color bottom;
  final Color surface;
  final Color text1;
  final Color text2;
  final Color accent;
  final Color onAccent;

  /// Neutral tint used before a palette is known or with tinting off.
  /// [hero] gives the HeroCard a visible card surface instead of the
  /// page-to-page fade used behind the player.
  factory Tint.neutral(YColors c, {bool hero = false}) =>
      Tint(top: hero ? c.surface2 : c.surface1, bottom: hero ? c.surface2 : c.bg, surface: c.surface2, text1: c.text1, text2: c.text2, accent: c.accentText, onAccent: c.onAccent);

  /// Player/lyrics tint. [hero] uses the HeroCard tones (dark 20→14,
  /// light 92→95).
  factory Tint.from(ArtPalette? p, YColors c, {bool hero = false}) {
    if (p == null) return Tint.neutral(c, hero: hero);
    final t = p.tonal;
    Color tone(int x) => Color(t.get(x));
    final dark = c.brightness == Brightness.dark;
    final top = dark ? tone(hero ? 20 : 22) : tone(hero ? 92 : 92);
    final bottom = dark ? tone(hero ? 14 : 10) : tone(hero ? 95 : 97);
    var text1 = dark ? tone(95) : tone(10);
    var text2 = dark ? tone(80) : tone(30);
    if (contrastRatio(text1, top) < 4.5 || contrastRatio(text1, bottom) < 4.5) text1 = c.text1;
    if (contrastRatio(text2, top) < 4.5 || contrastRatio(text2, bottom) < 4.5) text2 = c.text2;
    var accent = p.vivid ? (dark ? tone(80) : tone(40)) : c.accentText;
    if (contrastRatio(accent, top) < 3 || contrastRatio(accent, bottom) < 3) accent = c.accentText;
    return Tint(top: top, bottom: bottom, surface: dark ? tone(28) : tone(88), text1: text1, text2: text2, accent: accent, onAccent: dark ? tone(10) : tone(98));
  }

  /// Always-dark tint for the full player and the side panel, which sit on
  /// the blurred cover (Apple Music style) in light and dark mode alike.
  /// White text and controls; [scrim] is the wash laid over the blur.
  factory Tint.immersive(ArtPalette? p) {
    Color tone(int x, Color fallback) => p == null ? fallback : Color(p.tonal.get(x));
    final top = tone(30, const Color(0xFF2B2B30));
    final bottom = tone(10, const Color(0xFF121214));
    return Tint(
      top: top,
      bottom: bottom,
      surface: const Color(0x1FFFFFFF),
      text1: const Color(0xFFFFFFFF),
      text2: const Color(0xA6FFFFFF),
      accent: const Color(0xFFFFFFFF),
      onAccent: tone(12, const Color(0xFF121214)),
    );
  }

  /// The wash over the blurred cover: the cover's own darkest tones, so the
  /// colour survives while white text keeps its contrast.
  LinearGradient get scrim => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bottom.withValues(alpha: 0.38), bottom.withValues(alpha: 0.52), bottom.withValues(alpha: 0.78)],
    stops: const [0, 0.5, 1],
  );

  LinearGradient get vertical => LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]);

  LinearGradient get diagonal => LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [top, bottom]);

  static Tint lerp(Tint a, Tint b, double t) => Tint(
    top: Color.lerp(a.top, b.top, t)!,
    bottom: Color.lerp(a.bottom, b.bottom, t)!,
    surface: Color.lerp(a.surface, b.surface, t)!,
    text1: Color.lerp(a.text1, b.text1, t)!,
    text2: Color.lerp(a.text2, b.text2, t)!,
    accent: Color.lerp(a.accent, b.accent, t)!,
    onAccent: Color.lerp(a.onAccent, b.onAccent, t)!,
  );
}

/// Cross-fades between tints over 420 ms (instant with reduce motion).
class TintTween extends Tween<Tint> {
  TintTween({super.begin, super.end});
  @override
  Tint lerp(double t) => Tint.lerp(begin!, end!, t);
}
