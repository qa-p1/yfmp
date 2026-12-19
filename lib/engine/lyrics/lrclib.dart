import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/logging/log.dart';

/// lrclib.net client (spec 04 §9; ranking ported from ANM lyrics_service).
class LrcLib {
  LrcLib({required this.userAgent, http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;
  final String userAgent;

  static final _cleanTitle = RegExp(r'\s+[\(\[](official|lyrics?|audio|video|visualizer|remaster(ed)?)[^\)\]]*[\)\]]\s*$', caseSensitive: false);

  static String cleanTitle(String t) => t.replaceAll(_cleanTitle, '').trim();

  /// Returns LRC text when synced lyrics exist, else plain text, else null.
  /// Throws [LyricsUnreachable] when nothing was found because lrclib
  /// couldn't be reached, so that isn't remembered as "no lyrics".
  Future<String?> find({required String title, required String artist, String? album, int? durationSec}) async {
    final found = await _find(title: title, artist: artist, album: album, durationSec: durationSec);
    if (found == null && _failed) throw const LyricsUnreachable();
    return found;
  }

  var _failed = false;

  Future<String?> _find({required String title, required String artist, String? album, int? durationSec}) async {
    _failed = false;
    final track = cleanTitle(title);
    final exact = {'track_name': track, 'artist_name': artist, if (durationSec != null) 'duration': '$durationSec'};
    for (final params in [
      if (album != null && album.isNotEmpty) {...exact, 'album_name': album},
      exact,
    ]) {
      final payload = await _get('get', params);
      if (payload is Map) {
        final l = _lyricsFrom(payload.cast());
        if (l != null) return l;
      }
    }
    final results = await _get('search', {'track_name': track, 'artist_name': artist});
    if (results is! List) return null;
    final candidates =
        [
          for (final r in results)
            if (r is Map && _lyricsFrom(r.cast()) != null) r.cast<String, Object?>(),
        ].where((r) {
          final len = r['duration'];
          return durationSec == null || len is! num || (len - durationSec).abs() <= 10;
        }).toList();
    if (candidates.isEmpty) return null;
    double gap(Map<String, Object?> r) {
      final len = r['duration'];
      return durationSec != null && len is num ? (len - durationSec).abs().toDouble() : 0;
    }

    int score(Map<String, Object?> r) => (gap(r) <= 3 ? 4 : 0) + ((r['syncedLyrics'] as String?)?.trim().isNotEmpty == true ? 2 : 0);
    candidates.sort((a, b) {
      final s = score(b).compareTo(score(a));
      return s != 0 ? s : gap(a).compareTo(gap(b));
    });
    return _lyricsFrom(candidates.first);
  }

  static String? _lyricsFrom(Map<String, Object?> p) {
    for (final k in const ['syncedLyrics', 'plainLyrics']) {
      final v = p[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  Future<Object?> _get(String endpoint, Map<String, String> params) async {
    try {
      final res = await _http.get(Uri.https('lrclib.net', '/api/$endpoint', params), headers: {'Accept': 'application/json', 'User-Agent': userAgent}).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        // 404 is lrclib's "no such song"; anything else means it's down.
        if (res.statusCode != 404) _failed = true;
        return null;
      }
      return jsonDecode(utf8.decode(res.bodyBytes));
    } on Object catch (e) {
      Log.i('lyrics', 'lrclib $endpoint failed: $e');
      _failed = true;
      return null;
    }
  }
}

/// lrclib couldn't be reached (offline, timed out or down).
class LyricsUnreachable implements Exception {
  const LyricsUnreachable();
}
