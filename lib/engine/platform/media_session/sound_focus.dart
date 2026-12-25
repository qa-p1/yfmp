import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';

import '../../../core/logging/log.dart';
import '../../audio/playback_controller.dart';

/// What the phone tells about the sound that all apps share.
abstract interface class PhoneSound {
  Stream<AudioInterruptionEvent> get interruptions;

  /// Headphones or a speaker are gone.
  Stream<void> get lost;

  /// Takes the sound. Null when it can't be told whether it worked.
  Future<bool?> take();

  /// Another app makes a sound now.
  Future<bool> othersPlay();

  /// The music waits. The phone should not put yfmp to sleep right away.
  Future<void> waiting(bool on);
}

/// Pauses for calls, videos in other apps and the voice of the phone, and
/// goes on after them (spec 04 §16). Never when a person paused the music.
///
/// Most of the time the phone says when it is over. Not always: an app that
/// is closed with its video still on often tells nobody. So as long as the
/// music waits this also looks whether it has become quiet.
class SoundFocus {
  SoundFocus(this.player, this.phone, {this.every = const Duration(seconds: 2)});
  final PlaybackController player;
  final PhoneSound phone;
  final Duration every;
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _timer;
  int _quiet = 0;
  int _unsure = 0;
  bool _busy = false;

  void start() {
    player.takeSound = _take;
    _subs
      ..add(phone.interruptions.listen(_event))
      ..add(
        phone.lost.listen((_) {
          Log.i('sound', 'headphones gone');
          unawaited(player.pause());
        }),
      )
      ..add(player.states.map((_) => player.away).distinct().listen(_away));
  }

  Future<bool> _take() async {
    final got = await phone.take();
    if (got != null) {
      _unsure = 0;
      return got;
    }
    // Some phones refuse without a reason. Better to try than to stay silent.
    return ++_unsure >= 3;
  }

  void _event(AudioInterruptionEvent e) {
    Log.i('sound', 'interruption ${e.begin ? 'begins' : 'ends'}: ${e.type.name}');
    if (e.type == AudioInterruptionType.duck) {
      unawaited(player.quieter(e.begin));
    } else if (e.begin) {
      unawaited(player.interrupted());
    } else {
      unawaited(player.interruptionOver());
    }
  }

  void _away(bool away) {
    _timer?.cancel();
    _quiet = _unsure = 0;
    unawaited(phone.waiting(away));
    if (away) _timer = Timer.periodic(every, (_) => unawaited(look()));
  }

  /// Is it quiet? Twice in a row, because between two videos it is for a
  /// moment too. Once is enough when yfmp was just opened ([now]).
  Future<void> look({bool now = false}) async {
    if (!player.away || _busy) return;
    _busy = true;
    try {
      if (await phone.othersPlay()) {
        _quiet = 0;
      } else if (++_quiet >= 2 || now) {
        await player.interruptionOver();
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> dispose() async {
    _timer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
  }
}

/// The real one, on iPhones and Android.
class DeviceSound implements PhoneSound {
  DeviceSound._(this._s);
  final AudioSession _s;
  static const _channel = MethodChannel('yfmp/sound');

  static Future<DeviceSound> open() async {
    final s = await AudioSession.instance;
    // Music: plays with the silent switch on and in the background.
    await s.configure(const AudioSessionConfiguration.music());
    return DeviceSound._(s);
  }

  @override
  Stream<AudioInterruptionEvent> get interruptions => _s.interruptionEventStream;
  @override
  Stream<void> get lost => _s.becomingNoisyEventStream;

  @override
  Future<bool?> take() async {
    try {
      return await _s.setActive(true);
    } on PlatformException catch (e) {
      Log.d('sound', 'not ours now: ${e.code} ${e.message}');
      // AVAudioSession's codes for a call, for another app that is on, for Siri, and for "not from the background".
      const taken = {'561017449', '560557684', '1936290409', '561015905'};
      return taken.contains(e.code) ? false : null;
    }
  }

  @override
  Future<bool> othersPlay() async {
    try {
      return Platform.isIOS ? await AVAudioSession().isOtherAudioPlaying : await AndroidAudioManager().isMusicActive();
    } on Object catch (e) {
      Log.d('sound', 'cannot hear the others: $e');
      return true;
    }
  }

  @override
  Future<void> waiting(bool on) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>('waiting', on);
    } on Object catch (e) {
      Log.d('sound', 'no time to wait: $e');
    }
  }
}
