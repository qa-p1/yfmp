// ignore_for_file: avoid_multiple_declarations_per_line, unnecessary_raw_strings
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/legacy.dart';
import 'package:yfmp/app/app.dart';
import 'package:yfmp/app/providers.dart';
import 'package:yfmp/app/services.dart';
import 'package:yfmp/core/errors/app_failure.dart';
import 'package:yfmp/data/repositories/settings_repository.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/engine/platform/desktop/desktop_integration.dart';

import 'package:yfmp/engine/youtube/playback_resolver.dart';
import 'package:yfmp/engine/youtube/youtube_music.dart';

/// The whole yfmp, used by somebody who taps, swipes, types, skips and goes back without any sense, for tool/monkey/run.py. Only YouTube
/// is played here: slow, and now and then it fails. Two things may never happen: an error in the app, and music that should play and
/// does not.
///
/// MONKEY is the way through it, LONG how many seconds, WIDE=1 a computer's window instead of a phone's.
Future<void> main() async {
  final env = Platform.environment;
  final way = int.parse(env['MONKEY'] ?? '1'), seconds = int.parse(env['LONG'] ?? '60'), wide = env['WIDE'] == '1';
  final dice = Random(way), did = <String>[], broken = <String, String>{};
  void fault(String what, [StackTrace? st]) {
    final at = RegExp(r'(?:yfmp/(?:lib|packages)/|package:yf(?:mp|_kit)/)[^ )]+').allMatches('$what\n$st').map((m) => m[0]!).toSet().take(5).join(' ');
    if (st != null) stdout.writeln('$what\n$st');
    broken['${what.split('\n').where((x) => x.trim().isNotEmpty).take(3).join(' ')} at $at'] ??= did.skip(max(0, did.length - 8)).join(', ');
  }

  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (d) => fault(d.exceptionAsString(), StackTrace.fromString('$d\n${d.stack}'));
    await DesktopIntegration.prepareWindow();
    final net = await _Net.start(dice);
    final s = await AppServices.boot(youtube: (it) => _YouTube(it, dice), links: (it) => _Links(it, net));
    await windowManager.setMinimumSize(const Size(200, 200));
    await windowManager.setSize(wide ? const Size(1280, 820) : const Size(400, 860));
    await s.settings.set(Settings.crossfadeSec, way.isEven ? 6 : 0);
    if (way % 4 != 0) await s.db.kvSet('onboarded', '1');
    runApp(
      ProviderScope(
        retry: providerRetry,
        overrides: [servicesProvider.overrideWithValue(s)],
        child: YfmpApp(onboarded: way % 4 != 0),
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(s.afterFirstFrame()));
    await Future<void>.delayed(const Duration(seconds: 2));

    // Music that should play, does. A song may need a while to come, but not longer than this.
    var still = 0, heard = 0;
    Duration? last;
    final watch = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final st = s.player.state, at = s.player.position.position;
      if (st.track == null || !st.playing || s.player.away) {
        still = 0;
      } else if (at != last) {
        still = 0;
        heard++;
      } else if (++still == 40) {
        fault('music stands still for 20 s: ${st.track!.title} at $at, loading ${st.buffering}, ${st.error}');
      }
      last = at;
    });

    final size = WidgetsBinding.instance.platformDispatcher.views.first.physicalSize / WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    var finger = 0;
    Future<void> touch(Offset from, {Offset by = Offset.zero, int ms = 40}) async {
      final id = ++finger, g = GestureBinding.instance, began = DateTime.now();
      Duration t() => DateTime.now().difference(began) + Duration(milliseconds: began.millisecondsSinceEpoch);
      g.handlePointerEvent(PointerDownEvent(pointer: id, position: from, timeStamp: t()));
      final steps = max(1, ms ~/ 16);
      var p = from;
      for (var i = 1; i <= steps; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 16));
        if (by == Offset.zero) continue;
        final to = from + by * (i / steps);
        g.handlePointerEvent(PointerMoveEvent(pointer: id, position: to, delta: to - p, timeStamp: t()));
        p = to;
      }
      g.handlePointerEvent(PointerUpEvent(pointer: id, position: p, timeStamp: t()));
    }

    final clock = Stopwatch()..start();
    var steps = 0;
    while (clock.elapsed.inSeconds < seconds) {
      steps++;
      final p = Offset(dice.nextDouble() * size.width, dice.nextDouble() * size.height), to = '${p.dx.round()},${p.dy.round()}';
      switch (dice.nextInt(16)) {
        case <= 6:
          did.add('tap $to');
          await touch(p);
        case 7 || 8:
          final by = Offset(0, (dice.nextDouble() - .5) * 900);
          did.add('scroll $to by ${by.dy.round()}');
          await touch(p, by: by, ms: 60 + dice.nextInt(200));
        case 9:
          final by = Offset((dice.nextDouble() - .5) * 400, (dice.nextDouble() - .5) * 60);
          did.add('swipe $to by ${by.dx.round()}');
          await touch(p, by: by, ms: 60 + dice.nextInt(200));
        case 10:
          did.add('hold $to');
          await touch(p, ms: 700);
        case 11 || 12:
          did.add('back');
          // The way the phone asks for it. On the first page nothing happens, instead of the end of the app.
          RouterDelegate<Object?>? pages;
          void look(Element e) {
            if (e.widget case final Router<Object?> r) pages ??= r.routerDelegate;
            if (pages == null) e.visitChildren(look);
          }
          WidgetsBinding.instance.rootElement?.visitChildren(look);
          unawaited(pages?.popRoute());
        case 13:
          final field = FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>();
          if (field == null) break;
          final text = ['love', '', 'a b', 'https://music.youtube.com/watch?v=abcdefghijk', '😀', 'x' * 80][dice.nextInt(6)];
          did.add('type "$text"');
          field.userUpdateTextEditingValue(
            TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            ),
            SelectionChangedCause.keyboard,
          );
          if (dice.nextBool()) field.widget.onSubmitted?.call(text);
        case 14:
          final n = 1 + dice.nextInt(8);
          did.add('next $n times');
          for (var i = 0; i < n; i++) {
            unawaited(s.player.next());
            await Future<void>.delayed(Duration(milliseconds: dice.nextInt(200)));
          }
        case 15:
          if (dice.nextInt(3) > 0) break;
          final d = s.player.state.duration;
          did.add('near the end');
          if (d > const Duration(seconds: 12)) unawaited(s.player.seek(d - const Duration(seconds: 9)));
      }
      await Future<void>.delayed(Duration(milliseconds: dice.nextInt(5) == 0 ? 1100 : dice.nextInt(260)));
      // Most of the time there should be music.
      if (!s.player.state.playing && steps % 12 == 0) {
        did.add('play');
        unawaited(s.player.state.track == null ? s.player.playTrack(_t(dice.nextInt(400))) : s.player.play());
      }
    }
    watch.cancel();
    stdout.writeln('way $way: $steps steps, ${heard ~/ 2} s of music, ${broken.length} faults');
  }, (e, st) => fault('$e', st));
  for (final e in broken.entries) {
    stdout.writeln('!! ${e.key}  <-  ${e.value}');
  }
  await stdout.flush();
  exit(broken.isEmpty ? 0 : 1);
}

const _names = ['Tum Hi Ho', 'A', 'The Very Long Title of a Song That Goes On and On (Extended Live Version at the Old Theatre) [Remastered]', '夜に駆ける', 'Señorita', 'Lofi 😀'];
Track _t(int n) => Track(
  id: 'yt:m${'$n'.padLeft(10, '0')}',
  title: '${_names[n % 6]} $n',
  artists: [ArtistRef(n % 7 == 0 ? 'An Artist With Quite a Long Name and Friends' : 'Artist ${n % 9}', 'yt:UC${n % 9}'), if (n % 4 == 0) const ArtistRef('Somebody')],
  albumId: n.isEven ? 'yt:MPREb_${n % 12}' : null,
  albumTitle: n.isEven ? 'Album ${n % 12}' : null,
  durationMs: (18 + n % 30) * 1000,
  trackNo: n % 12 + 1,
);
List<Track> _some(int from, int n) => [for (var i = 0; i < n; i++) _t((from * 13 + i) % 400)];
AlbumRef _album(int n) => AlbumRef(id: 'yt:MPREb_$n', title: 'Album $n', artists: [ArtistRef('Artist ${n % 9}', 'yt:UC${n % 9}')], year: 2000 + n % 25);
ArtistSummary _artist(int n) => ArtistSummary(id: 'yt:UC${n % 9}', name: 'Artist ${n % 9}');
PlaylistRef _list(int n) => PlaylistRef(id: 'ytpl:PL$n', title: 'Playlist $n', subtitle: '50 songs');

class _YouTube extends YouTubeMusic {
  _YouTube(super.it, this.dice);
  final Random dice;

  Future<T> _slow<T>(T Function() make) async {
    await Future<void>.delayed(Duration(milliseconds: 60 + dice.nextInt(900)));
    if (dice.nextInt(12) == 0) throw const NetworkFailure('monkey');
    return make();
  }

  @override
  Future<List<Shelf>> home() => _slow(
    () => [
      Shelf(title: 'Quick picks', key: 'quick-picks', items: [for (final t in _some(1, 20)) TrackItem(t)]),
      Shelf(title: 'Albums for you', items: [for (var i = 0; i < 9; i++) AlbumItem(_album(i))]),
      Shelf(title: 'Artists', items: [for (var i = 0; i < 9; i++) ArtistItem(_artist(i))]),
      Shelf(title: 'Playlists', items: [for (var i = 0; i < 9; i++) PlaylistItem(_list(i))]),
      const Shelf(title: 'Nothing here', items: []),
    ],
  );
  @override
  Future<ChartResult> chart(String country) => _slow(() => ChartResult(title: 'Top songs', tracks: _some(3, 40), topArtists: [for (var i = 0; i < 9; i++) _artist(i)]));
  @override
  Future<List<AlbumRef>> newReleases() => _slow(() => [for (var i = 0; i < 12; i++) _album(i)]);
  @override
  Future<List<MoodCategory>> moods() => _slow(() => [for (var i = 0; i < 12; i++) MoodCategory(title: 'Mood $i', browseId: 'mood$i', params: 'p$i', colorArgb: 0xFF884422 + i * 999)]);
  @override
  Future<List<Shelf>> moodPage(MoodCategory m) => home();
  @override
  Future<List<String>> suggestions(String query) => _slow(() => [for (var i = 0; i < 6; i++) '$query $i']);
  @override
  Future<SearchResults> search(String query, {SearchFilter filter = SearchFilter.all, String? continuation}) => _slow(
    () => query.length > 60
        ? const SearchResults()
        : SearchResults(
            top: TrackItem(_t(query.length)),
            songs: _some(query.length, 20),
            albums: [for (var i = 0; i < 5; i++) _album(i)],
            artists: [for (var i = 0; i < 5; i++) _artist(i)],
            playlists: [for (var i = 0; i < 5; i++) _list(i)],
            continuation: continuation == null ? 'more' : null,
          ),
  );
  @override
  Future<Album> album(String browseId) => _slow(() => Album(ref: _album(int.tryParse(browseId.split('_').last) ?? 1), tracks: _some(browseId.hashCode % 30, 12), description: 'About it. ' * 30));
  @override
  Future<ArtistPage> artist(String channelId) => _slow(
    () => ArtistPage(
      summary: _artist(int.tryParse(channelId.replaceAll(RegExp(r'\D'), '')) ?? 1),
      topSongs: _some(channelId.hashCode % 30, 10),
      albums: [for (var i = 0; i < 8; i++) _album(i)],
      singles: [for (var i = 8; i < 12; i++) _album(i)],
      related: [for (var i = 0; i < 6; i++) _artist(i)],
      description: 'Who this is. ' * 40,
    ),
  );
  @override
  Future<RemotePlaylist> playlist(String playlistId, {String? continuation}) =>
      _slow(() => RemotePlaylist(ref: _list(playlistId.hashCode % 9), tracks: _some(playlistId.hashCode % 30, 50), author: 'Somebody'));
  @override
  Future<List<Track>> radio(String videoId, {String? playlistId}) => _slow(() => _some(videoId.hashCode % 40, 25));
  @override
  Future<List<Track>> playlistQueue(String playlistId) => _slow(() => _some(playlistId.hashCode % 30, 25));
  @override
  Future<List<Track>> related(String videoId) => _slow(() => _some(videoId.hashCode % 40, 20));
  @override
  Future<String?> lyrics(String videoId) => _slow(() => videoId.hashCode.isEven ? null : List.generate(40, (i) => 'Line $i of the words').join('\n'));
}

class _Links extends PlaybackResolver {
  _Links(super.it, this.net);
  final _Net net;
  @override
  Future<ResolvedStream> resolve(String videoId, {StreamQuality quality = StreamQuality.high, int? preferItag}) async {
    await Future<void>.delayed(Duration(milliseconds: 200 + net.dice.nextInt(1200)));
    final n = int.parse(videoId.substring(1));
    if (n % 37 == 5) throw const UnplayableFailure('monkey');
    if (net.dice.nextInt(20) == 0) throw const NetworkFailure('monkey');
    return ResolvedStream(
      url: 'http://127.0.0.1:${net.port}/v?n=${18 + n % 30}',
      client: 'MONKEY',
      itag: 251,
      mimeType: 'audio/wav',
      bitrate: 160000,
      contentLength: _Net.wav(18 + n % 30).length,
      expiresAt: DateTime.now().add(const Duration(hours: 5)),
      userAgent: 'monkey',
    );
  }
}

/// Sends the songs, not faster than a phone's internet, and hangs up in the middle now and then.
class _Net {
  _Net(this.dice, this.port);
  final Random dice;
  final int port;

  static final _made = <int, Uint8List>{};
  static Uint8List wav(int seconds) => _made[seconds] ??= () {
    const rate = 24000;
    final n = rate * 2 * seconds, b = ByteData(44 + n);
    for (final (at, t) in [(0, 'RIFF'), (8, 'WAVE'), (12, 'fmt '), (36, 'data')]) {
      b.buffer.asUint8List().setAll(at, ascii.encode(t));
    }
    for (final (at, v) in [(4, 36 + n), (16, 16), (24, rate), (28, rate * 2), (40, n)]) {
      b.setUint32(at, v, Endian.little);
    }
    for (final (at, v) in [(20, 1), (22, 1), (32, 2), (34, 16)]) {
      b.setUint16(at, v, Endian.little);
    }
    return b.buffer.asUint8List();
  }();

  static Future<_Net> start(Random dice) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((q) async {
      try {
        final all = wav(int.parse(q.uri.queryParameters['n']!));
        final asked = q.uri.queryParameters['range'] ?? RegExp(r'bytes=(.*)').firstMatch(q.headers.value('range') ?? '')?[1] ?? '0-';
        final r = asked.split('-'), from = int.parse(r[0]), end = min(int.tryParse(r[1]) ?? all.length, all.length - 1);
        await Future<void>.delayed(Duration(milliseconds: 60 + dice.nextInt(300)));
        q.response.contentLength = end - from + 1;
        final off = dice.nextInt(15) == 0;
        for (var p = from; p <= end; p += 32768) {
          q.response.add(Uint8List.sublistView(all, p, min(p + 32768, end + 1)));
          await q.response.flush();
          if (off && p - from > 200000) return (await q.response.detachSocket(writeHeaders: false)).destroy();
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        await q.response.close();
      } on Object {
        // Hung up, or a question that has no answer.
        await q.response.close().then((_) {}, onError: (_) {});
      }
    });
    return _Net(dice, server.port);
  }
}
