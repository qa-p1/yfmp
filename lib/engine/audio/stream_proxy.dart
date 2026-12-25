import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../core/logging/log.dart';
import 'stream_fetcher.dart';

export 'stream_fetcher.dart' show CacheStored, FetchPriority, StreamResolver;

typedef CacheLookup = Future<String?> Function(String trackId);

/// Loopback HTTP server mpv plays from (spec 04 §6.2). Cached songs are
/// served from disk; everything else comes from the [StreamFetcher], which
/// fetches each song once in parallel ranges and hands out bytes as they
/// land.
class StreamProxy {
  StreamProxy({required StreamResolver resolve, required this.cacheLookup, required CacheStored cacheStored, required this.cacheDir, http.Client? client})
    : fetcher = StreamFetcher(resolve: resolve, cacheDir: cacheDir, cacheStored: cacheStored, client: client);

  final CacheLookup cacheLookup;
  final Directory cacheDir;
  final StreamFetcher fetcher;

  HttpServer? _server;
  final String _token = List.generate(16, (_) => Random.secure().nextInt(16).toRadixString(16)).join();

  Future<void> start() async {
    if (_server != null) return;
    await cacheDir.create(recursive: true);
    await fetcher.cleanStaleParts();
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
    await fetcher.dispose();
  }

  Future<void> _handle(HttpRequest req) async {
    // It fails too when the player hangs up, which happens at every skip.
    req.response.done.ignore();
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
    final pf = await fetcher.open(trackId);
    final len = pf.length;
    final r = _range(req);
    final start = r?.$1 ?? 0;
    final end = min(r?.$2 ?? (len - 1), len - 1);
    final res = req.response
      ..headers.set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..headers.contentType = ContentType.parse(pf.mimeType.split(';').first);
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
    try {
      // addStream applies the socket's backpressure, and cancels the read
      // when mpv hangs up (every seek and skip).
      await res.addStream(pf.read(start, end));
      await res.close();
    } on Object catch (e) {
      Log.d('proxy', '$trackId read ended early: $e');
      try {
        // Headers are out; dropping the socket tells mpv the body is short.
        (await res.detachSocket(writeHeaders: false)).destroy();
      } on Object {
        // Already gone.
      }
    }
  }

  /// Resolves the song and starts fetching it: the first [bytes] (or the
  /// whole song with `null`) at [priority]. Errors are ignored.
  Future<void> prebuffer(String trackId, {int? bytes, FetchPriority priority = FetchPriority.next}) async {
    try {
      if (await cacheLookup(trackId) != null) return;
      await fetcher.want(trackId, bytes: bytes, priority: priority);
    } on Object catch (e) {
      Log.d('proxy', 'prebuffer $trackId skipped: $e');
    }
  }
}
