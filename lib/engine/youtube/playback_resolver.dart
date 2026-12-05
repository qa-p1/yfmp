import '../../core/errors/app_failure.dart';
import '../../core/logging/log.dart';
import '../models.dart';
import 'parsing/nav.dart';
import 'transport.dart';

enum StreamQuality { high, normal, low }

/// Resolves a playable audio stream (port of ANM `playback.py`; spec 04
/// §6.1). Tries the configured player clients in order; no yt-dlp.
class PlaybackResolver {
  PlaybackResolver(this.it);
  final InnerTube it;

  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high}) async {
    AppFailure? last;
    for (final client in it.clients.playerClients) {
      try {
        final raw = await it.player(videoId, client);
        final status = asMap(raw['playabilityStatus']);
        final s = status?['status'] as String?;
        if (s != 'OK') {
          final reason = (status?['reason'] as String?) ?? s ?? 'unknown';
          last = reason.toLowerCase().contains('country') || reason.toLowerCase().contains('region') ? RegionBlockedFailure(reason) : UnplayableFailure('${client.name}: $reason');
          continue;
        }
        final fmt = selectAudioFormat(raw, quality);
        if (fmt == null || fmt['url'] is! String) {
          last = UnplayableFailure('${client.name}: no direct audio url');
          continue;
        }
        final url = fmt['url']! as String;
        final expire = int.tryParse(Uri.parse(url).queryParameters['expire'] ?? '');
        final loud = dig(raw, ['playerConfig', 'audioConfig', 'loudnessDb']);
        final lengthSec = int.tryParse('${dig(raw, ['videoDetails', 'lengthSeconds']) ?? ''}');
        return ResolvedStream(
          url: url,
          client: client.name,
          itag: (fmt['itag'] as num?)?.toInt() ?? 0,
          mimeType: fmt['mimeType'] as String? ?? 'audio/mp4',
          bitrate: (fmt['bitrate'] as num?)?.toInt() ?? 0,
          contentLength: int.tryParse('${fmt['contentLength'] ?? ''}'),
          expiresAt: expire == null ? DateTime.now().add(const Duration(hours: 5)) : DateTime.fromMillisecondsSinceEpoch(expire * 1000),
          userAgent: client.userAgent,
          loudnessDb: loud is num ? loud.toDouble() : null,
          durationMs: lengthSec == null ? null : lengthSec * 1000,
        );
      } on AppFailure catch (e) {
        Log.w('resolve', '${client.name} failed for $videoId', e);
        last = e;
        if (e is OfflineFailure) rethrow;
      }
    }
    throw last ?? const UnplayableFailure('no clients');
  }
}

/// Chooses an audio-only adaptive format for [quality] (spec 04 §6.1):
/// High = best quality (Opus preferred), Normal = ≤128 kb/s, Low = lowest.
Map<String, Object?>? selectAudioFormat(Map<String, Object?> player, StreamQuality quality) {
  final formats = [
    for (final f in asList(dig(player, ['streamingData', 'adaptiveFormats'])))
      if (asMap(f) case final m? when (m['mimeType'] as String? ?? '').startsWith('audio/')) m,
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
