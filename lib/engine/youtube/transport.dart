import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../core/logging/log.dart';
import 'clients.dart';

const _apiBase = 'https://music.youtube.com/youtubei/v1/';
const _origin = 'https://music.youtube.com';

/// InnerTube transport: JSON POSTs with client context, visitor data,
/// retries for idempotent calls (spec 05 §4.1, §4.4).
class InnerTube {
  InnerTube({http.Client? httpClient, this.clients = YtClients.defaults, this.gl = 'US', this.hl = 'en', this.visitorData, this.onVisitorData}) : _http = httpClient ?? http.Client();

  final http.Client _http;
  YtClients clients;
  String gl;
  String hl;
  String? visitorData;
  String? _apiKey;
  final void Function(String visitorData)? onVisitorData;
  Future<void>? _bootstrap;

  static const _timeout = Duration(seconds: 20);

  /// Reads `ytcfg` from the web page once for visitor data, API key and the
  /// current WEB_REMIX version. Failures fall back to the defaults.
  Future<void> ensureBootstrapped() => _bootstrap ??= _doBootstrap();

  Future<void> _doBootstrap() async {
    try {
      final res = await _http.get(Uri.parse(_origin), headers: {'User-Agent': webUserAgent, 'Referer': '$_origin/'}).timeout(_timeout);
      if (res.statusCode != 200) return;
      final html = res.body;
      String? field(String key) => RegExp('"$key":"([^"]+)"').firstMatch(html)?.group(1);
      _apiKey = field('INNERTUBE_API_KEY');
      final version = field('INNERTUBE_CONTEXT_CLIENT_VERSION');
      if (version != null && RegExp(r'^[0-9.]+$').hasMatch(version)) {
        clients = clients.copyWith(webRemix: clients.webRemix.copyWith(version: version));
      }
      final vd = field('VISITOR_DATA');
      if (vd != null && visitorData == null) {
        visitorData = vd;
        onVisitorData?.call(vd);
      }
    } on Object catch (e) {
      Log.w('yt', 'bootstrap failed, using defaults', e);
    }
  }

  Map<String, String> _headers(YtClient c) => {
    'Accept': 'application/json',
    'Accept-Language': '$hl,en;q=0.9',
    'Content-Type': 'application/json',
    'Origin': _origin,
    'Referer': '$_origin/',
    'User-Agent': c.userAgent,
    'X-Goog-Api-Format-Version': '1',
    'X-Origin': _origin,
    'X-YouTube-Client-Name': c.id,
    'X-YouTube-Client-Version': c.version,
    'X-Goog-Visitor-Id': ?visitorData,
  };

  Future<Map<String, Object?>> post(String endpoint, Map<String, Object?> body, {YtClient? client, Map<String, String>? query, bool retry = true}) async {
    final c = client ?? clients.webRemix;
    // Player clients only need visitor data from the web page. Once that's
    // known (it's persisted), a play never waits for the page download.
    if (c.name == 'WEB_REMIX' || visitorData == null) {
      await ensureBootstrapped();
    } else {
      unawaited(ensureBootstrapped());
    }
    final payload = <String, Object?>{
      'context': {'client': c.context(gl: gl, hl: hl, visitorData: visitorData), 'user': <String, Object?>{}},
      ...body,
    }..removeWhere((_, v) => v == null);
    final uri = Uri.parse('$_apiBase$endpoint').replace(queryParameters: {'prettyPrint': 'false', if (_apiKey != null && c.name == 'WEB_REMIX') 'key': _apiKey, ...?query});
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final res = await _http.post(uri, headers: _headers(c), body: jsonEncode(payload)).timeout(_timeout);
        if (res.statusCode == 200) {
          final decoded = jsonDecode(utf8.decode(res.bodyBytes));
          if (decoded is! Map<String, Object?>) {
            throw const YoutubeChangedFailure('non-object response');
          }
          final vd = _findVisitorData(decoded);
          if (vd != null && vd != visitorData) {
            visitorData = vd;
            onVisitorData?.call(vd);
          }
          return decoded;
        }
        if (res.statusCode == 404) throw NotFoundFailure('$endpoint 404');
        final transient = res.statusCode == 429 || res.statusCode >= 500;
        if (transient && retry && attempt <= 2) {
          await Future<void>.delayed(Duration(milliseconds: attempt == 1 ? 400 : 1600));
          continue;
        }
        if (res.statusCode == 400) {
          throw YoutubeChangedFailure('$endpoint 400');
        }
        throw NetworkFailure('$endpoint ${res.statusCode}');
      } on SocketException catch (e) {
        if (retry && attempt <= 2) {
          await Future<void>.delayed(Duration(milliseconds: attempt == 1 ? 400 : 1600));
          continue;
        }
        throw OfflineFailure(e.message);
      } on TimeoutException {
        if (retry && attempt <= 2) continue;
        throw NetworkFailure('$endpoint timeout');
      } on http.ClientException catch (e) {
        if (retry && attempt <= 2) continue;
        throw NetworkFailure(e.message);
      }
    }
  }

  static String? _findVisitorData(Map<String, Object?> r) {
    final ctx = r['responseContext'];
    if (ctx is Map && ctx['visitorData'] is String) return ctx['visitorData']! as String;
    return null;
  }

  Future<Map<String, Object?>> browse({String? browseId, String? params, String? continuation, Map<String, Object?>? formData}) =>
      post('browse', {'browseId': browseId, 'params': params, 'formData': formData}, query: continuation == null ? null : {'continuation': continuation, 'ctoken': continuation, 'type': 'next'});

  Future<Map<String, Object?>> search(String? query, {String? params, String? continuation}) =>
      post('search', {'query': query, 'params': params}, query: continuation == null ? null : {'continuation': continuation, 'ctoken': continuation, 'type': 'next'});

  Future<Map<String, Object?>> next({String? videoId, String? playlistId, String? params, String? continuation}) =>
      post('next', {'videoId': videoId, 'playlistId': playlistId, 'params': params, 'continuation': continuation, 'enablePersistentPlaylistPanel': true, 'isAudioOnly': true});

  Future<Map<String, Object?>> player(String videoId, YtClient client) => post('player', {'videoId': videoId, 'contentCheckOk': true, 'racyCheckOk': true}, client: client);

  Future<Map<String, Object?>> suggestions(String input) => post('music/get_search_suggestions', {'input': input});

  void close() => _http.close();
}
