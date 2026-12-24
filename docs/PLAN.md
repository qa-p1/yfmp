# yfmp 0.2: the fix-everything plan

The plan for version 0.2: what was wrong, what to take from other apps and the order of work.

Status: in progress on `rebuild/v0.2`. Written 2026-12-17 from a code audit of yfmp at `efb13ad` and a read of four
reference apps' source. Every "today" claim below points at code; every "reference" claim points at the other app's code.

## 0. Goal and how we'll know

Turn yfmp from "slow and hard to use" into the music app you'd pick over Apple Music / Spotify / YT Music for daily use.
"Done" is measured, not felt:

- **Tap → first audio, song never played**
  - Today (from code): 4 serial network waits before mpv gets a byte (§1.1).
  - Target for 0.2: ≤ 1 round trip before the first byte; p50 ≤ 700 ms on Wi-Fi.
- **Tap → audio, song you pressed or hovered first**
  - Today (from code): same as above.
  - Target for 0.2: ≤ 250 ms (link + first 256 KiB already here).
- **Skip to next queued song**
  - Today (from code): resolve only, bytes fetched after the skip.
  - Target for 0.2: ≤ 100 ms (whole next song already on disk on unmetered networks).
- **Seek inside downloaded part / past it**
  - Today (from code): mpv re-requests through proxy.
  - Target for 0.2: ≤ 100 ms / ≤ 400 ms.
- **Second play of any song**
  - Today (from code): needs a full sequential read to have been teed.
  - Target for 0.2: always from disk once played once (progressive cache).
- **Downloads**
  - Today (from code): untagged files, `.webm` Opus that most players can't read.
  - Target for 0.2: tagged `.opus`/`.m4a` with cover, lyrics, album, track no.
- **Local files**
  - Today (from code): hidden behind a chip; not rescanned at launch.
  - Target for 0.2: merged into Songs / Albums / Artists; rescanned at launch.

Every playback is timed in the app (tap → resolved → first byte → playing) and the last 50 are shown in
Settings › About › Playback speed, so the numbers above are checked on your phone and PC, not just here.

## 1. What's wrong today

### 1.1 Playback is slow because of waits, not CPU

`PlaybackController._startCurrent` → `StreamService.urlFor` → `PlaybackResolver.resolve` does, in order, before mpv
is even given a URL:

1. **Web bootstrap.** `InnerTube.post` awaits `ensureBootstrapped()` (a full GET of the music.youtube.com HTML) before
   *every* first request, including `player`. Player clients (VISIONOS/IOS/ANDROID_VR) don't use anything from it.
2. **`player` POST** for the first client.
3. **Byte probe.** Three parallel ranged GETs (0, 1 MiB, 3 MiB) with an 8 s timeout (`_probe`). Needed for clients whose
   URLs die after 1 MiB, but paid on every song, even for VISIONOS which serves whole files.
4. Then mpv opens the loopback proxy, which resolves again (cached), and fetches a **512 KiB** first chunk via a new
   request; later chunks are 4 MiB, fetched one at a time, only as fast as mpv's cache drains (`StreamProxy`).

Plus: `_startCurrent` awaits stop/filter/volume/property calls one after another; "prebuffer" (`StreamProxy.prebuffer`)
only resolves the link, it never fetches audio; nothing happens on press/hover; the stream cache only keeps a song if mpv
happened to read it start-to-end in one request (`tee = start == 0 && end == len - 1`), so any seek loses it.

### 1.2 Library and downloads

- `LibraryPage` shows the global empty state whenever there are no playlists/albums/artists/likes, even on the
  *On this device* tab with files present (bug, `library_page.dart:110`).
- Local files live only behind the *On this device* chip; they don't appear in Songs/Albums/Artists.
- `LocalLibrary.init` watches folders but never rescans; files added while the app was closed don't appear.
- Downloads are raw stream bytes: no title/artist/album/cover/lyrics inside the file, and Opus stays in WebM, which
  Apple's apps, most car stereos and Navidrome tag readers don't handle.
- Download quality picks by `audioQuality` then codec; it doesn't compare real bitrates across codecs, and there's no
  "best available" ladder (premium itags 774/141 need a signed-in Premium account; anonymous best is Opus 251 / AAC 140).

### 1.3 UI and UX (from running the Linux build)

- Opening the player is a route push; you can't drag it up from the mini player. Dragging it down calls `setState` on
  every pixel and snaps back with no spring.
- Home with no network is a blank page with one button; nothing from your library, downloads or history.
- Desktop sidebar repeats *Downloads* (also under *You*); filter chips' selected state is barely visible.
- No press feedback on rows, no swipe-to-skip on the artwork, no cover-change transition, titles jump on skip.
- The earlier blur/gradient removals (docs/decisions.md) fixed jank but left the player flat.

### 1.4 Recommendations

Quick picks = recent plays; mixes = local rules; autoplay = YouTube radio. Nothing learns from skips/finishes, nothing
spaces out an artist, no "jump back in".

## 2. What the reference apps do better (and what we take)

- **ANM Player** (`apps/api/app/services/stream_cache.py`, `routes/ytmusic.py`)
  - Does well: One fetch per song: the first play downloads the whole file once and the player reads the growing file (`ProgressiveDownload`). `prepare` endpoint resolves on hover and fully caches the next queued song. Re-resolves once on an expired link.
  - Taken into yfmp: Progressive fetcher + intent prefetch + next-song full fetch (§3.A).
- **OpenTune** (`core/.../playback/*`, `StreamResolver.kt`)
  - Does well: Last-working client goes first; per-track stand-down after refusals; cache keyed by video id; starts playing after 0.5 s of audio; warms next 2–3 after a 600 ms settle (skips rapid skipping); on touch-down resolves and fetches the first ~100 KB. Smart downloads of most-played. Lyrics from LRCLIB, KuGou, NetEase, YouTube.
  - Taken into yfmp: Client ordering, settle-delayed warming, press prefetch, smart downloads, lyrics fallbacks.
- **SimpMusic** (`core/media/*`, `Config.kt`)
  - Does well: `bufferForPlaybackMs = 0` (start on first decoded bytes); 2 pre-opened players for the next tracks; stores resolved URLs with their real `expiresInSeconds`; quality ladder 774 → 141 → 251. Apple-Music-style player and word-synced lyrics.
  - Taken into yfmp: Start-on-first-bytes mpv tuning, expiry-aware link cache, quality ladder, player look. Avoid: HEAD check before every play, 66 kbps default, untagged desktop downloads.
- **Mornye** (Flutter + Rust, `rust_backend/`, `lib/services/media_kit_playback_deck.dart`)
  - Does well: Rust core over `dart:ffi` for tags and palette; libmpv gapless with `gapless-audio=weak` only while a successor is queued; tagged downloads with folder templates; FTS library search; moving backdrop rendered once per cover; spring presets; title cross-fade; one swipe gesture for art+titles; on-device autoplay ranker with artist spacing.
  - Taken into yfmp: Rust core for media files (§3.B), tagging, spring/motion system, backdrop, swipe, ranker.

## 3. Workstreams

### A. Instant playback (Dart engine + mpv; biggest user pain)

1. **No bootstrap on the play path.** `player()` stops awaiting the web bootstrap; bootstrap runs once at startup in idle
   time and only for WEB_REMIX browse calls.
2. **Trusted-client fast path.** A client whose URL served bytes past 3 MiB in the last 30 min is *trusted*: its URLs
   go straight to playback and the span probe runs in the background. If the background probe or the live stream
   gets 403/410, the client is demoted and the proxy re-resolves mid-song (already supported). Untrusted clients keep
   the blocking probe. Last-good client goes first (OpenTune).
3. **`StreamFetcher`: one fetch per song.** Per track: a sparse `.part` file plus a byte-range map. Up to 3 parallel
   2 MiB range requests (OpenTune/SimpMusic chunking, so no single throttled long request), the first range starting at
   the playhead and only 256 KiB long so audio starts on the first bytes. The proxy serves mpv from the file, waiting
   for bytes as they land; a seek far past what's fetched re-points the workers at the seek position. When every
   byte is in, the file becomes the stream cache entry: any play, with seeks or not, fills the cache.
4. **Intent prefetch.** Press-down on any song row/tile (and hover on desktop) resolves the link and fetches the first
   256 KiB. Starting a song warms the next 2 after a 600 ms settle; once the current song is fully fetched, the next one
   is fetched whole on unmetered networks (ANM `prepare?download=true`).
5. **mpv start tuning.** `cache-pause-initial=no`, short `demuxer-lavf-analyzeduration`, `demuxer-readahead-secs` cut
   to what the fetcher doesn't already cover, `network-timeout` set; `_startCurrent` runs filter/volume/property calls
   in parallel with resolving instead of after it.
6. **Measure.** `PlaybackTimings` records each play's spans; Settings › About › Playback speed shows p50/p95.
7. **Tests.** A fake googlevideo server (latency, throughput, 403-after-1 MiB, mid-stream drop) drives the resolver,
   fetcher and proxy; property-based tests check random reads/seeks return the exact bytes.

### B. Downloads and library (Rust core where it pays)

1. **`yfmp_core` (Rust, `native/`) via Dart native assets** (`hook/build.dart` + `native_toolchain_rust`, C ABI bound
   with `dart:ffi`). Scope: remux YouTube's WebM/Opus to Ogg Opus (no re-encode), write tags (title, artists, album,
   album artist, year, track no., cover, synced lyrics, ReplayGain from YouTube loudness) into `.opus` and `.m4a` with
   `lofty`. Pure Rust, no FFmpeg, builds for all five platforms.
2. **Best-quality downloads.** Pick by real bitrate with an Opus-efficiency factor; ladder: premium 774 → 141 when a
   Premium session exists, else 251 → 140 → anything. Show the codec/bitrate on each download.
3. **Library that merges sources.** Local files join Songs/Albums/Artists (with a source badge); fix the empty-state
   bug; rescan folders at launch in idle time.
4. **Download management.** Download album/playlist/artist top songs in one tap, *Smart downloads* (keep your N
   most-played and all liked songs offline, unmetered only), storage use per album, remove-all-downloaded per
   collection, export to a folder with an `Artist/Album/NN Title.ext` template.

### C. UI/UX: "Apple Music structure, Spotify/YT Music discovery, our own motion"

1. **Motion system.** Spring tokens (fast/standard/snappy/landing, Mornye's values) used everywhere; interruptible.
2. **Player sheet.** The full player becomes a sheet driven by one `AnimationController`: drag up from the mini player,
   drag down to dismiss, spring on release, artwork flies between mini and full. Horizontal swipe on artwork+titles
   skips with a cross-fade (no stacked titles). Cover change transition, artwork scale when paused (Apple Music).
3. **Living backdrop.** Cover colours blurred once per cover on a tiny image, two soft colour fields drifting via
   transforms only: no per-frame blur, no alpha gradients (keeps the Impeller rules in `decisions.md`).
4. **Home that's never empty.** "Jump back in" grid (Spotify-style, 6–8 recents), Quick picks (YT Music-style song grid),
   Made for you mixes, your downloads/local albums when offline, then YouTube shelves.
5. **Polish.** Press scale + haptic on rows/tiles, clear selected chips, de-duplicated desktop nav, skeletons that
   match final layouts, empty states with an action.

### D. Recommendations

1. On-device taste score per song from plays, finishes, skips (< 30 s), likes, recency (60-day half-life).
2. Quick picks and autoplay ranked by it, with artist spacing (no artist twice within 4 songs) and recently-played filter.
3. "Jump back in", "On repeat" (last 30 days), "Rediscover" (loved > 60 days ago) mixes.

### E. Quality and release

- CI: format, analyze, import rules, tests, plus `cargo test` for `yfmp_core`; all 5 platform builds.
- Changelog entries for every user-visible change; `docs/decisions.md` updated for each deliberate deviation.
- 0.2.0-beta.1 as a **draft** GitHub release from `rebuild/v0.2` once CI is green.

## 4. Architecture decision: Rust + Flutter, split where it helps

You proposed a Rust core with a Flutter UI. Findings:

- **The slow start is network waits** (§1.1), not CPU. Rewriting the network path in Rust would not remove those waits;
  removing them does. The fetcher stays in Dart (one language for the hot path, no FFI hop per mpv read).
- **Decoding is already native**: libmpv/FFmpeg (C) via media_kit. Swapping it for a Rust decoder would lose gapless,
  filters (EQ, speed, pitch) and formats for no speed gain.
- **Rust pays off for media-file work Dart can't do well**: Opus remuxing and tag writing for downloads (no maintained
  Dart writer handles Ogg Opus + MP4 covers + lyrics). That's what `yfmp_core` does. Mornye uses Rust the same way.
- Flutter stays the UI: it already ships to all five platforms and the problems there are design and motion, not the
  framework.

So: **Flutter UI + Dart engine for the network path + libmpv for decode + Rust `yfmp_core` for media files.**

## 5. Order of work

1. This plan. 2. Workstream A. 3. B (Rust core, downloads, library). 4. C (UI). 5. D. 6. E: CI green, draft release.

## 6. What can't be verified from the build machine

The build machine can't reach YouTube, so real time-to-first-audio is measured on your devices via
Settings › About › Playback speed. Engine behaviour is verified against a fake googlevideo server in tests, and the UI
on the Linux build with a local fixture library. iOS/Android/Windows/macOS builds are CI-built, not run on a device here.
