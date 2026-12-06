import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../core/logging/log.dart';
import '../models.dart';
import '../youtube/playback_resolver.dart';

typedef StreamResolver = Future<ResolvedStream> Function(String trackId, {ResolvedStream? rejected});
typedef CacheLookup = Future<String?> Function(String trackId);
typedef CacheStored = Future<void> Function(String trackId, String path, int bytes);

/// Loopback HTTP server mpv plays from (spec 04 §6.2). Adds the client
/// headers, honours Range, fetches upstream in ranged chunks (YouTube
/// throttles long single requests), re-resolves on 403/410 with another
/// client, stops when mpv hangs up, and tees full sequential reads into the
/// stream cache.
class StreamProxy {
  StreamProxy({required this.resolve, required this.cacheLookup, required this.cacheStored, required this.cacheDir, http.Client? client}) : _http = client ?? http.Client();

  final StreamResolver resolve;
  final CacheLookup cacheLookup;
  final CacheStored cacheStored;
  final Directory cacheDir;
  final http.Client _http;

  HttpServer? _server;
  final String _token = List.generate(16, (_) => Random.secure().nextInt(16).toRadixString(16)).join();
  static const int firstChunk = 512 * 1024;
  static const int chunk = 4 * 1024 * 1024;

  Future<void> start() async {
    if (_server != null) return;
    await cacheDir.create(recursive: true);
    final s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    s.autoCompress = false;
    s.listen(_handle, onError: (Object e) => Log.w('proxy', 'server error', e));
    _server = s;
    Log.i('proxy', 'listening on ${s.port}');
  }

  Uri urlFor(String trackId) => Uri.parse('http://127.0.0.1:${_server!.port}/$_token/stream/${Uri.encodeComponent(trackId)}');

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<void> _handle(HttpRequest req) async {
    final seg = req.uri.pathSegments;
    if (seg.length != 3 || seg[0] != _token || seg[1] != 'stream') {
      req.response.statusCode = HttpStatus.notFound;
      await req.response.close();
      return;
    }
    final trackId = Uri.decodeComponent(seg[2]);
    try {
      final cached = await cacheLookup(trackId);
      if (cached != null && File(cached).existsSync()) {
        await _serveFile(req, File(cached));
        return;
      }
      await _serveRemote(req, trackId);
    } on Object catch (e) {
      Log.w('proxy', 'request for $trackId failed', e);
      try {
        req.response.statusCode = HttpStatus.badGateway;
        await req.response.close();
      } on Object {
        // Client already gone.
      }
    }
  }

  (int, int?)? _range(HttpRequest req) {
    final h = req.headers.value(HttpHeaders.rangeHeader);
    if (h == null) return null;
    final m = RegExp(r'bytes=(\d*)-(\d*)').firstMatch(h);
    if (m == null) return null;
    final start = int.tryParse(m.group(1)!) ?? 0;
    final end = int.tryParse(m.group(2)!);
    return (start, end);
  }

  String _mime(String path) => path.endsWith('.webm') ? 'audio/webm' : 'audio/mp4';

  Future<void> _serveFile(HttpRequest req, File f) async {
    final len = await f.length();
    final r = _range(req);
    final res = req.response
      ..headers.set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..headers.contentType = ContentType.parse(_mime(f.path));
    var start = 0;
    var end = len - 1;
    if (r != null) {
      start = r.$1;
      end = min(r.$2 ?? len - 1, len - 1);
      if (start >= len) {
        res.statusCode = HttpStatus.requestedRangeNotSatisfiable;
        await res.close();
        return;
      }
      res
        ..statusCode = HttpStatus.partialContent
        ..headers.set(HttpHeaders.contentRangeHeader, 'bytes $start-$end/$len');
    }
    res.contentLength = end - start + 1;
    if (req.method == 'HEAD') {
      await res.close();
      return;
    }
    await res.addStream(f.openRead(start, end + 1));
    await res.close();
  }

  Future<void> _serveRemote(HttpRequest req, String trackId) async {
    var stream = await resolve(trackId);
    final len = stream.contentLength ?? await _probeLength(stream);
    final r = _range(req);
    final start = r?.$1 ?? 0;
    final end = min(r?.$2 ?? (len - 1), len - 1);
    final res = req.response
      ..headers.set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..headers.contentType = ContentType.parse(stream.mimeType.split(';').first);
    if (start >= len) {
      res
        ..statusCode = HttpStatus.requestedRangeNotSatisfiable
        ..headers.set(HttpHeaders.contentRangeHeader, 'bytes */$len');
      await res.close();
      return;
    }
    if (r != null) {
      res
        ..statusCode = HttpStatus.partialContent
        ..headers.set(HttpHeaders.contentRangeHeader, 'bytes $start-$end/$len');
    }
    res.contentLength = end - start + 1;
    if (req.method == 'HEAD') {
      await res.close();
      return;
    }

    // mpv drops the connection on every seek or skip. Stop fetching then,
    // or each seek leaves a whole-song download running in the background.
    var clientGone = false;
    unawaited(res.done.then((_) => clientGone = true, onError: (Object _) => clientGone = true));

    // Tee only complete sequential reads from byte 0.
    final tee = start == 0 && end == len - 1;
    final part = File('${cacheDir.path}/${_safe(trackId)}.${stream.extension}.part');
    final sink = tee ? part.openWrite() : null;
    var written = 0;
    var pos = start;
    var rejections = 0;
    var hiccups = 0;
    try {
      while (pos <= end && !clientGone) {
        // Small first chunk so playback starts fast, larger ones after.
        final size = pos == start ? firstChunk : chunk;
        final chunkEnd = min(pos + size - 1, end);
        final http.StreamedResponse upstream;
        try {
          upstream = await _fetch(stream, pos, chunkEnd);
        } on Object {
          if (++hiccups > 3 || clientGone) rethrow;
          await Future<void>.delayed(Duration(milliseconds: 300 * hiccups));
          continue;
        }
        if (upstream.statusCode == 403 || upstream.statusCode == 410) {
          await upstream.stream.drain<void>();
          if (++rejections > 2) throw HttpException('upstream ${upstream.statusCode}');
          stream = await resolve(trackId, rejected: stream);
          continue;
        }
        if (upstream.statusCode >= 400) {
          await upstream.stream.drain<void>();
          throw HttpException('upstream ${upstream.statusCode}');
        }
        // addStream applies the socket's backpressure: when mpv's cache is
        // full and it stops reading, we stop pulling from YouTube too.
        var upstreamFailed = false;
        var upstreamDone = false;
        final before = pos;
        try {
          await res.addStream(
            upstream.stream.transform(
              StreamTransformer<List<int>, List<int>>.fromHandlers(
                handleData: (bytes, out) {
                  sink?.add(bytes);
                  written += bytes.length;
                  pos += bytes.length;
                  out.add(bytes);
                },
                handleError: (e, st, out) {
                  upstreamFailed = true;
                  out.addError(e, st);
                },
                handleDone: (out) {
                  upstreamDone = true;
                  out.close();
                },
              ),
            ),
          );
          // addStream also returns normally when the socket closes: it just
          // cancels our upstream. Only a chunk that really ended counts.
          if (!upstreamDone) {
            clientGone = true;
            break;
          }
          if (pos == before) {
            // An empty 200 would otherwise loop on the same offset forever.
            if (++hiccups > 3) throw const HttpException('upstream sent no data');
            await Future<void>.delayed(Duration(milliseconds: 300 * hiccups));
          }
        } on Object {
          // Errors not from YouTube come from the socket: mpv hung up.
          if (!upstreamFailed) {
            clientGone = true;
            break;
          }
          // Upstream hiccup mid-chunk: resume from [pos] with a fresh request.
          if (++hiccups > 3) rethrow;
          await Future<void>.delayed(Duration(milliseconds: 300 * hiccups));
        }
      }
      if (clientGone) {
        await sink?.close();
        if (part.existsSync()) await part.delete();
        return;
      }
      await res.close();
      if (sink != null) {
        await sink.close();
        if (written == len) {
          final done = File(part.path.substring(0, part.path.length - 5));
          await part.rename(done.path);
          await cacheStored(trackId, done.path, len);
        } else if (part.existsSync()) {
          await part.delete();
        }
      }
    } on Object {
      await sink?.close();
      if (part.existsSync()) await part.delete();
      if (clientGone) return;
      rethrow;
    }
  }

  Future<http.StreamedResponse> _fetch(ResolvedStream s, int from, int to) {
    final uri = Uri.parse(s.url);
    final withRange = uri.replace(queryParameters: {...uri.queryParameters, 'range': '$from-$to'});
    final req = http.Request('GET', withRange)..headers.addAll(streamHeaders(s.userAgent));
    return _http.send(req).timeout(const Duration(seconds: 20));
  }

  Future<int> _probeLength(ResolvedStream s) async {
    final res = await _http.head(Uri.parse(s.url), headers: streamHeaders(s.userAgent));
    final l = int.tryParse(res.headers['content-length'] ?? '');
    if (l == null) throw const HttpException('unknown content length');
    return l;
  }

  /// Resolves (and probes) the next track ahead of time so it starts at
  /// once (spec 04 §6 step 4). Errors are ignored.
  Future<void> prebuffer(String trackId) async {
    try {
      if (await cacheLookup(trackId) != null) return;
      await resolve(trackId);
    } on Object catch (e) {
      Log.d('proxy', 'prebuffer $trackId skipped: $e');
    }
  }

  static String _safe(String id) => id.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
}
