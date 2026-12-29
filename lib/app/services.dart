import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:http/http.dart' as http;
import 'package:media_kit/media_kit.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../core/errors/app_failure.dart';
import '../core/logging/log.dart';
import '../data/db/database.dart';
import '../data/repositories/cache_repository.dart';
import '../data/repositories/library_repository.dart';
import '../data/repositories/playlist_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/sync_writer.dart';
import '../engine/artwork/artwork_store.dart';
import '../engine/audio/playback_controller.dart';
import '../engine/audio/stream_service.dart';
import '../engine/backup/backup_service.dart';
import '../engine/downloads/download_manager.dart';
import '../engine/insights/insights.dart';
import '../engine/local_files/local_library.dart';
import '../engine/lyrics/lrclib.dart';
import '../engine/lyrics/lyrics_service.dart';
import '../engine/platform/desktop/desktop_integration.dart';
import '../engine/platform/media_session/audio_handler.dart';
import '../engine/platform/media_session/smtc_adapter.dart';
import '../engine/platform/media_session/sound_focus.dart';
import '../engine/platform/mobile_data.dart';
import '../engine/platform/widgets/widget_writer.dart';
import '../engine/recommendations/home_feed.dart';
import '../engine/recommendations/mixes.dart';
import '../engine/recommendations/palette.dart';
import '../engine/recommendations/personal_home.dart';
import '../engine/recommendations/taste_service.dart';
import '../engine/sync/connect/connect_service.dart';
import '../engine/sync/secure_store.dart';
import '../engine/sync/sync_engine.dart';
import '../engine/update/update_checker.dart';
import '../engine/youtube/playback_resolver.dart';
import '../engine/youtube/regions.dart';
import '../engine/youtube/remote_config.dart';
import '../engine/youtube/transport.dart';
import '../engine/youtube/youtube_music.dart';
import 'connectivity.dart';

String platformName() => switch (Platform.operatingSystem) {
  'android' => 'android',
  'ios' => 'ios',
  'macos' => 'macos',
  'windows' => 'windows',
  _ => 'linux',
};

String defaultDeviceName() => switch (Platform.operatingSystem) {
  'android' => 'Android phone',
  'ios' => 'iPhone',
  'macos' => 'Mac',
  'windows' => 'Windows PC',
  _ => 'Linux PC',
};

/// Everything created once in [AppServices.boot] (spec 05 §5) and exposed
/// to widgets through providers. No other globals.
class AppServices {
  AppServices._({
    required this.db,
    required this.deviceId,
    required this.version,
    required this.dirs,
    required this.writer,
    required this.settings,
    required this.library,
    required this.playlists,
    required this.cache,
    required this.innerTube,
    required this.yt,
    required this.resolver,
    required this.streams,
    required this.player,
    required this.lyrics,
    required this.downloads,
    required this.local,
    required this.mixes,
    required this.personal,
    required this.taste,
    required this.home,
    required this.palettes,
    required this.insights,
    required this.backup,
    required this.updates,
    required this.remoteConfig,
    required this.secure,
    required this.sync,
    required this.connect,
    required this.connectivity,
  });

  final AppDatabase db;
  final String deviceId;
  final String version;
  final AppDirs dirs;
  final SyncWriter writer;
  final SettingsRepository settings;
  final LibraryRepository library;
  final PlaylistRepository playlists;
  final CacheRepository cache;
  final InnerTube innerTube;
  final YouTubeMusic yt;
  final PlaybackResolver resolver;
  final StreamService streams;
  final PlaybackController player;
  final LyricsService lyrics;
  final DownloadManager downloads;
  final LocalLibrary local;
  final MixesBuilder mixes;
  final PersonalHomeService personal;
  final TasteService taste;
  final HomeService home;
  final PaletteService palettes;
  final InsightsService insights;
  final BackupService backup;
  final UpdateChecker updates;
  final RemoteConfig remoteConfig;
  final SecureStore secure;
  final SyncEngine sync;
  final ConnectService connect;
  final Connectivity connectivity;
  DesktopIntegration? desktop;
  YfmpAudioHandler? audioHandler;
  SmtcAdapter? smtc;
  WidgetWriter? widgets;
  SoundFocus? sound;

  /// Messages for the toast host (errors, hints).
  final toasts = StreamController<String>.broadcast();

  bool get isDesktop => Platform.isLinux || Platform.isWindows || Platform.isMacOS;
  bool get isMobile => Platform.isAndroid || Platform.isIOS;

  String get region {
    final r = settings.get(Settings.region);
    return r == 'auto' ? regionFromLocale(Platform.localeName) : chartRegion(r);
  }

  /// tool/monkey puts its own YouTube in place of the real one.
  static Future<AppServices> boot({YouTubeMusic Function(InnerTube it)? youtube, PlaybackResolver Function(InnerTube it)? links}) async {
    MediaKit.ensureInitialized();
    final dirs = await AppDirs.resolve();
    await Log.attachFile(dirs.logs);
    final db = AppDatabase.open();
    var deviceId = await db.kvGet('device_id');
    if (deviceId == null) {
      deviceId = newId();
      await db.kvSet('device_id', deviceId);
    }
    final info = await PackageInfo.fromPlatform();
    final writer = SyncWriter(db, deviceId);
    final settings = SettingsRepository(db, writer);
    await settings.load();
    if (settings.get(Settings.deviceName).isEmpty) await settings.set(Settings.deviceName, defaultDeviceName());
    final library = LibraryRepository(db, writer);
    final playlists = PlaylistRepository(db, writer, library);
    final cache = CacheRepository(db);
    final connectivity = Connectivity();
    final it = InnerTube(visitorData: await db.kvGet('visitor_data'), onVisitorData: (v) => unawaited(db.kvSet('visitor_data', v)), gl: regionFromLocale(Platform.localeName));
    // Fetch the web config now, off the play path (plays don't wait for it).
    unawaited(it.ensureBootstrapped());
    final remoteConfig = RemoteConfig(db, it);
    await remoteConfig.applyCached();
    final yt = youtube?.call(it) ?? YouTubeMusic(it);
    final resolver = links?.call(it) ?? PlaybackResolver(it);
    final streams = StreamService(db: db, cache: cache, resolver: resolver, settings: settings, cacheDir: dirs.streamCache, onMobileData: onMobileData);
    await streams.start();
    final taste = TasteService(db: db, library: library);
    final player = PlaybackController(locator: streams, library: library, settings: settings, yt: yt, db: db, taste: taste);
    final lyrics = LyricsService(
      library: library,
      cache: cache,
      lrclib: LrcLib(userAgent: 'YFMP/${info.version} (+https://github.com/qa-p1/yfmp)'),
      yt: yt,
    );
    final downloadsDir = settings.get(Settings.downloadFolder).isNotEmpty ? Directory(settings.get(Settings.downloadFolder)) : dirs.downloads;
    final artwork = ArtworkStore.shared = ArtworkStore(cacheDir: dirs.artCache, keepDir: dirs.artKept, fetch: ArtworkStore.httpFetcher(http.Client()));
    final downloads = DownloadManager(db: db, library: library, settings: settings, resolver: resolver, lyrics: lyrics, dir: downloadsDir, cache: cache, artwork: artwork);
    final local = LocalLibrary(db: db, library: library, musicDir: dirs.music, artDir: dirs.art, deviceId: deviceId, copyOnImport: Platform.isAndroid || Platform.isIOS);
    final secure = SecureStore(dirs.support);
    final sync = SyncEngine(
      db: db,
      writer: writer,
      store: secure,
      deviceId: deviceId,
      onPulled: (t) {
        if (t.contains('settings_synced')) unawaited(settings.reloadSynced());
      },
    );
    final s = AppServices._(
      db: db,
      deviceId: deviceId,
      version: releaseVersion(info.version),
      dirs: dirs,
      writer: writer,
      settings: settings,
      library: library,
      playlists: playlists,
      cache: cache,
      innerTube: it,
      yt: yt,
      resolver: resolver,
      streams: streams,
      player: player,
      lyrics: lyrics,
      downloads: downloads,
      local: local,
      mixes: MixesBuilder(db: db, library: library, yt: yt),
      personal: PersonalHomeService(db: db, library: library, yt: yt, taste: taste),
      taste: taste,
      home: HomeService(yt, cache, taste: taste),
      palettes: PaletteService(cache),
      insights: InsightsService(db, library),
      backup: BackupService(db, coversDir: dirs.covers),
      updates: UpdateChecker(db, releaseVersion(info.version)),
      remoteConfig: remoteConfig,
      secure: secure,
      sync: sync,
      connect: ConnectService(
        sync: sync,
        player: player,
        library: library,
        deviceId: deviceId,
        deviceName: () => settings.get(Settings.deviceName),
        platform: platformName(),
        appVersion: info.version,
      ),
      connectivity: connectivity,
    );
    await player.init();
    player.errors.listen((f) {
      s.toasts.add(f.code);
      if (f is OfflineFailure || f is NetworkFailure) connectivity.reportFailure();
    });
    connectivity.changes.listen((on) {
      if (on) player.online();
    });
    await s._startMediaSession();
    return s;
  }

  Future<void> _startMediaSession() async {
    if (Platform.isIOS || Platform.isAndroid) {
      try {
        final focus = sound = SoundFocus(player, await DeviceSound.open())..start();
        // Someone who opens yfmp again wants to hear it.
        AppLifecycleListener(
          onResume: () {
            unawaited(focus.look(now: true));
            player.online();
          },
        );
      } on Object catch (e) {
        Log.w('boot', 'audio session setup failed', e);
      }
    }
    if (Platform.isIOS) {
      // Told before a crossfade can end: see SoundKeeper in AppDelegate.
      const keeper = MethodChannel('yfmp/sound');
      player.states.map((s) => s.playing).distinct().listen((on) async {
        try {
          await keeper.invokeMethod<void>('playing', on);
        } on Object catch (e) {
          Log.w('boot', 'sound keeper unavailable', e);
        }
      });
    }
    try {
      if (Platform.isWindows) {
        smtc = SmtcAdapter(player);
        await smtc!.start();
      } else {
        audioHandler = await AudioService.init(
          builder: () => YfmpAudioHandler(player: player, library: library, playlists: playlists, mixes: mixes, yt: yt),
          config: const AudioServiceConfig(
            androidNotificationChannelId: 'app.yfmp.playback',
            androidNotificationChannelName: 'Playback',
            androidNotificationIcon: 'drawable/ic_stat_yfmp',
          ),
        );
      }
    } on Object catch (e) {
      Log.w('boot', 'media session unavailable', e);
    }
  }

  /// Settings › Reset › Clear caches: stream cache, artwork, lyrics and
  /// YouTube page caches. Library, downloads and settings stay.
  Future<void> clearCaches() async {
    await cache.clearStreamCache();
    await db.delete(db.ytCache).go();
    await db.delete(db.resolvedStreams).go();
    await db.delete(db.lyricsCache).go();
    await db.delete(db.artworkPalettes).go();
    yt.clearCaches();
    // Not dirs.art: it holds the covers of your own music files, which the
    // library points at and only a fresh import would bring back.
    await ArtworkStore.shared?.clearCache();
  }

  /// Settings › Reset › Reset app: caches, this device's settings and sync
  /// sign-in go; library, playlists, history and downloads stay.
  Future<void> resetApp() async {
    await clearCaches();
    if (sync.status.enabled) await sync.signOut();
    await db.delete(db.settingsDevice).go();
    await db.delete(db.playbackSnapshots).go();
    await db.kvDelete('onboarded');
  }

  /// Settings › Reset › Erase everything: every table, downloaded files,
  /// caches and saved sync credentials on this device. Cloud data is kept.
  Future<void> eraseEverything() async {
    await player.pause();
    player.clearQueue();
    if (sync.status.enabled) await sync.signOut();
    for (final k in const ['sb_url', 'sb_key', 'sb_email', 'sb_session']) {
      await secure.write(k, null);
    }
    await db.transaction(() async {
      for (final t in db.allTables) {
        await db.delete(t).go();
      }
    });
    for (final d in [dirs.downloads, dirs.music, dirs.art, dirs.covers, dirs.streamCache]) {
      if (d.existsSync()) await d.delete(recursive: true);
    }
    await ArtworkStore.shared?.clearAll();
  }

  /// Work that waits for the first frame (spec 05 §5 step 5).
  Future<void> afterFirstFrame() async {
    unawaited(connectivity.start());
    unawaited(remoteConfig.refresh());
    unawaited(downloads.init());
    unawaited(ArtworkStore.shared?.prune());
    unawaited(cache.forgetOldLyricsMisses());
    unawaited(local.init());
    unawaited(() async {
      sync.onSignedIn = () => unawaited(connect.start());
      await sync.start();
      if (sync.status.enabled) await connect.start();
    }());
    unawaited(() async {
      final limitMb = settings.get(Settings.cacheLimitMb);
      final limit = (limitMb == 0 ? (isMobile ? 1024 : 2048) : limitMb) * 1024 * 1024;
      await cache.pruneCache(
        limitBytes: limit,
        retention: Duration(days: settings.get(Settings.cacheRetentionDays)),
      );
    }());
    unawaited(
      () async {
        if (await mixes.needsRebuild()) await mixes.rebuild();
      }().catchError((Object e) => Log.w('boot', 'mixes failed', e)),
    );
    // Settings › Downloads › Keep liked songs downloaded.
    unawaited(() async {
      await for (final liked in library.watchLiked()) {
        if (!settings.get(Settings.keepLikedDownloaded)) continue;
        final have = await downloads.watchMap().first;
        final missing = liked.where((t) => !t.isLocal && !have.containsKey(t.id)).toList();
        if (missing.isNotEmpty) await downloads.enqueue(missing);
      }
    }());
    // Settings › Downloads › Smart downloads: once after startup, then every 6 hours.
    Future<void> smart() => downloads.syncSmart().then((_) {}, onError: (Object e) => Log.w('boot', 'smart downloads failed', e));
    Timer(const Duration(seconds: 30), () => unawaited(smart()));
    Timer.periodic(const Duration(hours: 6), (_) => unawaited(smart()));
    if (isDesktop) {
      desktop = DesktopIntegration(player: player, settings: settings, library: library, onShowToast: toasts.add);
      unawaited(desktop!.start());
    }
    widgets = WidgetWriter(player, dirs.art);
    unawaited(widgets!.start());
  }
}

class AppDirs {
  AppDirs(this.support, this.cacheRoot);
  final Directory support;
  final Directory cacheRoot;

  Directory get logs => Directory('${support.path}/logs');
  Directory get downloads => Directory('${support.path}/downloads');
  Directory get music => Directory('${support.path}/music');
  Directory get art => Directory('${support.path}/art');
  Directory get covers => Directory('${support.path}/covers');
  Directory get streamCache => Directory('${cacheRoot.path}/stream');
  Directory get artCache => Directory('${cacheRoot.path}/artwork');
  Directory get artKept => Directory('${support.path}/artwork');

  static Future<AppDirs> resolve() async {
    final d = AppDirs(await getApplicationSupportDirectory(), await getApplicationCacheDirectory());
    for (final x in [d.logs, d.downloads, d.music, d.art, d.covers, d.streamCache]) {
      await x.create(recursive: true);
    }
    return d;
  }
}

/// Loads a bundled asset as text (sync setup migrations).
Future<String> loadAssetText(String path) => rootBundle.loadString(path);
