# 10 · Performance, smoothness, lightness and polish

This document is binding. "Fast and smooth" is not a feeling we hope for; it's a set of numbers
measured on every change and every milestone, plus rules that prevent the usual causes of jank,
bloat and annoyance. When this document conflicts with a design wish, this document wins and
the design is adjusted.

## 1. What "smooth" means (definitions)

- **Frame budget**: 16.6 ms at 60 Hz, 11.1 ms at 90 Hz, 8.3 ms at 120 Hz. Build **and** raster must each fit.
- **Janky frame**: a frame whose build or raster time exceeds the display's budget.
- **Smooth scenario**: ≤ 0.5% janky frames and p99 frame time ≤ budget on the reference device.
- **Instant**: user sees a visual response within 1 frame (≤ 16 ms) and the final result within 100 ms.
- **Fast**: final result within 1 s; anything longer shows progress.

**Reference devices** (benchmarks report per device):
- R1: owner's iPhone (ProMotion 120 Hz assumed; adjust if not).
- R2: a mid Android phone (Pixel 6a class or the owner's own Android).
- R3: low-end floor: any 4 GB RAM Android from ~2019 (must stay usable: ≥ 55 fps scrolling, no ANRs).
- R4: owner's Linux PC (CachyOS, Hyprland). R5: a Windows PC.

## 2. Targets (release-blocking)

### Starting and opening

- **Cold start → first frame**: R2 ≤ 1.0 s, R3 ≤ 2.0 s, R4/R5 ≤ 0.6 s (profile/release).
- **Cold start → cached Home interactive**: first frame + ≤ 300 ms.
- **Warm start (resume)**: ≤ 150 ms to interactive.
- **Tab switch**: instant (pages kept alive; no rebuild of the off-screen stack).
- **Open album/artist/playlist from cache**: first paint ≤ 100 ms; network refresh silent.
- **Open from network**: skeleton ≤ 1 frame; content p50 ≤ 700 ms on Wi-Fi.

### Playing and searching

- **Tap Play → audio**: uncached p50 ≤ 1.2 s, p95 ≤ 2.5 s; cached/downloaded ≤ 250 ms; next track in queue ≤ 100 ms (prebuffered).
- **Seek**: thumb moves instantly; audio at new position ≤ 300 ms (cached range ≤ 100 ms).
- **Search typing**: keystroke → field update 1 frame; library matches ≤ 50 ms after debounce; online suggestions ≤ 400 ms.

### Smoothness

- **Scrolling (Songs 10k, Home, Album 100 tracks, Queue 1k)**: smooth scenario on R1, R2, R4; ≥ 55 fps on R3.
- **Mini → full player animation**: smooth scenario on R1, R2, R4 at the device refresh rate.
- **Lyrics auto-scroll (60 s)**: smooth scenario; active line change ≤ 1 frame late.
- **Theme / tint change**: ≤ 1 janky frame.

### Memory, processor, battery and size

- **Memory (playing, mobile)**: ≤ 200 MB RSS on R2; no growth > 10 MB over a 1 h playback soak.
- **Memory (desktop, playing)**: ≤ 250 MB RSS.
- **CPU idle (paused, backgrounded/hidden)**: ~0%: no timers, no position polling.
- **CPU playing, screen off (mobile)**: ≤ 3% average on R2 (decode + proxy).
- **Battery**: 1 h screen-off streaming ≤ 4% on R2 (indicative, measured once per milestone).
- **Downloads**: saturate the connection with ≤ 3 parallel; UI stays smooth during downloads.
- **App size (download)**: Android arm64 APK ≤ 40 MB; IPA ≤ 55 MB; Windows installer ≤ 45 MB; AppImage ≤ 60 MB; DMG ≤ 60 MB. Exact numbers re-baselined after spike S6, then **fixed**: growth > 1 MB needs a written reason.

## 3. Rendering rules (enforced by review + lints where possible)

Flutter ≥ 3.47 uses **Impeller on all five platforms** (Metal on Apple; Vulkan/GLES elsewhere).
No shader warm-up hacks are needed, but these rules still apply:

1. **Animate only transform and opacity** (`Transform`, `FadeTransition`, `SlideTransition`,
   `ScaleTransition`). Never animate padding/size/constraints of large subtrees per frame.
2. **No `Opacity` widget for animation**, no `AnimatedOpacity` over big subtrees with children
   that repaint; use `FadeTransition` + `RepaintBoundary`.
3. **`saveLayer` budget:** no `ShaderMask`, `ColorFiltered`, `BackdropFilter`, `ClipPath` or
   antialiased `ClipRRect` inside list items. Rounded artwork uses pre-rounded image painting
   (`ClipRRect` with `Clip.antiAlias` only at the artwork widget level, never on whole rows).
4. **Blur is allowed only on two surfaces** (mini player, desktop player bar) via one
   `BackdropFilter` each, sigma ≤ 24, wrapped so only that region is affected. On R3-class
   devices (detected by a 1-second frame-time probe on first run, plus OS "Reduce
   transparency") it falls back to a solid `surface1` at 96% opacity. Spike S10 measures cost.
5. **`RepaintBoundary`** around: progress bar, time labels, Groove markers, lyrics view,
   artwork, the player controls row, each shelf. Verified with the "highlight repaints" debug flag
   in review of every new screen.
6. **Progress bar** never rebuilds the widget tree per tick: a `CustomPainter` driven by a
   `Ticker` that interpolates from the last known position; state updates arrive at 4 Hz.
7. **Rebuild scope:** Riverpod `select` everywhere; the position stream is consumed only by the
   progress widgets; track changes rebuild only what shows the track. Widget tests assert
   rebuild counts for the player screen (`debugOnRebuildDirtyWidget` counter helper).
8. **No `IntrinsicHeight`/`IntrinsicWidth`** in lists; no `LayoutBuilder` per list item; no
   `shrinkWrap: true` lists inside scroll views (use slivers).
9. **Text:** no per-frame text layout changes during animations (fade/translate text instead of
   animating font size; the large title collapse cross-fades two pre-laid-out titles).
10. **Gradients and tints** are painted once per palette (cached `Shader`), never recalculated per frame.
11. **High refresh rate:** iOS `Info.plist` must contain `CADisableMinimumFrameDurationOnPhone = true`
    (check the Flutter template at build time; spike S10 confirms 120 Hz on the owner's iPhone).
    Android: request the highest refresh mode on devices that default apps to 60 Hz
    (`flutter_displaymode`, only if the spike shows the device stuck at 60 Hz).

## 4. Animation rules

- All durations/curves from tokens (02 §7). Nothing longer than 420 ms except the lyrics glide.
- **Interruptible:** every animation can be reversed or redirected mid-flight (player
  open/close follows the finger and uses spring physics on release; tapping during a transition
  never queues a second one).
- **Gesture-driven** transitions use `SpringSimulation` (stiffness 500, damping ratio 0.9) so
  release velocity carries through.
- **Staggering** at most 4 elements, 30 ms apart; lists never animate every row on appear
  (only first 8 rows fade in on first load; never on scroll back or refresh).
- **No layout shift:** every image/artwork has a fixed aspect box from the start; skeletons
  match final layout sizes; loading text has reserved space.
- **Hero** only for artwork between mini player ↔ full player and tile ↔ collection header,
  with `flightShuttleBuilder` showing the already-decoded image (no re-decode).
- **Reduce motion** (02 §7) replaces motion with ≤ 120 ms fades; tested.
- Page transitions: platform-appropriate (Cupertino-style horizontal on iOS/macOS, predictive
  back on Android 14+, quick fade-through on desktop). Back swipe on iOS always available.

## 5. Lists, images and data

- Fixed-height rows use `itemExtent`/`prototypeItem` (track rows 64 dp compact / 52 dp desktop dense),
  enabling O(1) jump and smooth scrollbar dragging.
- Long lists (≥ 500) get a draggable scrollbar with a letter/date bubble; Songs/Artists/Albums
  sorted alphabetically show an A–Z index on compact.
- `cacheExtent` 1.5 screens; shelves lazy-build horizontally.
- **Image pipeline:**
  - URL sizing: YouTube artwork URLs are rewritten to the needed size (`=w{n}-h{n}-l90-rj`;
    rows 120, tiles 544, headers/player 1200; ANM's "sharp covers" logic ported, including
    upgrading low-res thumbnails to the largest square variant).
  - Decode at display size × devicePixelRatio (`ResizeImage`); never decode a 1200 px image for a 48 px row.
  - Memory cache: 100 MB / 400 images on mobile, 200 MB / 800 on desktop (`PaintingBinding.imageCache`).
  - Disk cache: artwork cache (settings limit, default 300 MB, 30-day expiry, LRU), single
    in-flight request per URL, 1 retry after a network blip (ANM parity).
  - Precache: next track's player art + palette when the next track is prebuffered.
- **Database:** every list query has an index (06); queries return only needed columns;
  pagination via keyset (no OFFSET on large tables); FTS5 for search; writes batched in
  transactions; WAL mode; DB work happens on drift's background isolate.
- **JSON:** responses > 100 KB parse in an isolate; parsing results cached; no repeated parsing
  of the same response.

## 6. Startup engineering

1. Native splash (`flutter_native_splash`) uses the theme background colour (dark/light per
   system) and the record mark, so there's **no white flash** and the first Flutter frame looks identical.
2. Before `runApp` only: binding, logger, DB open (WAL), settings snapshot, MediaKit init. No
   network, no plugin channel round-trips except those required.
3. Desktop: window created hidden, sized/positioned from saved state, shown after first frame
   (`window_manager`), so there's no resize flicker.
4. Everything else after first frame, staggered (05 §5) and cancelable.
5. Lazy providers: features build only when visited; heavy services (local scanner, mixes,
   insights) start on demand or in idle time (`SchedulerBinding.scheduleTask` with idle priority).
6. Release builds: `--split-debug-info` (symbols kept as CI artifacts) and icon tree-shaking;
   no debug-only packages in release (`devtools`, fixtures excluded by build).

## 7. Responsiveness

- Optimistic UI for local actions (like, add to playlist, queue edits, settings): update
  instantly, persist async, roll back with a toast on failure.
- Play/pause button reflects the real engine state within 100 ms; while waiting it shows the
  buffering ring, never a wrong icon.
- Every async action disables its trigger while running (no double-create, double-download).
- Text input never waits on I/O; search debounce 250 ms; library search on the DB isolate.
- Keyboard: inputs scroll into view; keyboard dismisses on scroll (mobile); Enter submits; Esc
  closes; focus returns to a sensible place after dialogs close.

## 8. Audio smoothness

- **No clicks or pops:** 120 ms volume ramp on play/resume, 150 ms ramp before pause/stop,
  60 ms ramp around seeks (implemented on the deck volume; skipped when crossfading).
- Gapless/crossfade per 04 §5; prebuffer next track; buffer underrun → keep the UI state
  "buffering", never stop the queue; resume automatically when data arrives.
- Filter changes apply without restarting playback (spike S4).
- Bluetooth: metadata and position update on track change within 1 s; no auto-play on
  reconnect unless the OS sends a play command.

## 9. Memory, battery, data

- Timers only while needed: position ticker only while a progress widget is visible; sync
  timers paused in background unless playing; no polling for anything with an event source.
- Wakelock/foreground service only while playing or downloading.
- Streaming data: Wi-Fi/mobile quality settings (04 §18); prefetch next track only on Wi-Fi or
  when ≤ 30 s remain; no background downloads on mobile data by default.
- Leak checks: `leak_tracker_flutter_testing` enabled in all widget tests (fails on
  not-disposed controllers/streams); a 1 h soak test on Linux CI weekly (playlist of generated
  tones, crossfade on) asserts RSS growth < 10 MB.

## 10. Lightness and dependency policy (anti-bloat)

- Every dependency needs a line in `docs/dependencies.md`: why, size impact, maintenance
  (last release, open issues), licence, platform support, and what we'd do if it died.
- Prefer: Flutter SDK > Dart-only package > plugin. No package for something we can write in
  < 150 lines with tests (e.g. debounce, LRC parser, fractional index, HLC, retry client).
- Direct runtime dependencies capped at **35**; adding one beyond requires removing one or an
  explicit owner OK.
- `dependency_validator` in CI fails on unused/undeclared dependencies.
- Assets: Inter as one variable font file (or the 4 weights used, whichever is smaller);
  icons tree-shaken; no bundled images except icon/splash; no Lottie/Rive.
- Size gate in CI: `flutter build apk --analyze-size` (and size of each desktop artefact);
  > 1 MB growth vs `bench/size-baseline.json` fails unless the PR updates the baseline with a reason.
- One way to do things: one HTTP client wrapper, one image widget, one error type, one
  logger, one state-management approach, one navigation approach.

## 11. Code quality: lean, readable, no bloat

- Build the simplest thing that meets the spec; no speculative abstraction (no interfaces with
  a single implementation unless needed for tests or a documented swap point such as `Deck`
  and the sync backend).
- Delete dead code immediately; no feature flags left after a milestone; no commented-out code.
- Small units: files ≤ 400 lines, build methods ≤ ~80 lines, functions ≤ ~60 lines.
- Names say what things are; comments say why; public engine APIs documented.
- Each milestone ends with a **cleanup pass** (budget: 10% of the milestone): remove
  duplication, unused code, stale TODOs; re-run benchmarks.
- Review checklist (PR template): spec section, tests, states, a11y, perf rules (§3–5),
  rebuild scope, dispose/cancel, strings in ARB, tokens only, dependency policy, changelog.

## 12. Benchmarks (how we measure)

- **Micro (engine)**
  - Tool: `benchmark_harness`.
  - Runs: CI every PR (Linux).
  - Output: ns/op for: parse Home/search/album fixtures, queue ops on 5k tracks, shuffle 5k, build filter string, FTS query on 10k, sync apply 1k rows, HLC compare, fractional index insert 10k, LRC parse 200 lines, palette quantize 128 px, mixes build on 20k history rows.
- **UI scenarios**
  - Tool: `integration_test` + `flutter drive --profile` with `traceAction` → `TimelineSummary`.
  - Runs: CI on Linux desktop every PR (relative regression check); real Android device per milestone via `tool/bench_device.sh`.
  - Output: build/raster p50/p90/p99, janky frame %, for: cold start, scroll Songs 10k (fling + drag), scroll Home, open/close full player ×10, lyrics 60 s, open album ×10, search typing, queue reorder 20 moves, theme toggle.
- **Startup**
  - Tool: `--trace-startup` (Android), first-frame timestamp log (desktop).
  - Runs: per milestone on R2–R5; CI desktop every PR.
  - Output: ms to first frame / interactive.
- **Memory**
  - Tool: RSS sampling in integration tests; DevTools snapshots per milestone.
  - Runs: PR (desktop), milestone (devices).
  - Output: peak, steady state, soak growth.
- **Size**
  - Tool: `--analyze-size`, artefact sizes.
  - Runs: every build.
  - Output: MB per platform, per component.
- **On-device (iOS)**
  - Tool: in-app **Performance HUD** (hidden dev setting): `SchedulerBinding.addTimingsCallback` collects FrameTiming, shows fps/jank, exports JSON.
  - Runs: per milestone on R1.
  - Output: same metrics as UI scenarios.

Profiling iOS with Xcode Instruments needs a Mac; the Performance HUD is how we measure on the
owner's iPhone without one. It ships in release builds behind a hidden toggle and has no cost when off.

**Regression policy:** results stored in `bench/results/<date>-<sha>.json`; CI compares with
`bench/baseline.json` (updated deliberately in PRs that improve or justify). Micro > 15% slower,
UI scenario janky frames +0.5 pp or p99 +2 ms, startup +10%, size +1 MB → CI fails. GitHub
runners are noisy, so each scenario runs 3 times and the median is compared.

## 13. Papercuts we never ship (each one has a test or a checklist item)

1. White or wrong-colour flash at launch or when switching theme.
2. Layout jumping as images or data load.
3. Losing scroll position when going back; re-tapping a tab scrolls to top, a second tap pops to the tab root.
4. Back gesture not working (Android predictive back, iOS edge swipe) or closing the app unexpectedly
   (Android: back on a tab root goes to Home first, then exits).
5. Status/navigation bar icons unreadable (they follow the page: tinted player sets light/dark
   style from its own palette).
6. Content hidden under notches, home indicator, Android 15 edge-to-edge bars or the mini player
   (all lists add bottom padding = mini player + tab bar + safe area).
7. Keyboard covering an input; search losing its text after visiting a result.
8. Buttons that can be double-triggered (creating two playlists, two downloads).
9. Toasts stacking or repeating; more than one toast at a time.
10. Error dialogs for background failures (they're quiet inline states instead).
11. A play/pause icon that lies about the real state.
12. Audio pops on pause/resume/seek; volume blast on resume.
13. Auto-play when headphones or Bluetooth reconnect without an OS command.
14. Music stopping because another notification sounded (duck instead, 04 §16).
15. Permission prompts at launch or without context.
16. Lyrics jumping back while the user is reading (4 s pause after manual scroll).
17. Losing the queue or position after the app is killed or updated.
18. Downloads silently stopping (they show why and resume).
19. "Something went wrong" without a next step.
20. Notification/media session duplicates or stale track info.
21. Desktop: window opening at a different place/size than it closed; tray icon duplicated;
    media keys not working when another app has focus; app not quitting cleanly.
22. Text clipped at large font sizes; truncated essential info without a way to see it in full
    (long titles: tooltip on desktop, marquee never; full title in Track info).
23. Spinners for things that are cached.
24. Settings that need an app restart (none may).
25. Slow or janky first open of the full player (art and palette are precomputed).
26. Haptics on every scroll or overly strong haptics.
27. Search results reordering under the finger as online results arrive (online results append
    in their own section; the library section is stable).
28. Pull-to-refresh being the only way to get fresh data.
29. Logs or caches growing without limit (all have caps, 04 §6.2, 05 §4.6).
30. Battery drain while paused (no timers, no wakelocks).

## 14. Reliability

- **Global error handling:** `FlutterError.onError` + `PlatformDispatcher.onError` +
  `runZonedGuarded` log everything; the user sees catalogue messages only.
- **Safe mode:** if the app crashes twice within 30 s of launch, the next launch skips queue
  restore, remote config and sync, shows "yfmp recovered from a problem" with Export logs.
- **Database safety:** WAL; `PRAGMA quick_check` on launch after an unclean shutdown; a daily
  rolling backup of the DB file (keep 3) in app support; on corruption, restore the newest good
  backup automatically and tell the user what was lost (at most a day).
- **Migrations** never run without a pre-migration backup copy.
- **Process death** (Android/iOS kill in background): restore tab, route stack (state
  restoration for the main navigators), player and queue.
- **Network:** all requests time out, retry with backoff, and degrade to cache/offline states.
- **Updates:** installers verified (04 §17); after an update, the first launch runs migrations
  with backup and shows "What's new" once.

## 15. Backup and restore (Parity with ANM)

Because sync is optional, local backup is a first-class feature:
- Settings → Storage → **Back up library**: writes `YFMP-backup-<date>.yfmp` (zip: DB export as
  JSON per table + playlist covers + settings; no audio, no caches) via the share sheet / save dialog.
- **Restore** from a backup file: preview counts, then merge (default) or replace (typed confirmation).
- Optional automatic weekly backup on desktop to a chosen folder (keep last 4).
- Backups include a format version; newer app versions read older backups (tested with fixtures).
