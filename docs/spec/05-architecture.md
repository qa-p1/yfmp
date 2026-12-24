# 05 · Architecture

How yfmp is built: the stack, the folders, the engine and its limits.

## 1. Stack

- **Flutter stable ≥ 3.47**, pinned in `pubspec.yaml` (`environment.flutter`) and CI
  (`flutter-version-file`). 3.47 (August 2026) made Impeller the default renderer on Windows,
  Linux and macOS, so all five platforms share one renderer. Start on the newest stable at repo
  creation; Dart 3 with sound null safety. Upgrades are deliberate PRs that re-run benchmarks, never implicit.
- `pubspec.lock` committed. Runtime packages use caret constraints; every upgrade runs the full suite.

### 1.1 Packages (latest checked on pub.dev 2026-12-04)

#### App core

- **State**: `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`, `riverpod_lint` (3.5.x). Code-gen providers, autoDispose by default.
- **Routing**: `go_router` (18.1.x). StatefulShellRoute for tabs.
- **Models**: `freezed`, `json_serializable` (4.0.x / 6.15.x). Immutable models, sealed unions.
- **Database**: `drift`, `drift_flutter` (2.35.x / 0.3.x). SQLite with FTS5; `sqlite3_flutter_libs` is EOL, `drift_flutter` bundles SQLite.
- **IDs**: `uuid` (4.6.x). UUIDv7.
- **HTTP**: `http` (+ own `RetryClient` wrapper). No Dio.

#### Audio and media

- **Audio**: `media_kit`, `media_kit_libs_audio` (1.2.6 / 1.0.7). Libmpv audio-only builds; last release Dec 2025 (risk R2).
- **Media session**: `audio_service`, `audio_session` (0.18.19 / 0.2.4). Android, iOS, macOS; Android Auto browse.
- **Linux MPRIS**: `audio_service_mpris` (0.2.1).
- **Windows SMTC**: `smtc_windows` (1.1.0).
- **Tags**: `audio_metadata_reader` (read), `metadata_god` (write, desktop export) (1.8.x / 1.1.0).
- **Files**: `file_picker`, `path_provider` (13.4.x / 2.1.x).

#### Sync and security

- **Sync**: `supabase_flutter` (2.18.x). Pure Dart client: works on Linux.
- **Secure storage**: `flutter_secure_storage` (11.2.x). Keychain / Keystore / DPAPI / libsecret.
- **Permissions**: `permission_handler` (13.0.x). Android notifications, media audio.
- **QR**: `mobile_scanner` (scan), `qr_flutter` (render) (7.5.x / 4.1.0).

#### Look and platform

- **Colour**: `material_color_utilities` (0.13.x). `palette_generator` is discontinued.
- **Icons**: `phosphor_flutter` (2.1.0).
- **Charts**: `fl_chart` (1.3.x). Insights.
- **Widgets**: `home_widget` (0.10.x). + native WidgetKit/RemoteViews code.
- **Desktop**: `window_manager`, `tray_manager`, `hotkey_manager`, `launch_at_startup`, `desktop_drop` (0.7 / 0.9 / 0.4 / 0.6 / 0.9).
- **Discord**: `flutter_discord_rpc` (1.1.0). Desktop only.
- **Platform**: `connectivity_plus`, `package_info_plus`, `share_plus`, `url_launcher`, `app_links`, `flutter_local_notifications` (current versions).
- **Splash**: `flutter_native_splash` (build-time tool) (2.4.x). No white flash.
- **Refresh rate**: `flutter_displaymode` (0.7.x). Android only, **only if** spike S10 shows devices stuck at 60 Hz.

#### Development

- **Dev**: `very_good_analysis`, `mocktail`, `alchemist` (goldens), `build_runner`, `custom_lint` (11.1 / 1.0 / 0.15).
- **Dev (perf/quality)**: `benchmark_harness`, `leak_tracker_flutter_testing`, `dependency_validator`; `integration_test` from the SDK (2.4 / 3.0 / 5.1). Benchmarks, leak checks, unused-dependency gate.

Not used, on purpose: Firebase (no Linux support), Sentry/analytics (no telemetry, $0),
`just_audio` (one engine: D12), `palette_generator` (discontinued), Dio (http is enough).

## 2. Repository layout

```
yfmp/
  lib/
    main.dart                  # bootstrap(): logging, DB, MediaKit.ensureInitialized, services, runApp
    app.dart                   # MaterialApp.router, theme, l10n, shortcuts
    core/
      design/                  # tokens: colors.dart, typography.dart, spacing.dart, motion.dart, radii.dart, theme.dart
      widgets/                 # component library (02 §8)
      errors/                  # AppFailure sealed class, userMessage(), error catalogue
      logging/                 # logger, rotating file sink, redaction
      platform/                # FormFactor, platform flags, safe paths
      utils/                   # durations, text normalization, debounce, result types
    l10n/app_en.arb
    data/
      db/                      # drift database, tables/, daos/, migrations/, fts
      repositories/            # LibraryRepository, PlaylistRepository, HistoryRepository, SettingsRepository, ...
    engine/                    # no Flutter widget imports (lint-enforced)
      youtube/
        transport.dart         # InnerTube requests, clients, visitor data, retries
        clients.dart           # client configs (overridable by remote config)
        remote_config.dart     # innertube.json fetch + schema validation
        parsing/               # renderers → raw models (port of ANM parsing.py)
        presentation.dart      # raw → app models (port of presentation.py)
        playback_resolver.dart # player endpoint, format choice (port of playback.py)
        youtube_music.dart     # facade: home, search, album, artist, playlist, related, radio, moods, lyrics
        regions.dart
      lyrics/                  # lrclib client, lrc parser, youtube lyrics, resolver
      audio/
        playback_controller.dart
        queue.dart             # pure queue model (04 §2–4)
        deck.dart              # one media_kit Player + properties
        crossfader.dart
        filter_chain.dart      # buildAudioFilter (pure)
        loudness.dart
        stream_proxy.dart      # loopback server + cache tee (04 §6.2)
        stream_cache.dart
        sleep_timer.dart, ab_repeat.dart
      downloads/               # DownloadManager, DownloadTask, chunked fetcher
      local_files/             # importer (mobile), folder watcher + scanner (desktop), tag reader
      recommendations/         # mixes builder, quick picks
      insights/                # computations (isolate)
      sync/
        setup/                 # Management API client, migration runner, provisioning flow
        sync_engine.dart       # outbox push, cursor pull, apply, HLC
        hlc.dart, fractional_index.dart
        connect/               # presence, commands, handoff
      platform/
        media_session/         # AudioHandler (audio_service), mpris, smtc adapters
        android_auto/          # browse tree
        widgets/               # widget data writer
        desktop/               # tray, window, hotkeys, discord, startup
      update/                  # release checker, verifier, per-platform installers
    features/                  # UI only: pages, widgets, controllers (Riverpod notifiers)
      shell/ onboarding/ home/ search/ library/ album/ artist/ playlist/ mix/ player/ lyrics/
      queue/ studio/ devices/ you/ insights/ downloads/ settings/ command_palette/ mini_window/ update/
    router/
  android/ ios/ (+ ios/YFMPWidget extension) macos/ windows/ linux/
  assets/ fonts/Inter*, icon/, licenses/
  config/innertube.json        # remote-overridable client config (served raw from main)
  supabase/migrations/         # 0001_init.sql … (embedded into the app as assets too)
  tool/                        # make_icons.dart, record_fixtures.dart, check_imports.dart, sidestore_source.dart
  test/ integration_test/ test_fixtures/
  docs/spec/ (this spec), CHANGELOG.md, README.md, LICENSE, THIRD_PARTY_NOTICES.md, SECURITY.md, AGENTS.md
```

## 3. Layers and rules

```
features (widgets, page controllers)
   │  read/watch providers only
   ▼
providers (lib/**/providers.dart): wire repositories + engine services
   ▼
engine (pure Dart services)  ◄──►  data (drift DB, repositories)
   ▼
platform plugins (media_kit, audio_service, supabase, ...)
```
- `engine/` and `data/` never import `package:flutter/widgets.dart` or `material.dart`
  (`tool/check_imports.dart` fails CI). Exceptions: `engine/platform/**` may use `services.dart`.
- Features never call plugins directly; they go through engine services.
- Business rules live in pure classes with unit tests (queue, filter chain, ranking, mixes,
  sync merge, HLC, fractional index, lyrics parsing, format choice).
- No global mutable singletons except the ones created in `bootstrap()` and exposed via providers.
- Long work (scans, insights, mixes, big JSON parsing > 100 KB, palette quantization) runs in
  isolates (`Isolate.run`) and never on the UI thread.

## 4. Engine modules

### 4.1 YouTube Music (`engine/youtube`)
Faithful port of ANM's `ytmusic_service` (transport 435 lines, parsing 720, presentation 344,
playback 150, service 763, regions 39, client 194, Python) into Dart, keeping function
boundaries so fixes can be cross-checked against ANM:

Each line gives the ANM file (Python), then what takes its place in yfmp (Dart).

- `transport.py` (WEB_REMIX, IOS, ANDROID configs, visitor data, headers): `transport.dart`, `clients.dart`
- `parsing.py` (renderer navigation): `parsing/*.dart` (one file per renderer family)
- `presentation.py`: `presentation.dart`
- `playback.py` (format selection, span validation): `playback_resolver.dart`
- `service.py` (home, related, search, album, artist, lyrics; bounded caches): `youtube_music.dart`
- `regions.py`: `regions.dart`
- `client.py` yt-dlp fallback: **dropped**

- Requests: JSON POST to `https://music.youtube.com/youtubei/v1/<endpoint>?prettyPrint=false`
  with the client context; `X-Goog-Visitor-Id` from the first response, persisted.
- In-memory bounded LRU caches (home 30 min, album/artist/playlist 6 h, search 10 min) + DB
  caches for offline (last Home, opened albums/artists/playlists).
- Every parser is defensive: unknown shapes produce `ParseIssue` logs and skip the item, never
  crash. A whole-response failure maps to `youtubeChanged`.

### 4.2 Audio (`engine/audio`)
- `MediaKit.ensureInitialized()` at boot. Two `Player` instances (decks), configured through
  `NativePlayer.setProperty`: `audio-pitch-correction`, `gapless-audio=weak`,
  `prefetch-playlist=yes`, `cache=yes`, `demuxer-max-bytes=32MiB`, `audio-client-name=YFMP`,
  `af=<filter chain>`, `volume`, `speed`, `audio-device` (desktop).
- Media URLs given to mpv are always the local proxy URL (or a file path), so headers, caching
  and re-resolution are handled in Dart.
- `PlaybackController` is the single writer of playback state; exposes `Stream<PlaybackState>`
  and a synchronous snapshot. Position updates are throttled to 4 Hz for UI (progress bar
  interpolates between updates with a ticker) and 1 Hz for persistence/media sessions.
- `AudioHandler` (audio_service) adapts controller ⇄ OS (mobile/macOS); desktop adapters
  (MPRIS/SMTC) subscribe to the same stream.

### 4.3 Remote InnerTube config
`config/innertube.json` in the repo, fetched from
`https://raw.githubusercontent.com/qa-p1/yfmp/main/config/innertube.json` at most once per 12 h:
```json
{ "schema": 1,
  "clients": { "WEB_REMIX": {"version": "...", "userAgent": "..."},
               "IOS": {"version": "...", "userAgent": "...", "osVersion": "..."},
               "ANDROID": {"version": "...", "userAgent": "...", "sdk": 34} },
  "playerClientsOrder": ["IOS", "ANDROID"] }
```
Validated strictly (known keys, string lengths ≤ 200, version pattern); invalid → ignored and
logged; cached in DB; bundled defaults always present. It can only change client identifiers,
never URLs or code paths.

### 4.4 Networking
- One `http.Client` per purpose (YouTube, lrclib, GitHub, Supabase handled by its SDK), wrapped
  in `RetryClient` (idempotent GETs/POST-search only: 2 retries, 400 ms/1.6 s backoff, on
  network errors/429/5xx), timeouts 10 s connect / 20 s response; downloads have no total timeout.
- `ConnectivityService` (connectivity_plus + a real reachability probe to
  `music.youtube.com/generate_204`-style HEAD at most every 30 s when a request fails) drives offline mode.
- User-Agent per InnerTube client; lrclib requests send `YFMP/<version> (+https://github.com/qa-p1/yfmp)`
  as lrclib asks clients to identify themselves.

### 4.5 Errors
```dart
sealed class AppFailure { String get code; }  // offline, network, youtubeChanged, unplayable,
// regionBlocked, notFound, storageFull, downloadFailed, syncPaused, syncAuth, syncSchemaOld,
// syncLimit, permission, localFileMissing, onOtherDevice, unknown
```
- Engine methods return `Result<T, AppFailure>` (or throw `AppFailure` inside async notifiers);
  raw exceptions are converted at the engine boundary and logged with stack traces.
- UI shows `failure.userMessage(l10n)` only (catalogue in `03-screens.md` §13).

### 4.6 Logging
- `Logger` with levels; sinks: debug console (debug builds), rotating file (5 × 1 MB) in the app
  support directory. Every line redacts: Supabase keys/tokens/JWTs, PAT, URLs' query strings,
  email addresses, file paths under the home directory (replaced with `~`).
- About → Export logs: zips logs + app/version/platform info + last 20 `ParseIssue`s into a
  file the user shares themselves.

## 5. App startup sequence

1. `WidgetsFlutterBinding.ensureInitialized()`, logging, `MediaKit.ensureInitialized()`.
2. Open DB (migrations), load settings snapshot (sync read, < 20 ms target).
3. Start `PlaybackController` (restore queue paused), `AudioService.init` (mobile/macOS) or
   desktop adapters, stream proxy server.
4. `runApp`; first frame paints cached Home.
5. After first frame: connectivity, remote config, update check, sync start, cache pruning,
   daily mixes (if due), desktop tray/hotkeys/Discord.

## 6. Performance

All targets, rendering/animation rules, benchmarks and regression gates live in
`10-performance-and-polish.md` (single source of truth; this file sets no numbers of its own).
Architecture choices made for speed: DB on drift's background isolate (WAL), isolates for heavy
parsing/analysis, the loopback proxy and cache for instant replays, Riverpod `select` for narrow
rebuilds, slivers everywhere, artwork decoded at display size, no polling timers.

## 7. Security and privacy

- No telemetry, no third-party analytics, no developer-owned endpoints.
- Secrets (Supabase session, URL, publishable key) in `flutter_secure_storage`. On Linux without
  a Secret Service keyring, fall back to an AES-GCM-encrypted file whose key is derived from a
  machine-specific secret file (0600 permissions); Settings shows "Stored without a keyring".
- The personal access token (setup) is kept in memory only during setup and zeroed afterwards.
- Loopback proxy binds `127.0.0.1` only, random port, unguessable path token per launch.
- Deep links and QR payloads are parsed with strict validation (scheme, host pattern
  `*.supabase.co`, key formats) and always confirmed by the user before connecting.
- Update downloads: HTTPS from `github.com` release assets only, SHA-256 verified before install.
- Remote InnerTube config: schema-validated, data-only (§4.3).
