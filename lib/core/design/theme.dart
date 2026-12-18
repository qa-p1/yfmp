import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'tokens.dart';

/// Carries [YColors] through the widget tree.
class YColorsExt extends ThemeExtension<YColorsExt> {
  const YColorsExt(this.c);
  final YColors c;

  @override
  YColorsExt copyWith({YColors? c}) => YColorsExt(c ?? this.c);

  @override
  YColorsExt lerp(ThemeExtension<YColorsExt>? other, double t) => t < 0.5 || other is! YColorsExt ? this : other;
}

extension YThemeX on BuildContext {
  YColors get colors => Theme.of(this).extension<YColorsExt>()!.c;
  bool get reduceMotion => MediaQuery.of(this).disableAnimations;
}

ThemeData buildTheme(YColors c) {
  final text = TextTheme(
    displayLarge: TypeScale.display,
    headlineLarge: TypeScale.largeTitle,
    headlineMedium: TypeScale.title1,
    headlineSmall: TypeScale.title2,
    titleLarge: TypeScale.title2,
    titleMedium: TypeScale.headline,
    titleSmall: TypeScale.bodyStrong,
    bodyLarge: TypeScale.body,
    bodyMedium: TypeScale.body,
    bodySmall: TypeScale.subhead,
    labelLarge: TypeScale.callout,
    labelMedium: TypeScale.subhead,
    labelSmall: TypeScale.micro,
  ).apply(bodyColor: c.text1, displayColor: c.text1, fontFamily: 'Manrope');

  final scheme = ColorScheme(
    brightness: c.brightness,
    primary: c.accentText,
    onPrimary: c.onAccent,
    secondary: c.accentText,
    onSecondary: c.onAccent,
    error: c.danger,
    onError: c.bg,
    surface: c.bg,
    onSurface: c.text1,
    surfaceContainerLowest: c.bg,
    surfaceContainerLow: c.surface1,
    surfaceContainer: c.surface1,
    surfaceContainerHigh: c.surface2,
    surfaceContainerHighest: c.surface3,
    onSurfaceVariant: c.text2,
    outline: c.line,
    outlineVariant: c.line,
  );

  final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill));

  return ThemeData(
    useMaterial3: true,
    brightness: c.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    fontFamily: 'Manrope',
    textTheme: text,
    extensions: [YColorsExt(c)],
    // A press is a soft tint that fades fast, like an iOS list row. A
    // ripple or sparkle stays lit while the next page slides in.
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: c.text1.withValues(alpha: c.isDark ? 0.07 : 0.06),
    hoverColor: c.text1.withValues(alpha: 0.04),
    focusColor: c.text1.withValues(alpha: 0.08),
    visualDensity: VisualDensity.standard,
    // Selected tab: a soft accent pill with an accent icon. A solid accent
    // pill under an accent icon made the selected icon invisible.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: c.accent.withValues(alpha: c.isDark ? 0.18 : 0.14),
      indicatorShape: pill,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 24, color: s.contains(WidgetState.selected) ? c.accentText : c.text2)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TypeScale.micro.copyWith(color: s.contains(WidgetState.selected) ? c.text1 : c.text2, fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.surface1,
      indicatorColor: c.accent.withValues(alpha: c.isDark ? 0.18 : 0.14),
      indicatorShape: pill,
      selectedIconTheme: IconThemeData(color: c.accentText),
      unselectedIconTheme: IconThemeData(color: c.text2),
      selectedLabelTextStyle: TypeScale.micro.copyWith(color: c.text1, fontWeight: FontWeight.w700),
      unselectedLabelTextStyle: TypeScale.micro.copyWith(color: c.text2),
    ),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    iconTheme: IconThemeData(color: c.text1, size: 24),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.text1,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TypeScale.headline.copyWith(color: c.text1),
      systemOverlayStyle: c.isDark
          ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent)
          : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        textStyle: TypeScale.callout.copyWith(fontWeight: FontWeight.w600),
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: Space.l),
        shape: pill,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text1,
        backgroundColor: c.surface2,
        side: BorderSide.none,
        textStyle: TypeScale.callout.copyWith(fontWeight: FontWeight.w600),
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: Space.l),
        shape: pill,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accentText,
        textStyle: TypeScale.callout.copyWith(fontWeight: FontWeight.w600),
        shape: pill,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.text1.withValues(alpha: 0.08),
      hintStyle: TypeScale.body.copyWith(color: c.text2),
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.text1.withValues(alpha: 0.35), width: 1.5),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onAccent : c.text2),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.surface3),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    // Dark: a white track and knob like the player's scrubber; light keeps the accent.
    sliderTheme: SliderThemeData(
      activeTrackColor: c.isDark ? c.text1 : c.accentText,
      inactiveTrackColor: c.text1.withValues(alpha: 0.14),
      thumbColor: c.isDark ? c.text1 : c.accentText,
      overlayColor: c.text1.withValues(alpha: 0.08),
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, pressedElevation: 2),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      tickMarkShape: SliderTickMarkShape.noTickMark,
      showValueIndicator: ShowValueIndicator.onDrag,
      valueIndicatorColor: c.surface3,
      valueIndicatorTextStyle: TypeScale.footnote.copyWith(color: c.text1, fontWeight: FontWeight.w700),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.isDark ? c.text1 : c.accentText, linearTrackColor: c.text1.withValues(alpha: 0.14), circularTrackColor: Colors.transparent),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface1,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: c.surface1,
      showDragHandle: true,
      dragHandleColor: c.text1.withValues(alpha: 0.22),
      dragHandleSize: const Size(36, 5),
      elevation: 0,
      modalElevation: 0,
      modalBarrierColor: const Color(0x99000000),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.modal))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface1,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.modal)),
      titleTextStyle: TypeScale.title2.copyWith(color: c.text1, fontWeight: FontWeight.w800),
      contentTextStyle: TypeScale.body.copyWith(color: c.text2),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface1,
      surfaceTintColor: Colors.transparent,
      textStyle: TypeScale.callout.copyWith(color: c.text1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.control),
        side: BorderSide(color: c.line),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.isDark ? c.surface3 : c.text1,
      contentTextStyle: TypeScale.callout.copyWith(color: c.isDark ? c.text1 : c.bg),
      actionTextColor: c.isDark ? c.accentText : c.accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.control)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface2,
      selectedColor: c.accent,
      labelStyle: TypeScale.callout.copyWith(color: c.text1),
      secondaryLabelStyle: TypeScale.callout.copyWith(color: c.onAccent),
      side: BorderSide.none,
      shape: pill,
      showCheckmark: false,
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 500),
      textStyle: TypeScale.footnote.copyWith(color: c.bg),
      decoration: BoxDecoration(color: c.text1, borderRadius: BorderRadius.circular(Radii.artSmall)),
    ),
    scrollbarTheme: ScrollbarThemeData(thumbColor: WidgetStatePropertyAll(c.text3.withValues(alpha: 0.5)), radius: const Radius.circular(Radii.pill), thickness: const WidgetStatePropertyAll(6)),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}
