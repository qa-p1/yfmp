import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/audio/filter_chain.dart';

/// Every lavfi filter name inside an `af` value.
Set<String> filtersIn(String af) {
  if (af.isEmpty) return {};
  final inner = RegExp(r'^lavfi=\[(.*)\]$').firstMatch(af)!.group(1)!;
  return {for (final part in inner.split(',')) part.split('=').first};
}

void main() {
  const s = SoundSettings();
  final bass = const SoundSettings(eqEnabled: true, preampDb: -2).copyWith(gains: eqPresets['Bass boost']);

  group('on the libmpv that ships with Android, iOS, macOS and Windows', () {
    const only = FilterSupport.bundled;

    test('the default sound uses no filter the build lacks', () {
      for (final gain in [null, -7.5, 3.0]) {
        final c = buildAudioChain(s, trackGainDb: gain, support: only);
        expect(filtersIn(c.af).difference(only.names), isEmpty, reason: 'gain $gain gave ${c.af}');
      }
    });

    test('every setting combination only uses filters the build has', () {
      for (final eq in [false, true]) {
        for (final mono in [false, true]) {
          for (final bal in [-0.5, 0.0, 0.7]) {
            for (final gain in [null, -9.0, 4.0]) {
              final st = bass.copyWith(eqEnabled: eq, mono: mono, balance: bal);
              final c = buildAudioChain(st, trackGainDb: gain, support: only);
              expect(filtersIn(c.af).difference(only.names), isEmpty, reason: c.af);
            }
          }
        }
      }
    });

    test('loudness and preamp go to the player volume instead', () {
      expect(buildAudioChain(s, trackGainDb: -7.5, support: only).gainDb, -7.5);
      expect(buildAudioChain(bass, trackGainDb: -7.5, support: only).gainDb, -9.5);
      expect(buildAudioChain(s, support: only).gainDb, 0);
    });

    test('EQ still works through the equalizer filter', () {
      final c = buildAudioChain(bass, support: only);
      expect(filtersIn(c.af), {'equalizer'});
      expect(c.af, contains('f=32:'));
      expect(c.af, contains('f=16000:'));
    });

    test('mono uses the player downmix', () {
      expect(buildAudioChain(s.copyWith(mono: true), support: only).mono, isTrue);
    });
  });

  group('with a full FFmpeg (Linux)', () {
    const full = FilterSupport.full;

    test('keeps the filter chain as before', () {
      final c = buildAudioChain(bass.copyWith(balance: 0.5), trackGainDb: -7.5, support: full);
      expect(c.gainDb, 0);
      expect(c.mono, isFalse);
      expect(filtersIn(c.af), {'volume', 'lowshelf', 'equalizer', 'highshelf', 'pan', 'alimiter'});
      expect(buildAudioChain(s, support: full).af, 'lavfi=[dynaudnorm=f=500:g=31:m=5]');
    });

    test('plain settings with a known loudness of 0 need no filter', () {
      expect(buildAudioChain(s, trackGainDb: 0, support: full).af, '');
    });
  });

  test('volume for a gain follows mpv cubic volume curve', () {
    expect(mpvVolumeFor(100, 0), 100);
    expect(mpvVolumeFor(100, -20 * 3), closeTo(10, 1e-9));
    expect(mpvVolumeFor(100, 6), closeTo(125.89, 0.01));
    expect(mpvVolumeFor(50, 0), 50);
    expect(mpvVolumeFor(100, 60), 130, reason: 'capped at mpv volume-max');
  });
}
