import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/features/player/lyrics_view.dart';

void main() {
  test('glideDelay: lines above move at once, lines below 55 ms apart', () {
    expect(glideDelay(2, 5), Duration.zero);
    expect(glideDelay(4, 5), Duration.zero);
    expect(glideDelay(5, 5), const Duration(milliseconds: 55));
    expect(glideDelay(6, 5), const Duration(milliseconds: 110));
    expect(glideDelay(40, 5), const Duration(milliseconds: 440));
  });
}
