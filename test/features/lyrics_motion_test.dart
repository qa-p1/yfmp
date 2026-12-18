import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/features/player/lyrics_view.dart';

void main() {
  const lines = [LyricLine(1000, 'one'), LyricLine(3000, 'two'), LyricLine(7000, 'three')];

  group('lineProgress', () {
    test('runs from the line start to the next line', () {
      expect(lineProgress(lines, 0, 1000, 0), 0);
      expect(lineProgress(lines, 0, 2000, 0), 0.5);
      expect(lineProgress(lines, 1, 6000, 0), 0.75);
    });
    test('clamps before and after the line', () {
      expect(lineProgress(lines, 1, 500, 0), 0);
      expect(lineProgress(lines, 0, 9000, 0), 1);
    });
    test('the last line lasts five seconds, or to the end of the song', () {
      expect(lineEndMs(lines, 2, 0), 12000);
      expect(lineEndMs(lines, 2, 9000), 9000);
      expect(lineProgress(lines, 2, 8000, 9000), 0.5);
    });
    test('time left on the line', () {
      expect(lineMsLeft(lines, 1, 4000, 0), 3000);
      expect(lineMsLeft(lines, 1, 8000, 0), 0);
    });
  });

  test('glideDelay: lines above move at once, lines below 55 ms apart', () {
    expect(glideDelay(2, 5), Duration.zero);
    expect(glideDelay(4, 5), Duration.zero);
    expect(glideDelay(5, 5), const Duration(milliseconds: 55));
    expect(glideDelay(6, 5), const Duration(milliseconds: 110));
    expect(glideDelay(40, 5), const Duration(milliseconds: 440));
  });
}
