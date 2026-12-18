import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/app/providers.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/design/tokens.dart';
import 'package:yfmp/engine/audio/playback_state.dart';
import 'package:yfmp/features/common/art_glow.dart';
import 'package:yfmp/features/player/controls.dart';
import 'package:yfmp/features/player/mini_player.dart';
import 'package:yfmp/features/shell/app_shell.dart';

Widget _app(double scale, Widget child) => ProviderScope(
  overrides: [
    nowPlayingProvider.overrideWithValue(
      const NowPlaying(trackId: 'yt:a', title: 'A really quite long song title', artist: 'Some Artist', art: null, playing: true, duration: Duration(minutes: 3)),
    ),
    playbackProvider.overrideWith((ref) => const Stream<PlaybackState>.empty()),
    nowPositionProvider.overrideWith((ref) => Stream.value((Duration.zero, const Duration(minutes: 3)))),
    glowColorsProvider.overrideWithValue(null),
  ],
  child: MaterialApp(
    theme: buildTheme(YColors.dark(AccentChoice.values.first)),
    home: MediaQuery(
      data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        body: Align(alignment: Alignment.bottomCenter, child: child),
      ),
    ),
  ),
);

void main() {
  // Measure with the app's real font; the default test font draws every
  // letter as a full square and would overstate widths.
  setUpAll(() async {
    final bytes = File('assets/fonts/ManropeVariable.ttf').readAsBytesSync();
    await (FontLoader('Manrope')..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
  });

  // 3.1 is iOS's largest accessibility size; 2.0 is Android's largest.
  for (final scale in [1.0, 2.0, 3.1]) {
    testWidgets('the mini player fits at text size ${scale}x', (t) async {
      await t.binding.setSurfaceSize(const Size(390, 844));
      await t.pumpWidget(_app(scale, const MiniPlayer()));
      await t.pump();
      expect(t.takeException(), isNull);
      expect(t.getSize(find.byType(MiniPlayer)).height, lessThanOrEqualTo(Layout.miniPlayerHeight));
    });

    testWidgets('the tab bar fits at text size ${scale}x', (t) async {
      await t.binding.setSurfaceSize(const Size(390, 844));
      await t.pumpWidget(_app(scale, FloatingTabBar(index: 0, onSelect: (_) {})));
      await t.pump();
      expect(t.takeException(), isNull);
      for (final label in ['Home', 'Search', 'Library', 'You']) {
        final text = find.text(label);
        final p = t.renderObject<RenderParagraph>(text);
        expect(p.didExceedMaxLines, isFalse, reason: '$label is cut off');
        expect(p.size.width, greaterThanOrEqualTo(p.getMaxIntrinsicWidth(double.infinity) - 0.5), reason: '$label is clipped');
      }
    });
  }
}
