import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/widgets/basics.dart';
import 'package:yfmp/features/home/now_playing_strip.dart';

Widget _wave({required bool playing, bool reduce = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduce),
    child: Center(
      child: SizedBox(
        width: 200,
        child: SongWave(seed: 'yt:abc', playing: playing, progress: 0.4, colors: const [Color(0xFFFF0000), Color(0xFF0000FF)], rest: const Color(0xFFFFFFFF)),
      ),
    ),
  ),
);

void main() {
  group('waveShape', () {
    test('is the same for the same song and different for another', () {
      expect(waveShape('yt:abc', 40), waveShape('yt:abc', 40));
      expect(waveShape('yt:abc', 40), isNot(waveShape('yt:xyz', 40)));
    });

    test('has the asked number of bars, none flat or over full height', () {
      final s = waveShape('yt:abc', 64);
      expect(s, hasLength(64));
      expect(s.every((h) => h >= 0.22 && h <= 1), isTrue);
      expect(waveShape('x', 0), isEmpty);
    });
  });

  testWidgets('a playing waveform keeps moving', (t) async {
    await t.pumpWidget(_wave(playing: true));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('on pause the bars ease to rest and then stop costing frames', (t) async {
    await t.pumpWidget(_wave(playing: true));
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpWidget(_wave(playing: false));
    await t.pumpAndSettle(); // would time out if the ticker kept running
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('with Reduce Motion the bars stand still even while playing', (t) async {
    await t.pumpWidget(_wave(playing: true, reduce: true));
    await t.pumpAndSettle();
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('once the big title scrolls away, the bar shows the strip in its place', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(YColors.dark(AccentChoice.values.first)),
        home: LargeTitlePage(
          title: 'Listen now',
          collapsedTitle: const SizedBox(key: Key('strip'), height: 30),
          slivers: [
            SliverList.list(children: [for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('row $i'))]),
          ],
        ),
      ),
    );
    expect(find.byKey(const Key('strip')), findsNothing);
    await t.drag(find.text('row 3'), const Offset(0, -400));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('strip')), findsOneWidget);
  });
}
