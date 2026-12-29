import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../core/logging/log.dart';
import '../models.dart';
import '../youtube/playback_resolver.dart';
import 'byte_ranges.dart';

typedef StreamResolver = Future<ResolvedStream> Function(String trackId, {ResolvedStream? rejected});
typedef CacheStored = Future<void> Function(String trackId, String path, int bytes);

/// How much the fetcher cares about a song it isn't playing yet. Lower is
/// more urgent; a song with a reader attached always comes first.
enum FetchPriority { playing, next, intent }

/// Fetches each song once, in parallel ranged requests, into a sparse file
/// that the loopback proxy serves from while it fills (ANM's progressive
/// download, OpenTune/SimpMusic's ranged chunks).
///
/// The first request at the playhead is small so audio starts on the first
/// bytes; later ones are [chunkSize]. A seek moves the playhead and the
/// next requests follow it. When every byte is on disk the file becomes the
/// song's stream-cache entry, whatever order it was read in.
class StreamFetcher {
  StreamFetcher({
    required this.resolve,
    required this.cacheDir,
    required this.cacheStored,
    http.Client? client,
    this.maxRequests = 4,
    this.chunkSize = 2 * 1024 * 1024,
    this.firstRange = 256 * 1024,
    this.maxOpen = 6,
    this.stallTimeout = const Duration(seconds: 25),
    this.idleTimeout = const Duration(seconds: 8),
  }) : _http = client ?? http.Client();

  final StreamResolver resolve;
  final Directory cacheDir;
  final CacheStored cacheStored;
  final http.Client _http;
  final int maxRequests;
  final int chunkSize;
  final int firstRange;
  final int maxOpen;
  final Duration stallTimeout;

  /// A response that sends nothing for this long is dropped and retried.
  final Duration idleTimeout;

  final _files = <String, ProgressiveFile>{};
  final _opening = <String, Future<ProgressiveFile>>{};

  /// Files on their way out. A song opened again uses the same path, so it
  /// waits until the old one has deleted its own.
  final _closing = <String, Future<void>>{};
  int _active = 0;

  /// Requests currently running, for tests and diagnostics.
  int get activeRequests => _active;

  ProgressiveFile? peek(String trackId) => _files[trackId];

  /// The song that is on, or loads to be on. Nothing takes its place.
  String? _focus;

  /// This song comes first from now on. After a skip ([alone]) all others
  /// stop at once, also those whose link only comes after this.
  void focus(String trackId, {bool alone = true}) {
    if (_focus == trackId) return;
    _focus = trackId;
    if (!alone) return;
    for (final f in _files.values) {
      if (f.trackId != trackId) f._cut();
    }
  }

  /// Removes leftovers from a previous run that never completed.
  Future<void> cleanStaleParts() async {
    if (!cacheDir.existsSync()) return;
    await for (final e in cacheDir.list()) {
      if (e is File && e.path.endsWith('.part')) {
        try {
          await e.delete();
        } on Object {
          // In use or gone; not important.
        }
      }
    }
  }

  /// The song's progressive file, resolving it first if needed. Concurrent
  /// calls share one resolve.
  Future<ProgressiveFile> open(String trackId) {
    final f = _files[trackId];
    if (f != null && f.error == null) return Future.value(f);
    return _opening[trackId] ??= () async {
      try {
        final stream = await resolve(trackId);
        final len = stream.contentLength ?? await _probeLength(stream);
        await cacheDir.create(recursive: true);
        _close(_files.remove(trackId));
        await _closing[trackId];
        final pf = ProgressiveFile._(this, trackId, stream, len, File('${cacheDir.path}/${_safe(trackId)}.${stream.extension}.part'));
        await pf._init();
        _files[trackId] = pf;
        _evict(trackId);
        return pf;
      } finally {
        unawaited(_opening.remove(trackId));
      }
    }();
  }

  /// Asks for the first [bytes] of a song (or all of it with `null`)
  /// without a reader attached, e.g. the next song or one the user pressed.
  Future<void> want(String trackId, {int? bytes, FetchPriority priority = FetchPriority.next}) async {
    try {
      final pf = await open(trackId);
      // Skipped while its link was on the way.
      if (priority == FetchPriority.playing && _focus != null && _focus != trackId) return;
      pf._want(bytes, priority);
      _pump();
    } on Object catch (e) {
      Log.d('fetch', 'want $trackId skipped: $e');
    }
  }

  /// Stops prefetching a song nobody is reading any more.
  void release(String trackId) {
    final pf = _files[trackId];
    if (pf == null || pf._readers > 0) return;
    pf
      .._wantAll = false
      .._wantUntil = 0
      .._priority = FetchPriority.intent;
  }

  Future<void> dispose() async {
    for (final f in _files.values) {
      await f._dispose();
    }
    _files.clear();
  }

  void _close(ProgressiveFile? f) {
    if (f == null) return;
    final gone = f._dispose();
    _closing[f.trackId] = gone;
    unawaited(
      gone.whenComplete(() {
        if (identical(_closing[f.trackId], gone)) unawaited(_closing.remove(f.trackId));
      }),
    );
  }

  void _evict(String added) {
    if (_files.length <= maxOpen) return;
    final idle = _files.values.where((f) => f._readers == 0 && f.trackId != added && f.trackId != _focus).toList()
      ..sort((a, b) {
        if (a.isComplete != b.isComplete) return a.isComplete ? -1 : 1;
        return b._priority.index.compareTo(a._priority.index);
      });
    for (final f in idle) {
      if (_files.length <= maxOpen) break;
      _close(_files.remove(f.trackId));
    }
  }

  void _pump() {
    // A reader stuck at a playhead nobody is fetching (a seek) gets one
    // request even when every slot is busy, so it doesn't wait a chunk.
    for (final f in _files.values) {
      if (f._fetching && f._readers > 0 && f._starved && _active <= maxRequests) {
        final r = f._nextRange();
        if (r != null) unawaited(f._fetchRange(r.$1, r.$2));
      }
    }
    if (_active >= maxRequests) return;
    final queue = _files.values.where((f) => f._fetching).toList()..sort((a, b) => a._rank.compareTo(b._rank));
    for (final f in queue) {
      while (_active < maxRequests) {
        final r = f._nextRange();
        if (r == null) break;
        unawaited(f._fetchRange(r.$1, r.$2));
      }
      if (_active >= maxRequests) break;
    }
  }

  Future<int> _probeLength(ResolvedStream s) async {
    final res = await _http.head(Uri.parse(s.url), headers: streamHeaders(s.userAgent)).timeout(const Duration(seconds: 15));
    final l = int.tryParse(res.headers['content-length'] ?? '');
    if (l == null) throw const HttpException('unknown content length');
    return l;
  }

  static String _safe(String id) => id.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
}

/// One song being fetched into a sparse `.part` file.
class ProgressiveFile {
  ProgressiveFile._(this._owner, this.trackId, this._stream, this.length, this._part);

  final StreamFetcher _owner;
  final String trackId;
  final int length;
  ResolvedStream _stream;
  final File _part;
  RandomAccessFile? _raf;

  /// Set once every byte is on disk: later writes are dropped.
  bool _sealed = false;
  Future<void> _writes = Future.value();
  final have = ByteRanges();
  final _inflight = ByteRanges();
  int _playhead = 0;
  int _readers = 0;
  bool _wantAll = false;
  int _wantUntil = 0;
  FetchPriority _priority = FetchPriority.intent;
  final _workers = <_Worker>[];

  /// Counts up when everybody who reads it now has to go.
  int _cuts = 0;
  Object? error;
  String? _finalPath;
  Future<void>? _finalizing;
  bool _disposed = false;
  Completer<void>? _wake;
  Future<ResolvedStream>? _reresolving;
  int _hiccups = 0;
  int _rejections = 0;

  String get mimeType => _stream.mimeType;
  ResolvedStream get stream => _stream;
  bool get isComplete => have.covers(0, length);

  /// Path of the finished cache file, once every byte is on disk and the
  /// last reader has gone.
  String? get finalPath => _finalPath;

  Future<void> _init() async {
    _raf = await _part.open(mode: FileMode.write);
  }

  bool get _fetching => !_disposed && error == null && !isComplete && (_readers > 0 || _wantAll || _wantUntil > 0);

  /// Readers first, then by priority, then earliest playhead.
  int get _rank => _readers > 0 ? 0 : 1 + _priority.index;

  /// Skipped. The player hung up, but a reader that waits for bytes does not
  /// notice, and would go on fetching a song nobody hears.
  void _cut() {
    _cuts++;
    _wantAll = false;
    _wantUntil = 0;
    _priority = FetchPriority.intent;
    _notify();
  }

  /// A jump into what a request brings only much later: that one ends there,
  /// and a new one begins at once.
  void _reach(int at) {
    for (final w in _workers) {
      if (w.pos > at || at >= w.end || at - w.pos <= _owner.firstRange) continue;
      _inflight.remove(at, w.end);
      w.end = at;
    }
  }

  void _want(int? bytes, FetchPriority p) {
    if (bytes == null) {
      _wantAll = true;
    } else {
      _wantUntil = max(_wantUntil, min(bytes, length));
    }
    if (p.index < _priority.index) _priority = p;
  }

  bool get _starved => !have.contains(_playhead) && !_inflight.contains(_playhead) && _playhead < length;

  int get _limit => (_readers > 0 || _wantAll) ? length : _wantUntil;

  (int, int)? _nextRange() {
    final limit = _limit;
    if (limit <= 0) return null;
    final taken = ByteRanges();
    for (final r in have.ranges) {
      taken.add(r.$1, r.$2);
    }
    for (final r in _inflight.ranges) {
      taken.add(r.$1, r.$2);
    }
    final from = _playhead < limit ? _playhead : 0;
    final gap = taken.firstGap(from, limit) ?? taken.firstGap(0, limit);
    if (gap == null) return null;
    // A fresh start or a seek: fetch a small range so audio starts on the
    // first bytes. Otherwise full chunks.
    final fresh = gap.$1 == _playhead && (gap.$1 == 0 || !have.contains(gap.$1 - 1));
    final size = fresh ? _owner.firstRange : _owner.chunkSize;
    return (gap.$1, min(gap.$2, gap.$1 + size));
  }

  Future<void> _fetchRange(int start, int end) async {
    _owner._active++;
    _inflight.add(start, end);
    final w = _Worker(start, end);
    _workers.add(w);
    try {
      while (w.pos < w.end && !_disposed && error == null) {
        if (_stream.expiresAt.isBefore(DateTime.now().add(const Duration(minutes: 1)))) {
          await _refresh(null);
        }
        final used = _stream;
        final uri = Uri.parse(used.url);
        final req = http.Request('GET', uri.replace(queryParameters: {...uri.queryParameters, 'range': '${w.pos}-${w.end - 1}'}))..headers.addAll(streamHeaders(_stream.userAgent));
        http.StreamedResponse res;
        try {
          res = await _owner._http.send(req).timeout(const Duration(seconds: 20));
        } on Object catch (e) {
          if (!await _hiccup(e)) return;
          continue;
        }
        if (res.statusCode == 403 || res.statusCode == 410) {
          await res.stream.drain<void>().catchError((Object _) {});
          // The parallel requests all meet the same bad link. It counts
          // once, or one alone would use up every try. Another worker may
          // also have swapped in a fresh URL already.
          if (identical(used, _stream)) {
            if (_reresolving == null && ++_rejections > 3) {
              _fail(HttpException('upstream ${res.statusCode}'));
              return;
            }
            await _refresh(used);
          }
          continue;
        }
        if (res.statusCode >= 400) {
          await res.stream.drain<void>().catchError((Object _) {});
          if (!await _hiccup(HttpException('upstream ${res.statusCode}'))) return;
          continue;
        }
        final before = w.pos;
        try {
          await for (final bytes in res.stream.timeout(_owner.idleTimeout)) {
            // Done elsewhere (an overlapping urgent request finished it).
            if (_disposed || error != null || _sealed) return;
            // Nobody wants the rest any more. The song that is on needs the line.
            if (!_fetching) return;
            final n = min(bytes.length, w.end - w.pos);
            if (n <= 0) break;
            final at = w.pos;
            w.pos += n;
            final data = n == bytes.length ? bytes : bytes.sublist(0, n);
            _writes = _writes.then((_) async {
              final raf = _raf;
              // Once sealed the file is complete and closed; these bytes are already in it.
              if (_disposed || _sealed || raf == null) return;
              try {
                await raf.setPosition(at);
                await raf.writeFrom(data);
              } on FileSystemException catch (e) {
                // Nearly always a full disk.
                return _fail(e);
              }
              have.add(at, at + n);
              _notify();
            });
          }
        } on Object catch (e) {
          if (!await _hiccup(e)) return;
          continue;
        }
        if (w.pos == before && w.pos < w.end) {
          // An empty answer would otherwise loop on the same offset.
          if (!await _hiccup(const HttpException('upstream sent no data'))) return;
        } else {
          _hiccups = 0;
        }
      }
    } on Object catch (e) {
      _fail(e);
    } finally {
      _workers.remove(w);
      _inflight.remove(start, w.end);
      _owner._active--;
      await _writes.catchError((Object _) {});
      _notify();
      _maybeFinalize();
      _owner._pump();
    }
  }

  /// Backs off after a transient failure. False when this file gave up.
  Future<bool> _hiccup(Object e) async {
    if (++_hiccups > 6) {
      _fail(e);
      return false;
    }
    Log.d('fetch', '$trackId hiccup $_hiccups: $e');
    await Future<void>.delayed(Duration(milliseconds: 250 * _hiccups));
    return !_disposed && error == null;
  }

  /// Gets a fresh URL, after a rejection ([rejected]) or before expiry.
  /// Concurrent workers share one resolve.
  Future<void> _refresh(ResolvedStream? rejected) async {
    final fut = _reresolving ??= _owner.resolve(trackId, rejected: rejected);
    try {
      final s = await fut;
      if (s.contentLength != null && s.contentLength != length) {
        // A different file: its bytes can't be spliced into this one.
        _fail(const HttpException('fresh stream is a different file'));
        return;
      }
      _stream = s;
    } finally {
      if (identical(_reresolving, fut)) _reresolving = null;
    }
  }

  void _fail(Object e) {
    if (error != null) return;
    error = e;
    Log.w('fetch', '$trackId failed', e);
    _notify();
  }

  void _notify() {
    final w = _wake;
    _wake = null;
    w?.complete();
  }

  Future<void> _changed() => (_wake ??= Completer<void>()).future;

  /// Bytes `[start, endInclusive]`, waiting for them as they arrive. The
  /// stream pauses with its listener, so a full player cache stops reads.
  Stream<List<int>> read(int start, int endInclusive) async* {
    final end = min(endInclusive + 1, length);
    if (_finalizing != null) await _finalizing;
    final cuts = _cuts;
    _readers++;
    _playhead = start;
    _reach(start);
    _owner._pump();
    try {
      var pos = start;
      while (pos < end) {
        final err = error;
        if (err is Exception) throw err;
        if (err is Error) throw err;
        if (err != null) throw HttpException('$err');
        if (_disposed || cuts != _cuts) return;
        final avail = _finalPath != null ? end : have.contiguousEnd(pos);
        if (avail > pos) {
          final upto = min(min(avail, end), pos + 512 * 1024);
          yield* File(_finalPath ?? _part.path).openRead(pos, upto);
          pos = upto;
          _playhead = pos;
          continue;
        }
        if (_playhead != pos) {
          _playhead = pos;
        }
        _owner._pump();
        await _changed().timeout(
          _owner.stallTimeout,
          onTimeout: () {
            if (error == null) _fail(const HttpException('upstream stalled'));
          },
        );
      }
    } finally {
      _readers--;
      _maybeFinalize();
      _owner._pump();
    }
  }

  void _maybeFinalize() {
    if (_readers > 0 || _finalPath != null || _finalizing != null || _disposed || !isComplete) return;
    _sealed = true;
    _finalizing = () async {
      try {
        await _writes;
        await _raf?.close();
        _raf = null;
        final done = _part.path.substring(0, _part.path.length - 5);
        await _part.rename(done);
        _finalPath = done;
        await _owner.cacheStored(trackId, done, length);
      } on Object catch (e) {
        Log.w('fetch', 'could not store $trackId', e);
      } finally {
        _finalizing = null;
      }
    }();
  }

  Future<void> _dispose() async {
    if (_disposed) return;
    _disposed = true;
    _notify();
    await _finalizing;
    await _writes.catchError((Object _) {});
    try {
      await _raf?.close();
    } on Object {
      // Already closed.
    }
    _raf = null;
    if (_finalPath == null && _part.existsSync()) {
      try {
        await _part.delete();
      } on Object {
        // Being read on Windows; cleaned at next start.
      }
    }
  }
}

/// One request on its way: what it brings next, and where it ends.
class _Worker {
  _Worker(this.pos, this.end);
  int pos;
  int end;
}
