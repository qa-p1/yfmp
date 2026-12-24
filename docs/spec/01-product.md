# 01 · Product

What yfmp is, who it is for and every feature of the first version.

## 1. Vision

A music player that feels as good as the big streaming apps, belongs entirely to the person
using it, and runs everywhere they do. Search anything on YouTube Music, keep what you love,
play it offline, pick up on your laptop where your phone stopped. No subscription, no ads,
no account with us.

## 2. Principles (used to settle every later argument)

1. **Music first.** Cover art and the song are the loudest things on screen. Chrome stays quiet.
2. **Instant.** Cached screens paint immediately and refresh quietly. A tap on Play is answered
   with sound in about a second.
3. **Offline is normal.** Everything that doesn't need the internet works without it, and the
   app says plainly what doesn't.
4. **Yours.** Your data lives on your devices and, if you choose, in your own Supabase project.
   No telemetry, no analytics, no developer servers.
5. **Plain language.** Every message says what happened and what to do, in a sentence a
   non-developer understands. No raw errors, codes or stack traces in the UI.
6. **One app, every screen.** Phone, tablet, desktop: same features, layouts that fit each.
7. **Crafted, not generated.** No gradient blobs, no glass on everything, no sparkle icons, no
   emoji in UI, no filler copy. See `02-design-system.md` §1.

## 3. Who it's for

One person who listens on several devices (e.g. an iPhone and a Linux desktop), likes the
Apple Music feel, wants offline downloads and doesn't want to pay. Comfortable sideloading on
iOS; not necessarily a developer. Setup steps (Supabase, Android Auto) must be followable by a
non-developer with the in-app guide alone.

## 4. Platform matrix

- **Android**
  - Minimum: 7.0 (API 24).
  - Package: split APKs (arm64-v8a, armeabi-v7a, x86_64) + universal APK.
  - Notes: Signed with a fixed release key so updates install over old versions.
- **iOS / iPadOS**
  - Minimum: 15.0.
  - Package: unsigned IPA.
  - Notes: Installed via SideStore (or iloader/Sideloadly). iOS widget buttons need iOS 17.
- **Windows**
  - Minimum: 10 (1809) x64.
  - Package: Inno Setup installer + portable zip.
  - Notes: Unsigned: SmartScreen "More info → Run anyway" once.
- **Linux**
  - Minimum: x64, glibc 2.31+.
  - Package: AppImage (self-updating) + tar.gz.
  - Notes: Needs a Secret Service keyring for secure storage; a fallback exists (§08).
- **macOS**
  - Minimum: 11 Big Sur, Apple silicon + Intel.
  - Package: unsigned DMG.
  - Notes: Best-effort: built and smoke-tested in CI only. Right-click → Open the first time.

Known platform limits, stated in-app where relevant:

- **CarPlay is impossible** (Apple grants the CarPlay audio entitlement only to approved developers).
- **Android Auto** shows sideloaded apps only after Android Auto → Settings → Developer settings → "Unknown sources".
- **iOS free signing**: 7-day refresh in SideStore; the widget is an app extension and costs one extra app ID; widgets don't work inside LiveContainer; install yfmp directly in SideStore.
- **iOS downloads** pause when iOS suspends the app (not playing) and resume when it returns.

## 5. Feature list (v1)

Everything below is **MUST** unless marked. "Parity" = existed in ANM Player; yfmp must match or
beat it.

### 5.1 Discover and search
- Home: Today's pick hero at the top, Continue listening, Quick picks, Your mixes (on-device), Trending
  globally, Trending albums, Top in your region, Moods & genres entry, setup cards. (Parity+)
- Region for Home rows: auto-detected from device locale, changeable. (Parity)
- Search: as-you-type suggestions, Top results (best match + songs, artists, albums,
  playlists), filters (Songs, Albums, Artists, Playlists, In your library), recent searches. (Parity+)
- Moods & genres browsing from YouTube Music. (New)
- Import a YouTube Music / YouTube playlist by pasting its link (public or unlisted). (Parity)
- Open YouTube Music / YouTube links in yfmp: Android "Open with" (intent filter for
  `music.youtube.com`, `youtube.com/watch`, `youtu.be`), pasting into Search on any platform,
  `yfmp://` links on desktop. (New)

### 5.2 Library
- Liked songs (Favorites), Playlists, Songs, Albums, Artists, Downloaded, Local files. (Parity+)
- Smart lists: Recently added, Recently played, Most played. (Parity)
- Save albums, follow artists, like any song (streamed or downloaded). (Parity)
- Playlists: create, rename, describe, custom cover, reorder by drag, multi-select remove,
  duplicate, find duplicates, export M3U (desktop), pin to top. (Parity+)
- Sort and filter every list; grid/list toggle for albums, artists and playlists.
- Full album tracklists with owned/downloaded songs marked. (Parity)
- Real artist pages: photo, popular songs, every album/single/EP, fans also like, your songs. (Parity+)

### 5.3 Playback
- Mini player, full-screen player, desktop player bar, desktop now-playing panel.
- Queue with Up next and context, drag reorder, swipe remove, save as playlist, find in queue,
  saved queues, autoplay radio when the queue ends. (Parity)
- Shuffle, repeat (off/all/one), gapless, **crossfade 0–12 s** (New), skip unplayable (retry once). (Parity+)
- Play counts after 30 s or half the song, whichever first; one history entry per listen. (Parity)
- Resume where you left off after restart (track, position, queue). (Parity)
- Prefetch the next song so it starts instantly; desktop pre-resolves on hover. (Parity)
- Studio panel (parity): speed 0.5–2.0× with pitch preserved, seek distance, 10-band EQ with
  presets and preamp, stereo balance, mono, loudness normalization, audio output picker, sleep
  timer with fade, stop after current, A–B repeat, track bookmarks.
- Synced lyrics (lrclib) with tap-to-seek, plain lyrics fallback (YouTube), lyrics editor
  with tap-to-sync, copy lyrics, refetch. (Parity+)

### 5.4 Offline
- Download songs, albums and playlists; album downloads also save the album. (Parity)
- Downloads page: Queue / Downloaded / Failed, pause/resume/cancel/retry per item and all. (Parity)
- Original audio quality by default (no re-encode). (Parity)
- Stream cache: a streamed song is fetched once; replays come from cache. (Parity)
- Offline mode: app shows what's playable offline and explains what isn't.

### 5.5 Your own music files (New)
- Mobile: import files (MP3, M4A/AAC, FLAC, OGG/Opus, WAV) from the device; they are copied
  into yfmp's storage.
- Desktop: add watched folders; changes are picked up live; files stay where they are.
- Tags and embedded art are read; files appear in Songs/Albums/Artists next to YouTube songs.
- Local files sync as **metadata only** (their likes, playlist entries and history sync; the audio
  doesn't). On other devices they show as "On <device name>" and can't be played there.

### 5.6 You
- Insights: listening time, streak, top songs/artists/albums, daily chart, listening clock,
  periods 7/30/90/365 days and all time. (Parity+)
- Devices (Connect), Downloads, Settings, About.

### 5.7 Multi-device (optional; needs the user's own Supabase)
- Guided setup, add devices by QR code or pairing code + password.
- Sync everything personal (see D21). Works offline; syncs when back online.
- Connect: see what each device plays; control any device; move playback with queue and position.

### 5.8 Platform integration
- Background playback and lock-screen/notification controls (Android, iOS).
- Android Auto browsing, search and playback. (New)
- Home-screen widgets: Android (2 sizes), iOS (small, medium). (New)
- Desktop: tray menu, media keys and OS media controls (SMTC on Windows, MPRIS on Linux, Now
  Playing on macOS), keep playing when the window closes, mini player window (always on top),
  command palette (Ctrl/Cmd+K), full keyboard shortcuts, Discord "Listening to" status
  (opt-in), launch at startup (opt-in). (New/Parity)

### 5.9 App lifecycle
- In-app updates (D20) with "What's new" from the changelog.
- Light first run (D16).
- Settings with instant save (parity), storage overview and cache clearing (parity), reset
  options: clear caches; reset app keeping downloads; erase everything.
- Export logs (About) for bug reports; nothing is ever sent automatically.
- Backup and restore the library to a file, plus automatic weekly backups on desktop (ANM parity; `10` §15).
- Crash recovery (safe mode) and automatic database backups (`10` §14).

### 5.10 Quality bar (applies to everything above)
Fast, smooth and light are features with numbers: the targets, rules, benchmarks and the
"papercuts we never ship" list in `10-performance-and-polish.md` are part of v1's scope, and
a feature that misses them isn't done.

## 6. Non-goals (v1)

- Any server run by the developer; telemetry; crash reporting services.
- Google / YouTube account sign-in (D18); uploading to YouTube; podcasts; music videos (audio only).
- Accounts shared between people, social features, collaborative playlists.
- CarPlay (impossible without Apple approval); app-store distribution.
- Chromecast/AirPlay casting beyond what the OS output picker offers (LATER).
- Translations other than English (strings are ready; LATER).
- Last.fm scrobbling (LATER; not chosen for v1).
- Tablet-specific layouts beyond the medium breakpoint rules in `03-screens.md`.
- Converting downloads to other formats (FFmpeg isn't shipped; libmpv plays every format YouTube serves).

## 7. Legal and responsibility notes

- yfmp is for personal use. It talks to YouTube's internal API like other third-party clients;
  YouTube's terms don't allow this, and YouTube can change or block it at any time. The README
  says so plainly, as ANM's does. Users are told to download only music they may download.
- No content is ever hosted by the developer.
- MIT licence for yfmp's own code; bundled third-party licences (Inter OFL, Phosphor MIT,
  libmpv/FFmpeg LGPL or GPL, depending on the media_kit build) listed in `THIRD_PARTY_NOTICES.md`
  with source links. The exact libmpv licence is verified in spike S6 (`09-milestones.md`).
