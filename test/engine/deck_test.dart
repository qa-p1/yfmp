@Tags(['mpv'])
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:yfmp/engine/audio/deck.dart';
import 'package:yfmp/engine/audio/filter_chain.dart';

/// Real libmpv. Needs YFMP_AUDIO_OUT=null where there is no sound card.
void main() {
  final song = File('test/fixtures/short.webm').absolute.path;

  Future<bool> plays(Deck d) async {
    final started = Completer<void>();
    final sub = d.player.stream.position.listen((p) {
      if (p > const Duration(milliseconds: 200) && !started.isCompleted) started.complete();
    });
    var ok = true;
    await started.future.timeout(const Duration(seconds: 8), onTimeout: () => ok = false);
    await sub.cancel();
    return ok;
  }

  setUpAll(MediaKit.ensureInitialized);
  setUp(() => Deck.filtersBroken = false);

  test('a song plays with the sound chain the phone builds use', () async {
    final d = Deck('t');
    await d.configure();
    const snd = SoundSettings(eqEnabled: true, mono: true, gains: [6, 5, 4, 2, 0, -1, -1, 0, 1, 2]);
    await d.applyChain(buildAudioChain(snd, trackGainDb: -6, support: FilterSupport.bundled));
    await d.open(song, 'yt:a');
    expect(await plays(d), isTrue);
    expect(Deck.filtersBroken, isFalse);
    await d.dispose();
  });

  test('a filter the player lacks no longer leaves the song stuck at 0:00', () async {
    final d = Deck('t');
    await d.configure();
    await d.setFilter('lavfi=[nosuchfilter=g=1]');
    await d.open(song, 'yt:a');
    expect(await plays(d), isTrue);
    expect(Deck.filtersBroken, isTrue);
    await d.dispose();
  });
}
