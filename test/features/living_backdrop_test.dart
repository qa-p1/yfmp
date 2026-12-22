import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/features/player/living_backdrop.dart';

void main() {
  const base = Color(0xFF101010);
  const red = Color(0xFFFF0000);

  test('the field is opaque, so Impeller never draws an alpha gradient', () {
    final px = backdropPixels(const [red, red, red], base, 32);
    for (var i = 3; i < px.length; i += 4) {
      expect(px[i], 255);
    }
  });

  test('glows sit on their spots and fade smoothly to the base colour', () {
    const n = 64;
    final px = backdropPixels(const [red], base, n);
    int redAt(int x, int y) => px[(y * n + x) * 4];
    // Brightest at the first glow's home (0.28, 0.3), near base at the far corner.
    expect(redAt((0.28 * n).round(), (0.3 * n).round()), greaterThan(200));
    expect(redAt(n - 1, n - 1), lessThan(30));
    // No hard steps: neighbouring pixels differ by a few levels at most.
    for (var x = 1; x < n; x++) {
      expect((redAt(x, 19) - redAt(x - 1, 19)).abs(), lessThan(16));
    }
  });
}
