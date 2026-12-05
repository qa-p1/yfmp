import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/lyrics/lrc.dart';
import 'package:yfmp/engine/models.dart';

void main() {
  test('parses stamps, fractions and several stamps per line', () {
    final l = parseLrc('[ti:Song]\n[00:01.5]one\n[00:02.25][00:10.123]two\n\n[01:00]three');
    expect(l.map((e) => (e.startMs, e.text)), [(1500, 'one'), (2250, 'two'), (10123, 'two'), (60000, 'three')]);
  });

  test('applies [offset] and strips word tags', () {
    final l = parseLrc('[offset:+500]\n[00:01.00]<00:01.00>hello <00:01.50>world');
    expect(l.single.startMs, 500);
    expect(l.single.text, 'hello world');
  });

  test('looksLikeLrc only matches timestamped text', () {
    expect(looksLikeLrc('[00:12.00]line'), isTrue);
    expect(looksLikeLrc('just words\nmore words'), isFalse);
  });

  test('toLrc round-trips', () {
    const lines = [LyricLine(1230, 'a'), LyricLine(61000, 'b')];
    final again = parseLrc(toLrc(lines));
    expect(again.map((e) => (e.startMs, e.text)), [(1230, 'a'), (61000, 'b')]);
  });

  test('activeLineIndex finds the line at a position', () {
    const lines = [LyricLine(1000, 'a'), LyricLine(2000, 'b'), LyricLine(3000, 'c')];
    expect(activeLineIndex(lines, 0), -1);
    expect(activeLineIndex(lines, 1000), 0);
    expect(activeLineIndex(lines, 2999), 1);
    expect(activeLineIndex(lines, 99999), 2);
    expect(activeLineIndex(const [], 5), -1);
  });
}
