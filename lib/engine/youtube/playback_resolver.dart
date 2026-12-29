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
/// it is trusted, and a client whose URLs break off is demoted for a while
/// so the next track does not waste a round trip on it.
///
/// One "no" is not an answer either. YouTube picks a media server by chance
/// for every question, and some refuse every byte of a link that is fine
/// otherwise; "not a bot" and "not available" come and go the same way. The
/// link stays refused however long one waits, but the same question asked
/// again soon gets one that plays. So the clients are asked for several
/// rounds before a song counts as unplayable.
class PlaybackResolver {
  PlaybackResolver(this.it, {http.Client? httpClient, Future<void> Function(Duration)? pause}) : _http = httpClient ?? http.Client(), _pause = pause ?? Future<void>.delayed;
  final InnerTube it;
  final http.Client _http;
  final Future<void> Function(Duration) _pause;

  final _demotedUntil = <String, DateTime>{};
  final _verifiedAt = <String, DateTime>{};
  static const _demoteFor = Duration(minutes: 15);
  static const _trustFor = Duration(minutes: 30);
  static const _probeTimeout = Duration(seconds: 8);

  /// The waits between the rounds of questions about one song. Short: a
  /// new link is as good a second later as it is a minute later.
  static const _waits = [
    Duration(milliseconds: 150),
    Duration(milliseconds: 250),
    Duration(milliseconds: 400),
    Duration(milliseconds: 600),
    Duration(milliseconds: 800),
    Duration(seconds: 1),
    Duration(seconds: 1),
    Duration(seconds: 1),
  ];

  /// Every third round asks all clients, the others only the best one:
  /// measured in Dec 2026, the best client's next link plays far more often
  /// than a link of the clients after it.
  static const _allEvery = 3;

  /// Rounds for a song that nobody even has a link for.
  static const _roundsIfGone = 5;

  /// No new round starts after this long: the listener has waited enough.
  static const _patience = Duration(seconds: 12);

  /// YouTube refused a URL of [clientName]. With [served] it gave some bytes
  /// first, so the client's links break off and it goes last for a while.
  /// Without, the link was bad from the start, which says nothing about the
  /// client; its next link is just probed again before it is used.
  void reportRejected(String clientName, {bool served = true}) {
    _verifiedAt.remove(clientName);
    if (served) _demotedUntil[clientName] = DateTime.now().add(_demoteFor);
    Log.w('resolve', served ? '$clientName demoted after upstream rejection' : '$clientName gave a link that is refused');
  }

  bool isDemoted(String name) => _demoted(name);

  bool _demoted(String name) => _demotedUntil[name]?.isAfter(DateTime.now()) ?? false;

  /// A client whose URLs passed the full byte probe recently. Its next URL
  /// is used without waiting for a probe (one round trip instead of two);
  /// the probe still runs in the background and the proxy re-resolves if
  /// YouTube refuses the bytes.
  bool isTrusted(String name) => !_demoted(name) && (_verifiedAt[name]?.isAfter(DateTime.now().subtract(_trustFor)) ?? false);

  /// Trusted clients first (most recently verified first, OpenTune's
  /// last-good-first), then healthy ones, demoted ones last.
  List<YtClient> get order {
    final all = it.clients.playerClients;
    final trusted = all.where((c) => isTrusted(c.name)).toList()..sort((a, b) => _verifiedAt[b.name]!.compareTo(_verifiedAt[a.name]!));
    return [...trusted, ...all.where((c) => !isTrusted(c.name) && !_demoted(c.name)), ...all.where((c) => _demoted(c.name))];
  }

  /// A link that plays, or an [AppFailure] once asking again won't help.
  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high, int? preferItag}) async {
    final since = Stopwatch()..start();
    var hadLink = false;
    var askAll = false;
    for (var round = 1; ; round++) {
      final all = askAll || round % _allEvery == 0;
      final (stream, why, refused) = await _round(all ? order : order.take(1), videoId, quality, preferItag);
      if (stream != null) {
        if (round > 1) Log.i('resolve', '$videoId needed $round rounds');
        return stream;
      }
      hadLink = hadLink || refused;
      // A country block doesn't change, and a dead connection has had its
      // own retries: only the other clients can still help.
      askAll = why is RegionBlockedFailure || why is NetworkFailure || why is NotFoundFailure;
      if (all && askAll) throw why;
      if (round > _waits.length || since.elapsed > _patience || (!hadLink && round >= _roundsIfGone)) throw why;
      await _pause(_waits[round - 1]);
    }
  }

  /// Asks each of [clients] once. Gives a stream, or why there is none and whether
  /// a client did have a link, only a refused one.
  Future<(ResolvedStream?, AppFailure, bool refused)> _round(Iterable<YtClient> clients, String videoId, StreamQuality quality, int? preferItag) async {
    AppFailure? last;
    var refused = false;
    for (final client in clients.toList()) {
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
        final fmt = selectAudioFormat(raw, quality, preferItag: preferItag);
        if (fmt == null) {
          last ??= UnplayableFailure('${client.name}: no direct audio url');
          continue;
        }
        final url = fmt['url']! as String;
        final contentLength = int.tryParse('${fmt['contentLength'] ?? ''}');
        if (isTrusted(client.name)) {
          unawaited(_verifyInBackground(client.name, url, contentLength));
        } else {
          final probe = await _probe(url, client.userAgent, contentLength);
          if (probe != _Probe.plays) {
            Log.w('resolve', '${client.name} url rejected for $videoId (${probe.name})');
            reportRejected(client.name, served: probe == _Probe.breaksOff);
            refused = true;
            if (last is! RegionBlockedFailure) last = UnplayableFailure('${client.name}: stream rejected');
            continue;
          }
          _verifiedAt[client.name] = DateTime.now();
        }
        _demotedUntil.remove(client.name);
        final expire = int.tryParse(Uri.parse(url).queryParameters['expire'] ?? '');
        final loud = dig(raw, ['playerConfig', 'audioConfig', 'loudnessDb']);
        final lengthSec = int.tryParse('${dig(raw, ['videoDetails', 'lengthSeconds']) ?? ''}');
        final stream = ResolvedStream(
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
        return (stream, const UnplayableFailure(), false);
      } on AppFailure catch (e) {
        Log.w('resolve', '${client.name} failed for $videoId', e);
        if (e is OfflineFailure) rethrow;
        last ??= e;
      }
    }
    return (null, last ?? const UnplayableFailure('no clients'), refused);
  }

  Future<void> _verifyInBackground(String client, String url, int? length) async {
    final ua = it.clients.players[client]?.userAgent ?? '';
    try {
      final probe = await _probe(url, ua, length);
      if (probe == _Probe.plays) {
        _verifiedAt[client] = DateTime.now();
      } else {
        reportRejected(client, served: probe == _Probe.breaksOff);
      }
    } on Object catch (e) {
      Log.d('resolve', 'background probe for $client skipped: $e');
    }
  }

  /// Fetches two bytes at the start, 1 MiB and 3 MiB (ANM
  /// `validate_stream_spans`). PO-token enforcement kicks in after the first
  /// chunk, so probing only byte 0 would accept URLs that die mid-song.
  Future<_Probe> _probe(String url, String userAgent, int? length) async {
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
      if (results.every((ok) => ok)) return _Probe.plays;
      return results.first ? _Probe.breaksOff : _Probe.refused;
    } on SocketException catch (e) {
      throw OfflineFailure(e.message);
    }
  }
}

/// What a URL did when a few of its bytes were asked for.
enum _Probe {
  plays,

  /// Not even the first byte: a bad link, the next one may be fine.
  refused,

  /// The start came, later parts did not: this client's links are cut short.
  breaksOff,
}

/// Headers for googlevideo requests (ANM `stream_request_headers`).
Map<String, String> streamHeaders(String userAgent) => {'User-Agent': userAgent, 'Accept': '*/*', 'Accept-Encoding': 'identity'};

/// Chooses an audio-only adaptive format for [quality] (spec 04 §6.1):
/// High = best quality (Opus preferred), Normal = ≤128 kb/s, Low = lowest.
/// Only formats with a plain `url` qualify; ciphered ones need a JS solver.
///
/// With [preferItag] (a re-resolve after a rejection) the same format is
/// picked when offered, so the fresh URL serves the same file.
Map<String, Object?>? selectAudioFormat(Map<String, Object?> player, StreamQuality quality, {int? preferItag}) {
  final formats = [
    for (final f in asList(dig(player, ['streamingData', 'adaptiveFormats'])))
      if (asMap(f) case final m? when (m['mimeType'] as String? ?? '').startsWith('audio/') && m['url'] is String) m,
  ];
  if (formats.isEmpty) return null;
  if (preferItag != null) {
    for (final f in formats) {
      if ((f['itag'] as num?)?.toInt() == preferItag) return f;
    }
  }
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
