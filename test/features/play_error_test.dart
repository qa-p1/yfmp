import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/features/player/play_error.dart';

void main() {
  testWidgets('says why the song stopped and offers Retry and Skip', (t) async {
    var retried = 0;
    var skipped = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlayErrorBar(
            message: "This song isn't available in your region.",
            color: Colors.white,
            onRetry: () => retried++,
            onSkip: () => skipped++,
          ),
        ),
      ),
    );
    expect(find.text("This song isn't available in your region."), findsOneWidget);
    await t.tap(find.text('Retry'));
    await t.tap(find.text('Skip'));
    expect((retried, skipped), (1, 1));
    expect(t.getSize(find.ancestor(of: find.text('Retry'), matching: find.byType(InkWell))).height, greaterThanOrEqualTo(44));
  });
}
