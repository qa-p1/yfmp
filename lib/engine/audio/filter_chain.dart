import 'dart:math' as math;

/// EQ band centres in Hz (spec 04 §7, same as ANM).
const eqBands = [32, 64, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];

/// Built-in presets (dB per band, low → high), copied from ANM.
const eqPresets = <String, List<double>>{
  'Flat': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  'Bass boost': [6, 5, 4, 2, 0, -1, -1, 0, 1, 2],
  'Treble boost': [-2, -1, 0, 0, 1, 2, 3, 4, 5, 6],
  'Vocal': [-2, -1, 0, 2, 4, 4, 3, 1, 0, -1],
  'Rock': [4, 3, 1, -1, -2, 1, 3, 4, 4, 3],
  'Electronic': [5, 4, 1, 0, -2, 1, 2, 4, 5, 4],
  'Acoustic': [2, 2, 1, 2, 3, 2, 2, 3, 2, 1],
};

/// Everything that shapes the sound (Studio). Immutable value.
class SoundSettings {
  const SoundSettings({
    this.eqEnabled = false,
    this.gains = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.preampDb = 0,
    this.normalize = true,
    this.balance = 0,
    this.mono = false,
    this.speed = 1,
    this.preservePitch = true,
    this.presetName = 'Flat',
  });

  final bool eqEnabled;
  final List<double> gains;
  final double preampDb;
  final bool normalize;
  final double balance;
  final bool mono;
  final double speed;
  final bool preservePitch;
  final String presetName;

  SoundSettings copyWith({bool? eqEnabled, List<double>? gains, double? preampDb, bool? normalize, double? balance, bool? mono, double? speed, bool? preservePitch, String? presetName}) =>
      SoundSettings(
        eqEnabled: eqEnabled ?? this.eqEnabled,
        gains: gains ?? this.gains,
        preampDb: preampDb ?? this.preampDb,
        normalize: normalize ?? this.normalize,
        balance: balance ?? this.balance,
        mono: mono ?? this.mono,
        speed: speed ?? this.speed,
        preservePitch: preservePitch ?? this.preservePitch,
        presetName: presetName ?? this.presetName,
      );

  Map<String, Object?> toJson() => {
    'eq': eqEnabled,
    'gains': gains,
    'preamp': preampDb,
    'normalize': normalize,
    'balance': balance,
    'mono': mono,
    'speed': speed,
    'pitch': preservePitch,
    'preset': presetName,
  };

  static SoundSettings fromJson(Map<String, Object?> j) => SoundSettings(
    eqEnabled: j['eq'] as bool? ?? false,
    gains: [for (final g in (j['gains'] as List<Object?>? ?? const [])) (g! as num).toDouble()].followedBy(List.filled(10, 0)).take(10).toList(),
    preampDb: (j['preamp'] as num?)?.toDouble() ?? 0,
    normalize: j['normalize'] as bool? ?? true,
    balance: ((j['balance'] as num?)?.toDouble() ?? 0).clamp(-1, 1),
    mono: j['mono'] as bool? ?? false,
    speed: ((j['speed'] as num?)?.toDouble() ?? 1).clamp(0.5, 2),
    preservePitch: j['pitch'] as bool? ?? true,
    presetName: j['preset'] as String? ?? 'Flat',
  );
}

/// Loudness gain for a track (spec 04 §7): −loudnessDb, boost capped at
/// +6 dB. Null when unknown (the chain then uses `dynaudnorm`).
double? normalizationGainDb({double? loudnessDb, double? replayGainDb}) {
  if (replayGainDb != null) return math.min(replayGainDb, 6);
  if (loudnessDb == null) return null;
  return math.min(-loudnessDb, 6);
}

String _num(double v) {
  final r = (v * 100).roundToDouble() / 100;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

/// Which FFmpeg (lavfi) audio filters the platform's libmpv was built with.
///
/// media_kit's bundled libmpv for Android, iOS, macOS and Windows is the
/// "audio-default" build: its FFmpeg has only the `equalizer` and
/// `overlay` filters. Asking mpv for any other filter makes it fail to set
/// up audio, and the song sits at 0:00 forever. Linux uses the system
/// FFmpeg, which has them all.
class FilterSupport {
  const FilterSupport(this.names);

  final Set<String> names;

  static const full = FilterSupport({'volume', 'dynaudnorm', 'equalizer', 'lowshelf', 'highshelf', 'pan', 'alimiter'});
  static const bundled = FilterSupport({'equalizer'});

  /// What this device's player has.
  static FilterSupport current({bool isLinux = false}) => isLinux ? full : bundled;

  bool has(String name) => names.contains(name);
}

/// The sound settings for one song, as mpv takes them.
class AudioChain {
  const AudioChain({this.af = '', this.gainDb = 0, this.mono = false});

  /// The `af` property: lavfi filters only, empty when none are needed.
  final String af;

  /// Gain the player volume applies, for builds without the `volume` filter.
  final double gainDb;

  /// Downmix to mono with mpv's own mixer, for builds without `pan`.
  final bool mono;
}

/// mpv's `volume` for a user/crossfade volume of [volume] (0–100) plus
/// [gainDb]. mpv applies volume on a cubic curve (gain = (v/100)^3), so a
/// dB change is a factor of 10^(dB/60); capped at mpv's default
/// `volume-max` of 130.
double mpvVolumeFor(double volume, double gainDb) => (volume * math.pow(10, gainDb / 60)).clamp(0, 130).toDouble();

/// Builds what mpv needs for [s] (spec 04 §7), using only the filters in
/// [support]. Order: volume → EQ → pan → limiter. Gain the build can't
/// filter moves to [AudioChain.gainDb]; balance needs `pan` and is skipped
/// without it; loudness levelling of songs with unknown loudness needs
/// `dynaudnorm` and is skipped without it.
AudioChain buildAudioChain(SoundSettings s, {double? trackGainDb, FilterSupport support = FilterSupport.full}) {
  final f = <String>[];
  var gain = 0.0;
  if (s.eqEnabled) gain += s.preampDb;
  if (s.normalize && trackGainDb != null) gain += trackGainDb;
  var outGain = 0.0;
  if (gain.abs() >= 0.01) {
    if (support.has('volume')) {
      f.add('volume=volume=${_num(gain)}dB');
    } else {
      outGain = gain;
    }
  }
  if (s.normalize && trackGainDb == null && support.has('dynaudnorm')) f.add('dynaudnorm=f=500:g=31:m=5');

  var boosted = gain > 0;
  if (s.eqEnabled && support.has('equalizer')) {
    for (var i = 0; i < eqBands.length; i++) {
      final g = s.gains[i];
      if (g.abs() < 0.01) continue;
      if (g > 0) boosted = true;
      final hz = eqBands[i];
      if (i == 0 && support.has('lowshelf')) {
        f.add('lowshelf=f=$hz:g=${_num(g)}');
      } else if (i == eqBands.length - 1 && support.has('highshelf')) {
        f.add('highshelf=f=$hz:g=${_num(g)}');
      } else {
        f.add('equalizer=f=$hz:t=o:w=${i == 0 || i == eqBands.length - 1 ? 2 : 1}:g=${_num(g)}');
      }
    }
  }

  var mono = false;
  final b = s.balance.clamp(-1.0, 1.0);
  if (s.mono || b.abs() >= 0.01) {
    if (support.has('pan')) {
      final l = b > 0 ? 1 - b : 1.0;
      final r = b < 0 ? 1 + b : 1.0;
      if (s.mono) {
        f.add('pan=stereo|c0=${_num(0.5 * l)}*c0+${_num(0.5 * l)}*c1|c1=${_num(0.5 * r)}*c0+${_num(0.5 * r)}*c1');
      } else {
        f.add('pan=stereo|c0=${_num(l)}*c0|c1=${_num(r)}*c1');
      }
    } else {
      mono = s.mono;
    }
  }
  if (boosted && support.has('alimiter')) f.add('alimiter=limit=0.891:level=disabled');
  return AudioChain(af: f.isEmpty ? '' : 'lavfi=[${f.join(',')}]', gainDb: outGain, mono: mono);
}
