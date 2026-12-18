import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/artwork/artwork_store.dart';

void main() {
  late Directory tmp;
  late ArtworkStore store;
  var fetches = 0;
  Exception? fail;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('art');
    fetches = 0;
    fail = null;
    store = ArtworkStore(
      cacheDir: Directory('${tmp.path}/cache'),
      keepDir: Directory('${tmp.path}/keep'),
      fetch: (url) async {
        fetches++;
        if (fail != null) throw fail!;
        return Uint8List.fromList(url.codeUnits);
      },
    );
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  const small = 'https://lh3.googleusercontent.com/abc=w120-h120-l90-rj';
  const big = 'https://lh3.googleusercontent.com/abc=w1200-h1200-l90-rj';

  test('a cover is fetched once, then read from disk', () async {
    final a = await store.load(small);
    final b = await store.load(small);
    expect(b, a);
    expect(fetches, 1);
  });

  test('every size of one cover shares a base key', () {
    expect(artworkBaseKey(small), artworkBaseKey(big));
    expect(artworkBaseKey('https://i.ytimg.com/vi/x/sddefault.jpg'), 'https://i.ytimg.com/vi/x/sddefault.jpg');
  });

  test('offline, a kept download cover stands in for any size', () async {
    await store.keep(big, Uint8List.fromList([1, 2, 3]));
    fail = const SocketException('offline');
    expect(await store.load(small), [1, 2, 3]);
  });

  test('a kept cover is used even online, without a fetch', () async {
    await store.keep(big, Uint8List.fromList([9]));
    expect(await store.load(small), [9]);
    expect(fetches, 0);
  });

  test('offline with nothing on disk, the error comes through', () async {
    fail = const SocketException('offline');
    expect(store.load(small), throwsA(isA<SocketException>()));
  });

  test('pruning drops the oldest cached covers, never kept ones', () async {
    await store.keep(big, Uint8List(10));
    for (var i = 0; i < 5; i++) {
      await store.load('https://x/$i');
    }
    await store.prune(maxBytes: 20);
    expect(store.cacheBytes(), lessThanOrEqualTo(20));
    expect(await store.load(small), Uint8List(10));
  });
}
