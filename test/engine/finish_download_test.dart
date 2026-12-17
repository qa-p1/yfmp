import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/engine/downloads/finish_download.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/native/yfmp_core.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('yfmp_finish'));
  tearDown(() => dir.deleteSync(recursive: true));

  const track = Track(
    id: 'abc123',
    title: 'Song',
    artists: [ArtistRef('One'), ArtistRef('Two')],
    albumTitle: 'Album',
    year: 2024,
    trackNo: 3,
    loudnessDb: 2,
  );

  test('the native core loads', () => expect(NativeCore.available, isTrue));

  test('a WebM download becomes a tagged .opus and the WebM is gone', () async {
    final src = File('${dir.path}/abc123.webm')..writeAsBytesSync(File('test/fixtures/short.webm').readAsBytesSync());
    final done = await finishDownload(src.path, tagsFor(track, lyrics: '[00:01.00]hi', coverPath: 'test/fixtures/cover.jpg'));
    expect(done.format, 'opus');
    expect(done.tagged, isTrue);
    expect(done.path, endsWith('.opus'));
    expect(src.existsSync(), isFalse);
    final head = File(done.path).openSync()..setPositionSync(0);
    expect(String.fromCharCodes(head.readSync(4)), 'OggS');
    head.closeSync();
  });

  test('an m4a download is tagged in place', () async {
    final src = File('${dir.path}/abc123.m4a')..writeAsBytesSync(File('test/fixtures/short.m4a').readAsBytesSync());
    final before = src.lengthSync();
    final done = await finishDownload(src.path, tagsFor(track));
    expect(done.path, src.path);
    expect(done.format, 'm4a');
    expect(done.tagged, isTrue);
    expect(src.lengthSync(), greaterThan(before));
  });

  test('a broken file is left alone', () async {
    final src = File('${dir.path}/bad.webm')..writeAsStringSync('not a webm');
    final done = await finishDownload(src.path, tagsFor(track));
    expect(done.path, src.path);
    expect(done.tagged, isFalse);
    expect(src.readAsStringSync(), 'not a webm');
  });

  test('synced lyrics become LRC, ReplayGain follows YouTube loudness', () {
    const l = Lyrics(provider: 'x', lines: [LyricLine(61500, 'a')]);
    expect(lyricsText(l), '[01:01.50]a');
    expect(tagsFor(track).replayGainDb, -6);
  });
}
