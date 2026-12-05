import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../core/logging/log.dart';
import '../models.dart';

typedef StreamResolver = Future<ResolvedStream> Function(String trackId, {bool force});
typedef CacheLookup = Future<String?> Function(String trackId);
typedef CacheStored = Future<void> Function(String trackId, String path, int bytes);

/// Loopback HTTP server mpv plays from (spec 04 §6.2). Adds the client
/// headers, honours Range, fetches upstream in 1 MiB chunks (YouTube
/// throttles long single requests), re-resolves once on 403/410, and tees
/// full sequential reads into the stream cache.
class StreamProxy {
  StreamProxy({required this.resolve, required this.cacheLookup, required this.cacheStored, required this.cacheDir, http.Client? client}) : _http = client ?? http.Client();

  final StreamResolver resolve;
  final CacheLookup cacheLookup;
  final CacheStored cacheStored;
  final Directory cacheDir;
  final http.Client _http;

  HttpServer? _server;
  final String _token = List.generate(16, (_) => Random.secure().nextInt(16).toRadixString(16)).join();
  static const int chunk = 1024 * 1024;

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

    // Tee only complete sequential reads from byte 0.
    final tee = start == 0 && end == len - 1;
    final part = File('${cacheDir.path}/${_safe(trackId)}.${stream.extension}.part');
    final sink = tee ? part.openWrite() : null;
    var written = 0;
    var pos = start;
    var reResolved = false;
    try {
      while (pos <= end) {
        final chunkEnd = min(pos + chunk - 1, end);
        final upstream = await _fetch(stream, pos, chunkEnd);
        if (upstream.statusCode == 403 || upstream.statusCode == 410) {
          await upstream.stream.drain<void>();
          if (reResolved) throw HttpException('upstream ${upstream.statusCode}');
          reResolved = true;
          stream = await resolve(trackId, force: true);
          continue;
        }
        if (upstream.statusCode >= 400) {
          await upstream.stream.drain<void>();
          throw HttpException('upstream ${upstream.statusCode}');
        }
        await for (final bytes in upstream.stream) {
          res.add(bytes);
          sink?.add(bytes);
          written += bytes.length;
          pos += bytes.length;
        }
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
      rethrow;
    }
  }

  Future<http.StreamedResponse> _fetch(ResolvedStream s, int from, int to) {
    final uri = Uri.parse(s.url);
    final withRange = uri.replace(queryParameters: {...uri.queryParameters, 'range': '$from-$to'});
    final req = http.Request('GET', withRange)..headers.addAll({'User-Agent': s.userAgent, 'Accept': '*/*', 'Accept-Encoding': 'identity'});
    return _http.send(req).timeout(const Duration(seconds: 20));
  }

  Future<int> _probeLength(ResolvedStream s) async {
    final res = await _http.head(Uri.parse(s.url), headers: {'User-Agent': s.userAgent});
    final l = int.tryParse(res.headers['content-length'] ?? '');
    if (l == null) throw const HttpException('unknown content length');
    return l;
  }

  /// Fetches the first [bytes] of a track so the next song starts at once
  /// (spec 04 §6 step 4). Errors are ignored.
  Future<void> prebuffer(String trackId, {int bytes = 512 * 1024}) async {
    try {
      if (await cacheLookup(trackId) != null) return;
      final s = await resolve(trackId);
      final res = await _fetch(s, 0, bytes - 1);
      await res.stream.drain<void>();
    } on Object catch (e) {
      Log.d('proxy', 'prebuffer $trackId skipped: $e');
    }
  }

  static String _safe(String id) => id.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
}
