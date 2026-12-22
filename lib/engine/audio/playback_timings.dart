/// Where a play's audio came from.
enum PlaySource { file, cache, stream }

/// One play's start, from the tap to audible audio.
class PlayTiming {
  PlayTiming({required this.trackId, required this.source, required this.resolved, required this.audible, required this.at});

  final String trackId;
  final PlaySource source;

  /// Tap → the URL or file was ready.
  final Duration resolved;

  /// Tap → the position moved (audio playing).
  final Duration audible;
  final DateTime at;
}

/// The last plays' start times, so speed is measured on real devices
/// (Settings › About › Playback speed), not guessed.
class PlaybackTimings {
  PlaybackTimings({this.keep = 50});
  final int keep;
  final _list = <PlayTiming>[];

  List<PlayTiming> get all => List.unmodifiable(_list);

  void add(PlayTiming t) {
    _list.add(t);
    if (_list.length > keep) _list.removeAt(0);
  }

  /// The [p]th percentile (0–100) of [audible] for [source], or null when
  /// there are no samples.
  Duration? percentile(PlaySource source, double p) {
    final xs = [
      for (final t in _list)
        if (t.source == source) t.audible.inMicroseconds,
    ]..sort();
    if (xs.isEmpty) return null;
    final rank = (p / 100 * (xs.length - 1)).round().clamp(0, xs.length - 1);
    return Duration(microseconds: xs[rank]);
  }
}

/// Tracks one play from tap to audible.
class PlayStopwatch {
  PlayStopwatch(this.trackId) : _sw = Stopwatch()..start();
  final String trackId;
  final Stopwatch _sw;
  Duration? resolved;
  PlaySource source = PlaySource.stream;

  void markResolved(String url) {
    resolved = _sw.elapsed;
    source = classifySource(url);
  }

  PlayTiming finish() => PlayTiming(trackId: trackId, source: source, resolved: resolved ?? _sw.elapsed, audible: _sw.elapsed, at: DateTime.now());
}

/// Stream-proxy URLs are streams; files under the stream cache folder
/// (`…/stream/`) are cache hits; anything else is a download or own file.
PlaySource classifySource(String url) {
  if (url.startsWith('http://') || url.startsWith('https://')) return PlaySource.stream;
  final p = url.replaceAll(r'\', '/');
  return p.contains('/stream/') ? PlaySource.cache : PlaySource.file;
}
