import '../../core/errors/app_failure.dart';
import '../models.dart';
import 'queue.dart';

/// Snapshot of everything the UI and media sessions show (spec 04 §1).
/// Position lives in a separate throttled stream to keep rebuilds cheap.
class PlaybackState {
  const PlaybackState({
    this.track,
    this.duration = Duration.zero,
    this.playing = false,
    this.buffering = false,
    this.error,
    this.shuffle = false,
    this.repeat = RepeatMode.off,
    this.speed = 1,
    this.volume = 100,
    this.context,
    this.queueVersion = 0,
    this.sleepAt,
    this.sleepAtEndOfTrack = false,
    this.loopA,
    this.loopB,
    this.hasNext = false,
    this.hasPrevious = false,
  });

  final Track? track;
  final Duration duration;
  final bool playing;
  final bool buffering;
  final AppFailure? error;
  final bool shuffle;
  final RepeatMode repeat;
  final double speed;
  final double volume;
  final QueueContext? context;

  /// Bumped whenever the queue changes so queue views rebuild.
  final int queueVersion;
  final DateTime? sleepAt;
  final bool sleepAtEndOfTrack;
  final Duration? loopA;
  final Duration? loopB;
  final bool hasNext;
  final bool hasPrevious;

  PlaybackState copyWith({
    Track? track,
    bool clearTrack = false,
    Duration? duration,
    bool? playing,
    bool? buffering,
    AppFailure? error,
    bool clearError = false,
    bool? shuffle,
    RepeatMode? repeat,
    double? speed,
    double? volume,
    QueueContext? context,
    int? queueVersion,
    DateTime? sleepAt,
    bool clearSleep = false,
    bool? sleepAtEndOfTrack,
    Duration? loopA,
    Duration? loopB,
    bool clearLoop = false,
    bool? hasNext,
    bool? hasPrevious,
  }) => PlaybackState(
    track: clearTrack ? null : (track ?? this.track),
    duration: duration ?? this.duration,
    playing: playing ?? this.playing,
    buffering: buffering ?? this.buffering,
    error: clearError ? null : (error ?? this.error),
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    speed: speed ?? this.speed,
    volume: volume ?? this.volume,
    context: context ?? this.context,
    queueVersion: queueVersion ?? this.queueVersion,
    sleepAt: clearSleep ? null : (sleepAt ?? this.sleepAt),
    sleepAtEndOfTrack: !clearSleep && (sleepAtEndOfTrack ?? this.sleepAtEndOfTrack),
    loopA: clearLoop ? null : (loopA ?? this.loopA),
    loopB: clearLoop ? null : (loopB ?? this.loopB),
    hasNext: hasNext ?? this.hasNext,
    hasPrevious: hasPrevious ?? this.hasPrevious,
  );
}

class PositionState {
  const PositionState(this.position, this.buffered, this.duration);
  final Duration position;
  final Duration buffered;
  final Duration duration;
  static const zero = PositionState(Duration.zero, Duration.zero, Duration.zero);
}

/// Counts a listen at ≥30 s or ≥50 % (spec 04 §8), once per start.
class ListenTracker {
  ListenTracker(this.durationMs);
  final int? durationMs;
  int msPlayed = 0;
  bool counted = false;
  Duration? _last;

  /// Feeds a position sample while playing; returns true when the listen
  /// just became counted.
  bool sample(Duration pos, {required bool playing}) {
    final last = _last;
    _last = pos;
    if (!playing || last == null) return false;
    final delta = pos - last;
    // Ignore seeks (jumps) and backwards moves.
    if (delta.isNegative || delta > const Duration(seconds: 2)) return false;
    msPlayed += delta.inMilliseconds;
    if (counted) return false;
    final d = durationMs;
    if (msPlayed >= 30000 || (d != null && d > 0 && msPlayed >= d / 2)) {
      counted = true;
      return true;
    }
    return false;
  }
}
