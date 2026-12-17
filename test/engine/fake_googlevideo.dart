import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:yfmp/engine/models.dart';

/// A fake googlevideo server for streaming tests. Serves [body] honouring
/// `&range=a-b`, with optional per-request [latency] and a per-request
/// [bytesPerSecond] cap (YouTube throttles each connection, not the sum).
///
/// URLs whose `id` is in [dieAfter] answer 403 for ranges starting at or
/// past that byte (PO-token enforcement after the first chunk). Ids in
/// [dropAfter] cut the connection once that many bytes of a response went
/// out, once per id.
class FakeGoogleVideo {
  FakeGoogleVideo(this.body, {this.latency = Duration.zero, this.bytesPerSecond});
  final Uint8List body;
  Duration latency;
  int? bytesPerSecond;
  final dieAfter = <String, int>{};
  final dropAfter = <String, int>{};
  final requests = <(String, int, int)>[];
  int _open = 0;
  int maxConcurrent = 0;
  late HttpServer server;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(_handle);
  }

  Future<void> close() => server.close(force: true);

  int get openRequests => _open;

  Future<void> _handle(HttpRequest req) async {
    _open++;
    maxConcurrent = max(maxConcurrent, _open);
    try {
      final id = req.uri.queryParameters['id']!;
      final range = (req.uri.queryParameters['range'] ?? '0-${body.length - 1}').split('-').map(int.parse).toList();
      requests.add((id, range[0], range[1]));
      if (latency > Duration.zero) await Future<void>.delayed(latency);
      final limit = dieAfter[id];
      if (limit != null && range[0] >= limit) {
        req.response.statusCode = 403;
        await req.response.close();
        return;
      }
      final end = min(range[1], body.length - 1);
      req.response.contentLength = end - range[0] + 1;
      final drop = dropAfter.remove(id);
      const piece = 16 * 1024;
      var sent = 0;
      for (var pos = range[0]; pos <= end; pos += piece) {
        final upto = min(pos + piece, end + 1);
        if (drop != null && sent + (upto - pos) > drop) {
          (await req.response.detachSocket(writeHeaders: false)).destroy();
          return;
        }
        req.response.add(body.sublist(pos, upto));
        sent += upto - pos;
        final bps = bytesPerSecond;
        if (bps != null) {
          await req.response.flush();
          await Future<void>.delayed(Duration(microseconds: (upto - pos) * 1000000 ~/ bps));
        }
      }
      await req.response.close();
    } on Object {
      // Client went away.
    } finally {
      _open--;
    }
  }

  String url(String id) => 'http://127.0.0.1:${server.port}/videoplayback?id=$id&expire=9999999999';

  ResolvedStream stream(String id, {String client = 'VISIONOS', int? length, int itag = 251}) => ResolvedStream(
    url: url(id),
    client: client,
    itag: itag,
    mimeType: 'audio/webm; codecs="opus"',
    bitrate: 160000,
    contentLength: length ?? body.length,
    expiresAt: DateTime.now().add(const Duration(hours: 6)),
    userAgent: 'test',
  );
}

Uint8List songBytes(int length, {int seed = 7}) {
  final r = Random(seed);
  return Uint8List.fromList(List.generate(length, (_) => r.nextInt(256)));
}

Future<Uint8List> collect(Stream<List<int>> s) async {
  final b = BytesBuilder(copy: false);
  await s.forEach(b.add);
  return b.takeBytes();
}
