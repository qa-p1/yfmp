import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/features/common/track_row.dart';

void main() {
  test('paused bars rest at fixed heights whatever the time', () {
    for (final t in [0.0, 0.3, 0.77]) {
      expect([for (var i = 0; i < 3; i++) GroovePainter.barHeight(i, t, 0)], [0.35, 0.6, 0.45]);
    }
  });

  test('playing bars move and stay inside the marker', () {
    for (var i = 0; i < 3; i++) {
      final hs = [for (var k = 0; k < 50; k++) GroovePainter.barHeight(i, k / 50, 1)];
      expect(hs.every((h) => h >= 0.3 - 1e-9 && h <= 1 + 1e-9), isTrue);
      expect(hs.reduce((a, b) => a > b ? a : b) - hs.reduce((a, b) => a < b ? a : b), greaterThan(0.5));
    }
  });
}
