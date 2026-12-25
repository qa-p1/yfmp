@Tags(['mpv'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart' show MediaKit;
import 'package:yfmp/core/errors/app_failure.dart';
import 'package:yfmp/data/db/database.dart';
import 'package:yfmp/data/repositories/library_repository.dart';
import 'package:yfmp/data/repositories/settings_repository.dart';
import 'package:yfmp/data/repositories/sync_writer.dart';
import 'package:yfmp/engine/audio/playback_controller.dart';
import 'package:yfmp/engine/audio/queue.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/youtube/youtube_music.dart';

/// Songs are quiet WAV files on the disk, played by the real libmpv. Needs
/// YFMP_AUDIO_OUT=null where there is no sound card.
class _Files implements TrackLocator {
  _Files(this.dir);
  final Directory dir;
  final slow = <String, Duration>{};
  final broken = <String>{};

  /// Seconds of each song, 3 when nothing else is said.
  final seconds = <String, int>{};

  @override
  Future<String> urlFor(Track t, {bool playNow = false}) async {
    if (slow[t.id] case final d?) await Future<void>.delayed(d);
    if (broken.contains(t.id)) throw const UnplayableFailure('gone');
    final f = File('${dir.path}/${t.id.replaceAll(':', '_')}.wav');
    if (!f.existsSync()) await f.writeAsBytes(_wav(seconds[t.id] ?? 3));
    return f.path;
  }

  static Uint8List _wav(int seconds) {
    const rate = 8000;
    final n = rate * 2 * seconds, b = ByteData(44 + n);
    void s(int at, String t) {
      for (var i = 0; i < 4; i++) {
        b.setUint8(at + i, t.codeUnitAt(i));
      }
    }

    s(0, 'RIFF');
    b.setUint32(4, 36 + n, Endian.little);
    s(8, 'WAVE');
    s(12, 'fmt ');
    b
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, 1, Endian.little)
      ..setUint32(24, rate, Endian.little)
      ..setUint32(28, rate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little);
    s(36, 'data');
    b.setUint32(40, n, Endian.little);
    return b.buffer.asUint8List();
  }

  @override
  Future<void> warm(Track t) async {}
  @override
  Future<void> prebuffer(Track t) async {}
  @override
  void onNow(Track t) {}
  @override
  void release(String trackId) {}
  @override
  Future<double?> loudnessFor(Track t) async => null;
}

class _Yt implements YouTubeMusic {
  List<Track> songs = [];
  final of = <String, List<Track>>{};

  @override
  Future<List<Track>> radio(String videoId, {String? playlistId}) async {
    return of[videoId] ?? songs;
  }

  @override
  Object? noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Track _t(String id, {String? title, String artist = 'X'}) => Track(id: 'yt:$id', title: title ?? 'Song $id', artists: [ArtistRef(artist)]);

void main() {
  late AppDatabase db;
  late Directory dir;
  late _Files files;
  late _Yt yt;
  late SettingsRepository settings;
  late PlaybackController p;
  late List<String> heard;

  setUpAll(MediaKit.ensureInitialized);
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('yfmp_play');
    files = _Files(dir);
    yt = _Yt();
    final writer = SyncWriter(db, 'test');
    settings = SettingsRepository(db, writer);
    await settings.load();
    await settings.set(Settings.crossfadeSec, 1);
    p = PlaybackController(locator: files, library: LibraryRepository(db, writer), settings: settings, yt: yt, db: db);
    await p.init();
    heard = [];
    // Counted as heard only once its position really moves.
    p.positions.listen((pos) {
      final id = p.state.track?.id;
      if (id != null && pos.position > const Duration(milliseconds: 300) && (heard.isEmpty || heard.last != id)) heard.add(id);
    });
  });
  tearDown(() async {
    await p.dispose();
    // Its last notes to the database.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    await db.close();
    await dir.delete(recursive: true);
  });

  const all = QueueContext(type: 'playlist', id: 'l', title: 'l');

  Future<void> until(bool Function() ok, String what, {int seconds = 25}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (!ok()) {
      if (DateTime.now().isAfter(end)) {
        fail('$what. Heard $heard, now ${p.state.track?.id} at ${p.position.position}, playing ${p.state.playing}, buffering ${p.state.buffering}');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  group('crossfade', () {
    test('goes on from song to song', () async {
      await p.playContext(all, [_t('a'), _t('b'), _t('c'), _t('d')]);
      await until(() => heard.length == 4, 'stopped');
      expect(heard, ['yt:a', 'yt:b', 'yt:c', 'yt:d']);
    });

    test('goes on when the next song takes longer than the fade', () async {
      files.slow['yt:b'] = const Duration(seconds: 3);
      await p.playContext(all, [_t('a'), _t('b'), _t('c')]);
      await until(() => heard.length == 3, 'stopped');
    });

    test('goes on past a song that does not play', () async {
      files
        ..slow['yt:b'] = const Duration(milliseconds: 1500)
        ..broken.add('yt:b');
      await p.playContext(all, [_t('a'), _t('b'), _t('c')]);
      await until(() => heard.contains('yt:c'), 'stopped');
    });

    test('goes on after a song shorter than the fade', () async {
      files.seconds['yt:b'] = 1;
      await settings.set(Settings.crossfadeSec, 2);
      files.seconds['yt:a'] = 4;
      await p.playContext(all, [_t('a'), _t('b'), _t('c')]);
      await until(() => heard.contains('yt:c'), 'stopped');
    });

    test('Next while the next song is still loading plays that song once', () async {
      files.slow['yt:b'] = const Duration(seconds: 1);
      await p.playContext(all, [_t('a'), _t('b'), _t('c')]);
      await until(() => p.position.position > const Duration(milliseconds: 2100), 'never came near the end');
      await p.next();
      await Future<void>.delayed(const Duration(milliseconds: 900));
      expect(p.state.track?.id, 'yt:b');
      await until(() => heard.contains('yt:c'), 'stopped');
      expect(heard, ['yt:a', 'yt:b', 'yt:c']);
    });

    test('pause in the middle of a fade pauses, and play goes on', () async {
      await settings.set(Settings.crossfadeSec, 2);
      await p.playContext(all, [_t('a'), _t('b'), _t('c')]);
      await until(() => p.state.track?.id == 'yt:b', 'no fade');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await p.pause();
      await until(() => !p.state.playing, 'still says it plays', seconds: 2);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final at = p.position.position;
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(p.position.position, at);
      await p.play();
      await until(() => heard.contains('yt:c'), 'stopped');
    });
  });

  group('similar songs', () {
    test('when the queue runs out, new ones come without end', () async {
      await settings.set(Settings.crossfadeSec, 1);
      yt.songs = [for (var i = 0; i < 3; i++) _t('r$i', artist: 'R$i')];
      await p.playContext(all, [_t('a')]);
      await until(() => heard.length >= 3, 'stopped');
      yt.songs = [for (var i = 3; i < 6; i++) _t('r$i', artist: 'R$i')];
      await until(() => heard.length >= 6, 'stopped');
    });

    test('a song from search brings similar songs, not other versions of itself, and not on top of the last ones', () async {
      final room = _t('room', title: 'Hotel Room', artist: 'Someone');
      yt.songs = [
        room,
        _t('v1', title: 'Hotel Room (slowed + reverb)', artist: 'Slowed Songs'),
        _t('v2', title: 'hotel room - sped up', artist: 'Someone'),
        _t('v3', title: 'Hotel Room', artist: 'A cover band'),
        _t('v4', title: 'Another One slowed and reverbed', artist: 'Slowed Songs'),
        _t('s1', title: 'Stress Relief', artist: 'Late Night'),
        for (var i = 0; i < 48; i++) _t('n$i', artist: 'N$i'),
      ];
      await p.startRadio(room);
      final first = [for (final u in p.queue.upcoming) u.track.title];
      expect(first, contains('Stress Relief'));
      expect(first.where((t) => t.toLowerCase().contains(RegExp('hotel room|slowed'))), isEmpty);
      expect(first.length, lessThanOrEqualTo(25));

      yt.songs = [for (var i = 0; i < 50; i++) _t('m$i', artist: 'M$i')];
      await p.startRadio(_t('other', title: 'Other'));
      expect(p.queue.upcoming.length, lessThanOrEqualTo(25));
      expect(p.queue.upcoming.every((u) => u.track.id.startsWith('yt:m')), isTrue, reason: 'songs of the last search are gone');
    });

    test('a song YouTube knows little about borrows from its best match', () async {
      yt.of
        ..['rare'] = [_t('near', artist: 'N')]
        ..['near'] = [for (var i = 0; i < 30; i++) _t('n$i', artist: 'N$i')];
      await p.startRadio(_t('rare'));
      expect(p.queue.upcoming.length, 20);
      expect(p.queue.upcoming.map((u) => u.track.id), contains('yt:near'));
    });

    test('songs you queued yourself stay', () async {
      yt.songs = [_t('m1', artist: 'M')];
      await p.startRadio(_t('a'));
      p.addToQueue([_t('mine')]);
      await p.startRadio(_t('b'));
      expect(p.queue.upNext.map((t) => t.id), ['yt:mine']);
    });
  });
}
