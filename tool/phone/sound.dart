import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:yfmp/app/services.dart';
import 'package:yfmp/core/logging/log.dart';
import 'package:yfmp/data/repositories/settings_repository.dart';
import 'package:yfmp/engine/audio/queue.dart';
import 'package:yfmp/engine/models.dart';

/// yfmp without its pages, on an iPhone of the simulator, for tool/phone/sound.py. It plays songs of its own, skips like somebody who
/// can't decide, and writes four times a second what it is doing.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final s = await AppServices.boot();
  runApp(const ColoredBox(color: Color(0xFFF5A524)));
  final dir = Directory('${Directory.systemTemp.path}/sound')..createSync(recursive: true);
  final log = File('${dir.path}/log.txt').openSync(mode: FileMode.write);
  final clock = Stopwatch()..start();
  var last = 0, longest = 0;
  Timer.periodic(const Duration(milliseconds: 20), (_) {
    final now = clock.elapsedMilliseconds;
    longest = math.max(longest, now - last);
    last = now;
  });
  final p = s.player;
  Timer.periodic(const Duration(milliseconds: 250), (_) {
    log.writeStringSync(
      '${jsonEncode({'t': DateTime.now().millisecondsSinceEpoch, 'song': p.state.track?.title, 'at': p.deckNow.player.state.position.inMilliseconds, 'playing': p.state.playing, 'away': p.away, 'error': p.state.error?.toString(), 'stuck': longest})}\n',
    );
    longest = 0;
  });
  await s.settings.set(Settings.crossfadeSec, int.parse(Platform.environment['CROSSFADE'] ?? '0'));
  final song = File('${dir.path}/song.wav')..writeAsBytesSync(_tone(240));
  final songs = [
    for (var i = 0; i < 40; i++) Track(id: 'local:$i', title: 'Song $i', artists: const [ArtistRef('X')], source: TrackSource.local, localPath: song.path),
  ];
  await p.playContext(const QueueContext(type: 'playlist', id: 'l', title: 'l'), songs);
  await Future<void>.delayed(const Duration(seconds: 4));
  for (var i = 0; i < 20; i++) {
    unawaited(p.next());
    await Future<void>.delayed(const Duration(milliseconds: 120));
  }
  log.writeStringSync('${jsonEncode({'t': DateTime.now().millisecondsSinceEpoch, 'skipped': true, 'log': Log.redact('ok')})}\n');
}

/// A quiet tone.
Uint8List _tone(int seconds) {
  const rate = 22050;
  final n = rate * 2 * seconds, b = ByteData(44 + n);
  for (final (at, t) in [(0, 'RIFF'), (8, 'WAVE'), (12, 'fmt '), (36, 'data')]) {
    for (var i = 0; i < 4; i++) {
      b.setUint8(at + i, t.codeUnitAt(i));
    }
  }
  for (final (at, v) in [(4, 36 + n), (16, 16), (24, rate), (28, rate * 2), (40, n)]) {
    b.setUint32(at, v, Endian.little);
  }
  for (final (at, v) in [(20, 1), (22, 1), (32, 2), (34, 16)]) {
    b.setUint16(at, v, Endian.little);
  }
  for (var i = 0; i < rate * seconds; i++) {
    b.setInt16(44 + i * 2, (math.sin(i * 440 * 2 * math.pi / rate) * 3000).round(), Endian.little);
  }
  return b.buffer.asUint8List();
}
