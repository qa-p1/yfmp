import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/audio/byte_ranges.dart';
import 'package:yfmp/engine/audio/stream_fetcher.dart';
import 'package:yfmp/engine/models.dart';

import 'fake_googlevideo.dart';

void main() {
  group('ByteRanges', () {
    test('merges, removes and finds gaps like a bitmap does (random ops)', () {
      for (var seed = 0; seed < 200; seed++) {
        final r = Random(seed);
        const n = 300;
        final bits = List<bool>.filled(n, false);
        final set = ByteRanges();
        for (var op = 0; op < 30; op++) {
          final a = r.nextInt(n);
          final b = a + r.nextInt(n - a + 1);
          final add = r.nextInt(3) > 0;
          for (var i = a; i < b; i++) {
            bits[i] = add;
          }
          add ? set.add(a, b) : set.remove(a, b);
          // Sorted, disjoint, non-adjacent.
          final rs = set.ranges;
          for (var i = 0; i < rs.length; i++) {
            expect(rs[i].$1 < rs[i].$2, isTrue);
            if (i > 0) expect(rs[i - 1].$2 < rs[i].$1, isTrue, reason: '$set');
          }
          for (var i = 0; i < n; i++) {
            expect(set.contains(i), bits[i], reason: 'seed $seed pos $i $set');
          }
          final from = r.nextInt(n);
          final gap = set.firstGap(from, n);
          final firstFree = [for (var i = from; i < n; i++) i].where((i) => !bits[i]).firstOrNull;
          expect(gap?.$1, firstFree);
          if (gap != null) {
            for (var i = gap.$1; i < gap.$2; i++) {
              expect(bits[i], isFalse);
            }
            if (gap.$2 < n) expect(bits[gap.$2], isTrue);
          }
          expect(set.total, bits.where((b) => b).length);
        }
      }
    });
  });

  group('StreamFetcher', () {
    late FakeGoogleVideo video;
    late Directory tmp;
    final body = songBytes(9 * 1024 * 1024 + 4321);
    final stored = <String, String>{};

    StreamFetcher fetcher({Future<ResolvedStream> Function(String, {ResolvedStream? rejected})? resolve}) => StreamFetcher(
      resolve: resolve ?? (id, {ResolvedStream? rejected}) async => video.stream('ok'),
      cacheDir: tmp,
      cacheStored: (id, path, bytes) async => stored[id] = path,
      stallTimeout: const Duration(seconds: 5),
      idleTimeout: const Duration(seconds: 1),
    );

    setUp(() async {
      video = FakeGoogleVideo(body);
      await video.start();
      tmp = await Directory.systemTemp.createTemp('yfmp_fetch');
      stored.clear();
    });

    tearDown(() async {
      await video.close();
      await tmp.delete(recursive: true);
    });

    test('a full read returns every byte and stores the song in the cache', () async {
      final f = fetcher();
      final pf = await f.open('yt:a');
      expect(await collect(pf.read(0, body.length - 1)), body);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(File(stored['yt:a']!).readAsBytesSync(), body);
      await f.dispose();
    });

    test('the first request is small so audio starts on the first bytes', () async {
      final f = fetcher();
      final pf = await f.open('yt:a');
      await collect(pf.read(0, 1000));
      final first = video.requests.first;
      expect(first.$2, 0);
      expect(first.$3 - first.$2 + 1, lessThanOrEqualTo(256 * 1024));
      await f.dispose();
    });

    test('fetches ranges in parallel', () async {
      video.bytesPerSecond = 4 * 1024 * 1024;
      final f = fetcher();
      final pf = await f.open('yt:a');
      await collect(pf.read(0, body.length - 1));
      expect(video.maxConcurrent, greaterThan(1));
      await f.dispose();
    });

    test('random reads and seeks always return the exact bytes', () async {
      video.latency = const Duration(milliseconds: 2);
      for (var seed = 0; seed < 25; seed++) {
        final r = Random(seed);
        final f = fetcher();
        final pf = await f.open('yt:s$seed');
        for (var i = 0; i < 4; i++) {
          final a = r.nextInt(body.length);
          final b = min(body.length - 1, a + r.nextInt(3 * 1024 * 1024));
          expect(await collect(pf.read(a, b)), body.sublist(a, b + 1), reason: 'seed $seed read $a-$b');
        }
        await f.dispose();
      }
    });

    test('a seek far ahead is served before the start finishes', () async {
      video.bytesPerSecond = 1024 * 1024;
      final f = fetcher();
      final pf = await f.open('yt:a');
      final head = pf.read(0, body.length - 1).listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final sw = Stopwatch()..start();
      final at = 8 * 1024 * 1024;
      expect(await collect(pf.read(at, at + 99)), body.sublist(at, at + 100));
      // Starting there takes a small range at 1 MiB/s, not the 8 MiB before it.
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
      await head.cancel();
      await f.dispose();
    });

    test('a seek far ahead jumps the queue even when every slot is busy', () async {
      video.bytesPerSecond = 512 * 1024;
      final f = fetcher();
      final pf = await f.open('yt:a');
      final head = pf.read(0, body.length - 1).listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(f.activeRequests, f.maxRequests);
      final at = body.length - 5000;
      final sw = Stopwatch()..start();
      expect(await collect(pf.read(at, body.length - 1)), body.sublist(at));
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
      await head.cancel();
      await f.dispose();
    });

    test('a song read out of order still ends up whole in the cache', () async {
      final f = fetcher();
      final pf = await f.open('yt:a');
      await f.want('yt:a');
      final mid = body.length ~/ 2;
      expect(await collect(pf.read(mid, mid + 10)), body.sublist(mid, mid + 11));
      for (var i = 0; i < 100 && stored['yt:a'] == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(File(stored['yt:a']!).readAsBytesSync(), body);
      await f.dispose();
    });

    test('switches to a fresh URL of the same file when one is rejected mid-song', () async {
      video.dieAfter['bad'] = 1024 * 1024;
      final seen = <String>[];
      final f = fetcher(
        resolve: (id, {ResolvedStream? rejected}) async {
          if (rejected == null) return video.stream('bad', client: 'IOS');
          seen.add(rejected.client);
          return video.stream('good');
        },
      );
      final pf = await f.open('yt:a');
      expect(await collect(pf.read(0, body.length - 1)), body);
      expect(seen, isNotEmpty);
      expect(seen.toSet(), {'IOS'});
      await f.dispose();
    });

    test('gives up instead of splicing in a different file', () async {
      video.dieAfter['bad'] = 1024 * 1024;
      final f = StreamFetcher(
        resolve: (id, {ResolvedStream? rejected}) async => rejected == null ? video.stream('bad') : video.stream('other', length: body.length - 10),
        cacheDir: tmp,
        cacheStored: (_, _, _) async {},
      );
      final pf = await f.open('yt:a');
      await expectLater(collect(pf.read(0, body.length - 1)), throwsA(isA<HttpException>()));
      await f.dispose();
    });

    test('recovers when a connection breaks or stalls mid-range', () async {
      video.dropAfter['ok'] = 100 * 1024;
      final f = fetcher();
      final pf = await f.open('yt:a');
      expect(await collect(pf.read(0, body.length - 1)), body);
      await f.dispose();
    });

    test('a prefetch without a reader stops at the bytes asked for', () async {
      final f = fetcher();
      await f.want('yt:a', bytes: 256 * 1024, priority: FetchPriority.intent);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final pf = f.peek('yt:a')!;
      expect(pf.have.covers(0, 256 * 1024), isTrue);
      expect(pf.have.total, 256 * 1024);
      await f.dispose();
    });

    test('stops fetching a released song once the reader is gone', () async {
      video.bytesPerSecond = 2 * 1024 * 1024;
      final f = fetcher();
      final pf = await f.open('yt:a');
      final sub = pf.read(0, body.length - 1).listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await sub.cancel();
      f.release('yt:a');
      // In-flight ranges finish; no new ones start.
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      final settled = video.requests.length;
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(video.requests.length, settled);
      expect(pf.isComplete, isFalse);
      await f.dispose();
    });

    test('first audio bytes arrive about one round trip after the request', () async {
      // 100 ms each way to YouTube, 2 MB/s per connection.
      video
        ..latency = const Duration(milliseconds: 100)
        ..bytesPerSecond = 2 * 1000 * 1000;
      final f = fetcher();
      final pf = await f.open('yt:a');
      final sw = Stopwatch()..start();
      await collect(pf.read(0, 64 * 1024 - 1));
      // One request's latency plus 64 KiB at 2 MB/s (~33 ms).
      expect(sw.elapsed, lessThan(const Duration(milliseconds: 300)));
      await f.dispose();
    });
  });
}
