import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/app/providers.dart';
import 'package:yfmp/core/widgets/basics.dart';
import 'package:yfmp/engine/audio/queue.dart';
import 'package:yfmp/features/player/full_player.dart';
import 'package:yfmp/features/settings/settings_screen.dart';

void main() {
  test('a section that groups its own rows is not put in a second card', () {
    final out = groupSettings([const ResetSettings()]);
    expect(out.single, isA<ResetSettings>());
    // Plain rows still get their card.
    expect(groupSettings([const SizedBox(), const Text('row')]).last, isA<SettingsGroup>());
  });

  testWidgets('"Playing from" only leads to pages that exist', (t) async {
    late BuildContext ctx;
    await t.pumpWidget(
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
    );
    VoidCallback? open(String type, String id, {bool isMix = false}) => contextOpener(
      ctx,
      QueueContext(type: type, id: id, title: 'x'),
      isMix: isMix,
    );

    // Home sections, Insights lists and search results aren't pages: the
    // tap used to open "This mix was refreshed".
    expect(open('home', 'quick-picks'), isNull);
    expect(open('mix', 'quick-picks'), isNull);
    expect(open('mix', 'insights-top'), isNull);
    expect(open('search', 'tum hi ho'), isNull);
    // Real pages open.
    expect(open('mix', 'daily_1', isMix: true), isNotNull);
    expect(open('album', 'MPREb_1'), isNotNull);
    expect(open('chart', 'chart:region'), isNotNull);
    expect(open('liked', 'liked'), isNotNull);
  });

  test('a failed load shows its error after one quick retry, not 40 seconds of loading', () {
    expect(providerRetry(0, Exception('offline')), isNotNull);
    expect(providerRetry(1, Exception('offline')), isNull);
  });
}
