@Tags(['mpv'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audio_session/audio_session.dart' show AudioInterruptionEvent, AudioInterruptionType;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart' show MediaKit;
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/data/repositories/settings_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/audio/playback_controller.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/platform/media_session/sound_focus.dart';
import 'package:yfmp/engine/youtube/youtube_music.dart';

/// A phone with one speaker, which a call or another app can have.
class _Phone implements PhoneSound {
  final _events = StreamController<AudioInterruptionEvent>.broadcast();
  final _lost = StreamController<void>.broadcast();
  bool other = false;
  bool call = false;
  bool strange = false;
  bool awake = false;

  @override
  Stream<AudioInterruptionEvent> get interruptions => _events.stream;
  @override
  Stream<void> get lost => _lost.stream;
  @override
  Future<bool?> take() async => strange ? null : !(other || call);
  @override
  Future<bool> othersPlay() async => other;
  @override
  Future<void> waiting(bool on) async => awake = on;
}

class _Song implements TrackLocator {
  @override
  Future<String> urlFor(Track t, {bool playNow = false}) async => song.path;
  static late File song;
  @override
  Object? noSuchMethod(Invocation i) => i.memberName == #loudnessFor ? Future<double?>.value() : Future<void>.value();
}

class _Yt implements YouTubeMusic {
  @override
  Future<List<Track>> radio(String videoId, {String? playlistId}) async => const [];
  @override
  Object? noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late AppDatabase db;
  late PlaybackController p;
  late SoundFocus focus;
  late _Phone phone;

  setUpAll(() {
    MediaKit.ensureInitialized();
    // Two quiet minutes.
    const n = 8000 * 2 * 120;
    final b = ByteData(44 + n);
    for (final (at, t) in [(0, 'RIFF'), (8, 'WAVE'), (12, 'fmt '), (36, 'data')]) {
      for (var i = 0; i < 4; i++) {
        b.setUint8(at + i, t.codeUnitAt(i));
      }
    }
    for (final (at, v) in [(4, 36 + n), (16, 16), (24, 8000), (28, 16000), (40, n)]) {
      b.setUint32(at, v, Endian.little);
    }
    for (final (at, v) in [(20, 1), (22, 1), (32, 2), (34, 16)]) {
      b.setUint16(at, v, Endian.little);
    }
    _Song.song = File('${Directory.systemTemp.createTempSync('yfmp_focus').path}/a.wav')..writeAsBytesSync(b.buffer.asUint8List());
  });
  tearDownAll(() => _Song.song.parent.deleteSync(recursive: true));
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final writer = SyncWriter(db, 'test'), settings = SettingsRepository(db, writer);
    await settings.load();
    p = PlaybackController(locator: _Song(), library: LibraryRepository(db, writer), settings: settings, yt: _Yt(), db: db);
    await p.init();
    phone = _Phone();
    focus = SoundFocus(p, phone, every: const Duration(milliseconds: 200))..start();
    await p.playTrack(const Track(id: 'yt:a', title: 'A', artists: [ArtistRef('X')]));
  });
  tearDown(() async {
    await focus.dispose();
    await p.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await db.close();
  });

  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));
  Future<void> heard(bool on, String why) async {
    for (var i = 0; i < 40 && p.state.playing != on; i++) {
      await wait(50);
    }
    expect(p.state.playing, on, reason: '$why (the button)');
    // What the player said last may still be on its way.
    await wait(250);
    final a = p.deckNow.player.state.position;
    // mpv without a real speaker tells its place only now and then.
    await wait(on ? 1100 : 400);
    expect(p.deckNow.player.state.position != a, on, reason: '$why: from $a to ${p.deckNow.player.state.position}');
  }

  void begins() => phone._events.add(AudioInterruptionEvent(true, AudioInterruptionType.unknown));
  void ends(AudioInterruptionType t) => phone._events.add(AudioInterruptionEvent(false, t));

  test('a call: silent during it, back after it', () async {
    await heard(true, 'before');
    phone.call = true;
    begins();
    await heard(false, 'the phone rings');
    expect(phone.awake, isTrue);
    await wait(900);
    await heard(false, 'still in the call');
    phone.call = false;
    ends(AudioInterruptionType.pause);
    await heard(true, 'after the call');
    expect(phone.awake, isFalse);
  });

  test('reels in another app, which never says that it is over', () async {
    await heard(true, 'before');
    phone.other = true;
    begins();
    await heard(false, 'a reel');
    // Between two reels it is quiet for a moment.
    phone.other = false;
    await wait(150);
    phone.other = true;
    await wait(500);
    await heard(false, 'the next reel');
    phone.other = false;
    await heard(true, 'the other app is closed');
  });

  test('the end is told without "go on"', () async {
    phone.other = true;
    begins();
    await heard(false, 'during it');
    phone.other = false;
    ends(AudioInterruptionType.unknown);
    await heard(true, 'after it');
  });

  test('ten times in a row', () async {
    for (var i = 0; i < 10; i++) {
      begins();
      await wait(30);
      ends(AudioInterruptionType.pause);
      await wait(30);
    }
    await heard(true, 'after all of them');
  });

  test('a phone that refuses without a reason is tried anyway', () async {
    phone.strange = true;
    begins();
    await heard(false, 'during it');
    await heard(true, 'after it');
  });

  test('paused by hand stays paused, whatever happens around it', () async {
    await heard(true, 'before');
    await p.pause();
    begins();
    await wait(300);
    ends(AudioInterruptionType.pause);
    await wait(700);
    await heard(false, 'paused');
  });

  test('pressing play during it wins, and so does pause', () async {
    phone.other = true;
    begins();
    await heard(false, 'during it');
    phone.other = false;
    await p.play();
    await heard(true, 'play');
    begins();
    await wait(50);
    await p.pause();
    ends(AudioInterruptionType.pause);
    await wait(700);
    await heard(false, 'pause');
  });

  test('headphones pulled out: quiet, and it stays so', () async {
    await heard(true, 'before');
    phone._lost.add(null);
    await wait(900);
    await heard(false, 'after');
  });

  test('a voice that shows the way: quieter, then as before', () async {
    await heard(true, 'before');
    phone._events.add(AudioInterruptionEvent(true, AudioInterruptionType.duck));
    await wait(100);
    expect(p.deckNow.volume, closeTo(30, 1));
    phone._events.add(AudioInterruptionEvent(false, AudioInterruptionType.duck));
    await wait(100);
    expect(p.deckNow.volume, closeTo(100, 1));
    await heard(true, 'after');
  });
}
