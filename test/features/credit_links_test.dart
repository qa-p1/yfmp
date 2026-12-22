import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/features/common/credits.dart';

List<TextSpan> _spans(WidgetTester t) {
  final rich = t.widget<RichText>(find.byType(RichText).first);
  final out = <TextSpan>[];
  rich.text.visitChildren((s) {
    if (s is TextSpan && s.text != null) out.add(s);
    return true;
  });
  return out;
}

void main() {
  testWidgets('in the players, artist and album names are underlined so they read as links', (t) async {
    const track = Track(
      id: 'yt:a',
      title: 'Song',
      artists: [ArtistRef('Ana', 'yt:UC1'), ArtistRef('Ben', 'yt:UC2')],
      albumId: 'yt:MPREb1',
      albumTitle: 'Record',
    );
    await t.pumpWidget(
      const ProviderScope(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CreditLine(
            track: track,
            underlined: true,
            style: TextStyle(fontSize: 14, color: Color(0xFFAAAAAA)),
          ),
        ),
      ),
    );
    final spans = _spans(t);
    bool underlined(String text) => spans.firstWhere((s) => s.text == text).style?.decoration == TextDecoration.underline;
    expect(underlined('Ana'), isTrue);
    expect(underlined('Ben'), isTrue);
    expect(underlined('Record'), isTrue);
    // Between artists and before the album.
    expect(spans.where((s) => s.text == ', '), hasLength(2));
    expect(spans.where((s) => s.text == ', ' && s.style?.decoration == TextDecoration.underline), isEmpty);
  });

  testWidgets('song rows keep names plain until a pointer is over them', (t) async {
    await t.pumpWidget(
      const ProviderScope(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CreditLine(
            track: Track(id: 'yt:a', title: 'Song', artists: [ArtistRef('Ana', 'yt:UC1')]),
            style: TextStyle(fontSize: 14),
          ),
        ),
      ),
    );
    expect(_spans(t).firstWhere((s) => s.text == 'Ana').style?.decoration, TextDecoration.none);
  });

  testWidgets('a tap beside the names belongs to the row, not the link', (t) async {
    var rowTaps = 0;
    await t.pumpWidget(
      ProviderScope(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => rowTaps++,
              child: const SizedBox(
                width: 300,
                height: 64,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 300,
                    child: CreditLine(
                      track: Track(id: 'yt:a', title: 'Song', artists: [ArtistRef('Ana', 'yt:UC1')]),
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final line = t.getRect(find.byType(RichText).first);
    await t.tapAt(Offset(line.right - 10, line.center.dy));
    expect(rowTaps, 1, reason: 'beside the names');
    await t.tapAt(const Offset(20, 6));
    expect(rowTaps, 2);
  });
}
