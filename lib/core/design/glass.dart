import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Whether live backdrop blur is worth its cost here. Phones and Macs
/// composite it cheaply; on Linux and Windows Impeller recomputes it every
/// frame anything behind it moves, which made scrolling stutter, so those
/// get a near-opaque fill instead.
bool get glassBlurSupported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.macOS);

/// Frosted capsule used by the floating tab bar and mini player: a
/// translucent fill over a 28 px backdrop blur, a hairline inner edge and a
/// soft drop shadow. Wrap neighbouring glass in a [BackdropGroup] so they
/// share one blur pass.
class Glass extends StatelessWidget {
  const Glass({required this.child, required this.radius, this.blur = 28, this.tone, super.key});
  final Widget child;
  final double radius;
  final double blur;

  /// Fill colour before transparency; defaults to the theme's raised surface.
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(radius);
    final base = tone ?? (c.isDark ? const Color(0xFF2A2433) : c.surface1);
    final blurOn = glassBlurSupported && !MediaQuery.highContrastOf(context);
    final fill = base.withValues(alpha: blurOn ? (c.isDark ? 0.64 : 0.72) : 0.97);
    final edge = (c.isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000)).withValues(alpha: c.isDark ? 0.08 : 0.06);
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: shape,
        border: Border.all(color: edge),
      ),
      child: child,
    );
    if (blurOn) {
      surface = BackdropFilter.grouped(
        filter: ImageFilter.blur(sigmaX: blur / 2, sigmaY: blur / 2),
        child: surface,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: c.isDark ? 0.55 : 0.16),
            blurRadius: 30,
            spreadRadius: -10,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: shape, child: surface),
    );
  }
}
