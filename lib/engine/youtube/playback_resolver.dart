import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../core/logging/log.dart';
import '../models.dart';
import 'clients.dart';
import 'parsing/nav.dart';
import 'transport.dart';

enum StreamQuality { high, normal, low }

/// Resolves a playable audio stream (port of ANM `client.py` playback;
/// spec 04 §6.1). Tries the configured player clients in order; no yt-dlp.
///
/// A `player` response saying OK is not enough: YouTube often hands out
/// URLs that serve the first ~1 MiB and then answer 403 because a PO token
/// is missing. Every URL is therefore probed at several byte offsets before
/// it is trusted, and a client whose URLs get rejected is demoted for a
/// while so the next track does not waste a round trip on it.
class PlaybackResolver {
  PlaybackResolver(this.it, {http.Client? httpClient}) : _http = httpClient ?? http.Client();
  final InnerTube it;
  final http.Client _http;

  final _demotedUntil = <String, DateTime>{};
  static const _demoteFor = Duration(minutes: 15);
  static const _probeTimeout = Duration(seconds: 8);

  /// Marks [clientName] as unreliable (its URL was rejected mid-stream).
  void reportRejected(String clientName) {
    _demotedUntil[clientName] = DateTime.now().add(_demoteFor);
    Log.w('resolve', '$clientName demoted after upstream rejection');
  }

  bool _demoted(String name) => _demotedUntil[name]?.isAfter(DateTime.now()) ?? false;

  /// Healthy clients first, demoted ones last (still tried as a fallback).
  List<YtClient> get _order {
    final all = it.clients.playerClients;
    return [...all.where((c) => !_demoted(c.name)), ...all.where((c) => _demoted(c.name))];
  }

  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high}) async {
    AppFailure? last;
    for (final client in _order) {
      try {
        final raw = await it.player(videoId, client);
        final status = asMap(raw['playabilityStatus']);
        final s = status?['status'] as String?;
        if (s != 'OK') {
          final reason = (status?['reason'] as String?) ?? s ?? 'unknown';
          final lower = reason.toLowerCase();
          final f = lower.contains('country') || lower.contains('region') ? RegionBlockedFailure(reason) : UnplayableFailure('${client.name}: $reason');
          // Keep the most telling reason: a region block beats a generic one.
          if (last is! RegionBlockedFailure) last = f;
          continue;
        }
        final fmt = selectAudioFormat(raw, quality);
        if (fmt == null) {
          last ??= UnplayableFailure('${client.name}: no direct audio url');
          continue;
        }
        final url = fmt['url']! as String;
        final contentLength = int.tryParse('${fmt['contentLength'] ?? ''}');
        if (!await _probe(url, client.userAgent, contentLength)) {
          Log.w('resolve', '${client.name} url rejected for $videoId');
          _demotedUntil[client.name] = DateTime.now().add(_demoteFor);
          last = UnplayableFailure('${client.name}: stream rejected');
          continue;
        }
        _demotedUntil.remove(client.name);
        final expire = int.tryParse(Uri.parse(url).queryParameters['expire'] ?? '');
        final loud = dig(raw, ['playerConfig', 'audioConfig', 'loudnessDb']);
        final lengthSec = int.tryParse('${dig(raw, ['videoDetails', 'lengthSeconds']) ?? ''}');
        return ResolvedStream(
          url: url,
          client: client.name,
          itag: (fmt['itag'] as num?)?.toInt() ?? 0,
          mimeType: fmt['mimeType'] as String? ?? 'audio/mp4',
          bitrate: (fmt['bitrate'] as num?)?.toInt() ?? 0,
          contentLength: contentLength,
          expiresAt: expire == null ? DateTime.now().add(const Duration(hours: 5)) : DateTime.fromMillisecondsSinceEpoch(expire * 1000),
          userAgent: client.userAgent,
          loudnessDb: loud is num ? loud.toDouble() : null,
          durationMs: lengthSec == null ? null : lengthSec * 1000,
        );
      } on AppFailure catch (e) {
        Log.w('resolve', '${client.name} failed for $videoId', e);
        if (e is OfflineFailure) rethrow;
        last ??= e;
      }
    }
    throw last ?? const UnplayableFailure('no clients');
  }

  /// Fetches two bytes at the start, 1 MiB and 3 MiB (ANM
  /// `validate_stream_spans`). PO-token enforcement kicks in after the first
  /// chunk, so probing only byte 0 would accept URLs that die mid-song.
  Future<bool> _probe(String url, String userAgent, int? length) async {
    final starts = <int>[0];
    if (length == null || length > 1200000) starts.add(1048576);
    if (length == null || length > 3300000) starts.add(3145728);
    final base = Uri.parse(url);
    Future<bool> one(int start) async {
      try {
        final req = http.Request('GET', base.replace(queryParameters: {...base.queryParameters, 'range': '$start-${start + 1}'}))..headers.addAll(streamHeaders(userAgent));
        final res = await _http.send(req).timeout(_probeTimeout);
        await res.stream.drain<void>();
        // A range past the end of a short file answers 416; that's fine.
        return res.statusCode == 200 || res.statusCode == 206 || (length == null && res.statusCode == 416);
      } on TimeoutException {
        return false;
      } on SocketException {
        rethrow;
      } on Object {
        return false;
      }
    }

    try {
      final results = await Future.wait(starts.map(one));
      return results.every((ok) => ok);
    } on SocketException catch (e) {
      throw OfflineFailure(e.message);
    }
  }
}

/// Headers for googlevideo requests (ANM `stream_request_headers`).
Map<String, String> streamHeaders(String userAgent) => {'User-Agent': userAgent, 'Accept': '*/*', 'Accept-Encoding': 'identity'};

/// Chooses an audio-only adaptive format for [quality] (spec 04 §6.1):
/// High = best quality (Opus preferred), Normal = ≤128 kb/s, Low = lowest.
/// Only formats with a plain `url` qualify; ciphered ones need a JS solver.
Map<String, Object?>? selectAudioFormat(Map<String, Object?> player, StreamQuality quality) {
  final formats = [
    for (final f in asList(dig(player, ['streamingData', 'adaptiveFormats'])))
      if (asMap(f) case final m? when (m['mimeType'] as String? ?? '').startsWith('audio/') && m['url'] is String) m,
  ];
  if (formats.isEmpty) return null;
  int bitrate(J f) => (f['bitrate'] as num?)?.toInt() ?? 0;
  int codec(J f) {
    final m = f['mimeType'] as String? ?? '';
    return m.contains('opus') ? 2 : (m.contains('mp4a') ? 1 : 0);
  }

  int q(J f) => switch (f['audioQuality']) {
    'AUDIO_QUALITY_HIGH' => 3,
    'AUDIO_QUALITY_MEDIUM' => 2,
    'AUDIO_QUALITY_LOW' => 1,
    _ => 0,
  };
  // Prefer non-DRC tracks (YouTube marks dynamic-range-compressed variants).
  final plain = formats.where((f) => f['isDrc'] != true).toList();
  final pool = plain.isEmpty ? formats : plain;
  int cmp(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return 0;
  }

  J best(List<J> l, List<int> Function(J) key) => l.reduce((a, b) => cmp(key(a), key(b)) >= 0 ? a : b);
  switch (quality) {
    case StreamQuality.high:
      return best(pool, (f) => [q(f), codec(f), bitrate(f)]);
    case StreamQuality.normal:
      final capped = pool.where((f) => bitrate(f) <= 140000).toList();
      return best(capped.isEmpty ? pool : capped, (f) => [bitrate(f), codec(f)]);
    case StreamQuality.low:
      return best(pool, (f) => [-bitrate(f), codec(f)]);
  }
}
