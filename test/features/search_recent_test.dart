import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/features/search/search_page.dart';
import 'package:yfmp/features/search/search_recent.dart';

typedef _R = ({String kind, String label});

void main() {
  List<_R> dedupe(List<_R> rows) => dedupeRecentSearches(rows, label: (r) => r.label, isQuery: (r) => r.kind == 'query');

  test('"Harvey" and "harvey" show once', () {
    final out = dedupe([(kind: 'query', label: 'harvey'), (kind: 'query', label: 'Harvey ')]);
    expect(out, hasLength(1));
  });

  test('a song you opened wins over a typed search with the same name, in the newer slot', () {
    final out = dedupe([(kind: 'query', label: 'harvey'), (kind: 'track', label: 'Harvey'), (kind: 'artist', label: 'Mac DeMarco')]);
    expect(out.map((r) => r.kind), ['track', 'artist']);
  });

  test('different things with the same name both stay', () {
    final out = dedupe([(kind: 'track', label: 'Harvey'), (kind: 'artist', label: 'Harvey')]);
    expect(out, hasLength(2));
  });

  test('keeps at most the limit, newest first', () {
    final out = dedupeRecentSearches([for (var i = 0; i < 20; i++) (kind: 'query', label: 'q$i')], label: (r) => r.label, isQuery: (r) => r.kind == 'query');
    expect(out.map((r) => r.label), [for (var i = 0; i < 8; i++) 'q$i']);
  });

  test('your artists: followed first, then ones you played, once each', () {
    final out = yourArtists(
      const [ArtistSummary(id: 'yt:A', name: 'Ana')],
      const [
        Track(id: 'yt:1', title: 's', artists: [ArtistRef('Ana', 'yt:A')]),
        Track(id: 'yt:2', title: 's', artists: [ArtistRef('Ben', 'yt:B')]),
        Track(id: 'yt:3', title: 's', artists: [ArtistRef('No id')]),
      ],
    );
    expect(out.map((a) => a.name), ['Ana', 'Ben']);
  });
}
