// Live check of stream resolution against YouTube (not run in CI: it needs
// the network and YouTube changes under us).
//
// For each video id: resolves with the app's PlaybackResolver (which probes
// byte ranges itself), then reads the whole file in ranged chunks the way
// the stream proxy does, and reports the client used and the throughput.
//
// Usage: dart run tool/probe_streams.dart [videoId ...]
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:yfmp/engine/youtube/playback_resolver.dart';
import 'package:yfmp/engine/youtube/transport.dart';

Future<void> main(List<String> args) async {
  final ids = args.isNotEmpty ? args : const ['CEbB9kdu8ng', 'DJ4v8fUcTvA', 'aAkMkVFwAoo', 'ge4M2dVBgTw', 'kAw9xGI8vgk'];
  final it = InnerTube();
  final resolver = PlaybackResolver(it);
  final client = http.Client();
  var ok = 0;
  for (final id in ids) {
    final sw = Stopwatch()..start();
    try {
      final s = await resolver.resolve(id);
      final resolvedMs = sw.elapsedMilliseconds;
      final total = s.contentLength ?? 0;
      var pos = 0;
      const chunk = 4 * 1024 * 1024;
      // Large files: read the first 12 MiB only.
      final until = total > 12 * chunk ~/ 4 ? 12 * 1024 * 1024 : total;
      while (pos < until) {
        final end = (pos + chunk - 1).clamp(0, total - 1);
        final u = Uri.parse(s.url);
        final req = http.Request('GET', u.replace(queryParameters: {...u.queryParameters, 'range': '$pos-$end'}))..headers.addAll(streamHeaders(s.userAgent));
        final res = await client.send(req);
        if (res.statusCode != 200 && res.statusCode != 206) {
          await res.stream.drain<void>();
          throw HttpException('HTTP ${res.statusCode} at byte $pos');
        }
        await for (final b in res.stream) {
          pos += b.length;
        }
      }
      final secs = sw.elapsedMilliseconds / 1000;
      stdout.writeln('OK   $id  ${s.client.padRight(10)} itag ${s.itag}  resolve ${resolvedMs}ms  read ${(pos / 1e6).toStringAsFixed(1)} MB in ${secs.toStringAsFixed(1)} s');
      ok++;
    } on Object catch (e) {
      stdout.writeln('FAIL $id  $e');
    }
  }
  stdout.writeln('$ok/${ids.length} playable');
  client.close();
  it.close();
  exit(ok == ids.length ? 0 : 1);
}
