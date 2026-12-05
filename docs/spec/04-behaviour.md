# 04 · Behaviour

Exact rules the engine and UI must follow. Each numbered rule gets at least one test (§08).

## 1. Playback model

- One **PlaybackController** per app process owns the queue, the decks and the state stream
  (`PlaybackState`: track, position, buffered, playing, buffering, error, shuffle, repeat, speed,
  volume, context, target device).
- Every UI surface (mini/full player, bar, Android Auto, widgets, media sessions, tray, Connect
  remote, keyboard, command palette) issues the same intents: `play`, `pause`, `toggle`,
  `next`, `previous`, `seek`, `skipTo(index)`, `setShuffle`, `setRepeat`, `playContext`,
  `enqueueNext`, `enqueueLast`, `remove`, `move`, `setSpeed`, `setVolume`.
- **Previous**: if position > 3 s → restart track; else go to previous track (or restart if first).
- **Seek** clamps to [0, duration − 0.5 s]. Seeking during crossfade cancels the fade and keeps the incoming track.

## 2. Queue semantics

- The queue is `history ← current → upNext[] + contextRemaining[] + autoplay[]`.
- `playContext(context, startIndex)` replaces contextRemaining with the context's tracks from
  startIndex, keeps **Up next**, clears autoplay.
- **Play next** inserts at the front of Up next; **Add to queue** appends to Up next.
- When Up next is empty the next track comes from contextRemaining, then autoplay.
- Removing the current track skips to the next.
- Queue (with positions and context) persists to the DB on every change (debounced 500 ms) and
  restores on launch paused at the saved position (setting "Resume on launch", default on).
- Maximum queue size 5,000 tracks; larger contexts are paged in as playback reaches them.

## 3. Shuffle and repeat

- Shuffle on: contextRemaining is shuffled with Fisher-Yates (seeded, seed stored so restart
  restores the same order); the current track stays current; Up next is **not** shuffled.
  Shuffle off restores the original context order after the current track.
- "Shuffle" buttons on collections start the context shuffled from a random track.
- Repeat: Off → All → One (cycle). Repeat All replays the context (re-shuffled if shuffle on).
  Repeat One loops the current track; a manual Next leaves repeat One on and plays the next track.
- Autoplay is skipped while Repeat All/One is active.

## 4. Autoplay radio (Parity)

- Setting on by default. When ≤ 2 tracks remain in the queue (and repeat is off), fetch the
  watch-next radio for the last *played* track (`next` endpoint, playlist `RDAMVM<videoId>`),
  drop tracks already played this session, already in the queue, or "other versions" of
  queued/played songs (same normalized title + primary artist, ignoring "Remastered/Live/
  Lyric video/Official video" suffixes), and append up to 20.
- Autoplay tracks show in the queue's Autoplay section and become normal queue items once reached.

## 5. Gapless and crossfade

- Crossfade 0 s (default) = **gapless**: the next track is preloaded in the same deck's mpv
  playlist (`prefetch-playlist=yes`, `gapless-audio=weak`) and transitions without silence.
- Crossfade N s (1–12): when `remaining ≤ N` on deck A, deck B starts the next track at volume 0
  and an **equal-power** fade runs (A gain = cos(t·π/2), B gain = sin(t·π/2), t: 0→1, 20 updates/s
  using mpv's `volume` property); at t = 1 deck A stops and becomes the standby deck.
- No crossfade (gapless instead) when consecutive tracks are from the same album in album order
  (setting "Gapless albums", default on), when the user skips (instead a 250 ms fade-out), on
  Repeat One, or when the next track isn't buffered (it starts when ready; no silence-filling).
- Both decks always carry the same filter chain (§7).

## 6. Starting playback fast (Parity: "about a second")

1. Tap → immediately show the track as current (optimistic), button shows buffering ring.
2. Resolve the stream (§6.1) or use a cached resolution (valid until 30 min before expiry).
3. Play through the local stream proxy (§6.2); mpv starts as soon as 256 KB is buffered.
4. While a track plays, pre-resolve the next 2 queue tracks and prebuffer the first 512 KB of
   the next one when ≤ 30 s remain. Desktop: hovering a play button for 300 ms pre-resolves it.

### 6.1 Stream resolution
- Port of ANM `ytmusic_service/playback.py` + `client.py`: try clients in order **IOS → ANDROID**
  (`/youtubei/v1/player`), take `streamingData.adaptiveFormats` audio-only formats, choose by
  quality setting: High = highest bitrate (prefers Opus 251 ≈160 kb/s, then AAC 140 ≈128 kb/s);
  Normal = ≤ 128 kb/s; Low = lowest (Opus 249/250 ≈ 50–70 kb/s). Store `loudnessDb` from
  `playerConfig.audioConfig` when present (spike S7 confirms availability).
- If both clients fail or return no audio formats: error `unplayable` (or `regionBlocked` from
  `playabilityStatus.reason`). There is **no yt-dlp fallback** in YFMP.
- InnerTube client names, versions and user agents come from the bundled defaults, overridable
  by `config/innertube.json` fetched from the YFMP repo (§05 4.3), so YouTube client bumps
  don't need an app release.
- A 403/410 on a media request mid-track triggers one re-resolve and resumes at the same position.

### 6.2 Local stream proxy and stream cache
- A loopback HTTP server (`127.0.0.1`, random port, random path token) serves
  `/{token}/stream/{trackId}`. It fetches the media URL with the required headers (User-Agent
  of the resolving client), honours Range requests from mpv, and **tees** bytes into
  `stream_cache/<trackId>.<ext>.part`. When the file completes it's renamed and indexed.
- Replays and seeks into downloaded ranges are served from disk. A fully cached track plays offline.
- Cache budget LRU: 1 GB mobile / 2 GB desktop (setting); entries older than retention
  (default 30 days) are pruned on launch and every 6 h. Downloads never live in the cache.
- Range downloads use 1 MiB chunks with up to 2 concurrent fetches per track (YouTube throttles
  single long requests).

## 7. Sound processing (filter chain)

Built by a pure function `buildAudioFilter(settings, trackGain)` → mpv `af` string, applied to
both decks; changing a setting updates live without a gap.
Order: `volume` (preamp + normalization gain) → 10 × `equalizer` (biquad peaking, bands
32, 64, 125, 250, 500, 1k, 2k, 4k, 8k, 16k Hz, width 1 octave; shelf at 32 Hz and 16 kHz) →
`pan` (balance / mono) → `alimiter` (limit at −1 dBFS, always on when any boost is active).
- **EQ presets** (dB, bands low→high), copied from ANM: Flat 0…; Bass boost [6,5,4,2,0,−1,−1,0,1,2];
  Treble boost [−2,−1,0,0,1,2,3,4,5,6]; Vocal [−2,−1,0,2,4,4,3,1,0,−1]; Rock [4,3,1,−1,−2,1,3,4,4,3];
  Electronic [5,4,1,0,−2,1,2,4,5,4]; Acoustic [2,2,1,2,3,2,2,3,2,1]. Users can save named custom presets (synced).
- **Loudness normalization** (default **on**, target −14 LUFS-like): gain = −loudnessDb for
  YouTube tracks (only if loudnessDb is present), capped at +6 dB boost; local files use
  ReplayGain track gain tags; if neither is known, use mpv `dynaudnorm` (gentle: `f=500:g=31:m=5`).
- **Balance** −1…+1 and **Mono** via `pan`. **Speed** 0.5–2.0 via mpv `speed` with
  `audio-pitch-correction` = Preserve pitch.
- **Volume**: app volume 0–100 (desktop slider; mobile fixed 100, hardware controls system volume).

## 8. Play counting, history and resume (Parity)

- A listen **counts** when played ≥ 30 s or ≥ 50% of duration, whichever comes first, once per
  start of the track (seeking around doesn't double count; Repeat One counts each loop).
- One `history` row per listen start; `ms_played` updated on stop/skip/pause (debounced);
  `counted` set when the threshold is crossed. Listening insights use `ms_played`.
- Privacy setting "Pause listening history" stops writing history (and mixes freeze).
- Resume: saved track + position + queue restore paused on launch; Android Auto/widgets show
  the restored state.

## 9. Lyrics

- Order: user-edited version → cache → lrclib `GET /api/get` (track, artist, album, duration
  ±2 s) → lrclib `/api/search` ranked like ANM (synced first, duration closeness) → YouTube
  lyrics (watch-next "Lyrics" tab; plain text).
- Cache 30 days; "not found" cached 7 days then retried (Parity). Refetch ignores the cache.
- LRC parsing supports `[mm:ss.xx]`, multiple timestamps per line, `[offset:]`; enhanced
  word-level tags are parsed but v1 renders line level.
- Edits save as `user_edited` and sync; "Restore original" removes the edit.

## 10. Downloads

- Sources: a song, an album (also saves the album), a playlist, a mix (snapshot), "Download all
  liked songs" (opt-in toggle on Liked songs that keeps new likes downloaded).
- Quality: setting (default **High** = best original stream, no re-encode). File kept in the
  delivered container (`.webm` Opus or `.m4a` AAC); libmpv plays both everywhere.
- Concurrency: 3 at once by default (1–6). Each download: resolve → ranged fetch (1 MiB chunks,
  resume after interruption using `.part` + stored offset) → verify size → move into
  `downloads/<trackId>.<ext>` → store artwork (largest) and lyrics (if setting on) → mark done.
- States: queued, downloading(progress), paused, failed(reason, retry count), done. Auto-retry
  3× with backoff 5 s / 30 s / 2 min for network errors; then failed.
- Mobile data: downloads wait for Wi-Fi unless "Download over mobile data" is on.
- Android: an ongoing notification shows progress while downloads run (foreground service via
  the audio service or a dedicated one); downloads continue in background. iOS: they pause when
  the app is suspended and resume automatically.
- Desktop download folder (optional setting): files are written as `Artist/Album/NN Title.ext`
  with tags (title, artist, album, track number, year, cover) via `metadata_god`; YFMP still
  indexes them by track ID.
- Removing a download deletes the file; the song stays in the library if saved/liked.
- Storage full → pause the queue, show `storageFull`.

## 11. Your own files

- **Mobile import**: system file picker (multi-select, audio types). Files are copied into
  `local_music/<uuid>.<ext>`; tags read with `audio_metadata_reader` (title, artists, album,
  album artist, track/disc number, year, duration, embedded art, ReplayGain). Missing title → file name.
- **Desktop folders**: user adds folders; initial scan in an isolate; watch for changes
  (create/modify/delete/rename) with `Directory.watch`; rescan unchanged files only when
  size/mtime changed (Parity: "unchanged files are no longer re-read").
- Local tracks get IDs `local:<sha1(file path + size)>` on desktop and `local:<uuid>` on mobile;
  matching albums/artists group by normalized album + album artist; they are separate from
  YouTube albums (no auto-matching in v1).
- Removing a local track from YFMP on mobile deletes YFMP's copy; on desktop it only stops
  indexing (file untouched) unless "Delete file" is confirmed.

## 12. Recommendations and Home data

- **YouTube Music**: home browse (`FEmusic_home`) for Quick picks/Today's pick fallbacks,
  charts (`FEmusic_charts` with region param) for Trending globally / region top / trending
  albums, moods & genres (`FEmusic_moods_and_genres`), related (`next` + related browse).
  Port ANM's section IDs: today-picks, quick-picks, global-trending, trending-albums, region-top.
- **Quick picks**: related tracks of the last 3 played tracks (deduped, not played in last 24 h),
  fallback: charts.
- **Today's pick** (Home hero): chosen once per local day at the same time as mixes and cached
  with the date, so it stays put all day. Candidates in order: (1) an album/single by one of the
  top 5 artists of the last 30 days that you haven't played; (2) the first item of YouTube
  Music's today-picks section not played in the last 7 days; (3) top trending album for your
  region. The why line names the seed ("More like <track>" for 1, "Picked for you" for 2,
  "Trending in <Region>" for 3). "Not interested" in its menu swaps it for the next candidate.
- **On-device mixes** (computed once a day at first launch after 04:00 local, or on demand; all
  deterministic with the date as seed; each 50 tracks):
  - **On repeat**: tracks with ≥ 3 counted plays in the last 30 days, ranked by plays × recency.
  - **Forgotten favourites**: liked or ≥ 5 lifetime plays, not played in 60 days.
  - **Daily Mix 1–3**: group your top 30 artists (90 days) into 3 clusters by co-listening (artists
    played in the same sessions, sessions split by 30 min gaps; greedy agglomerative with Jaccard
    similarity); each mix = 50% your tracks from the cluster + 50% YouTube related tracks of the
    cluster's top 5 tracks, interleaved, no artist twice in a row.
  - **Discover**: related tracks of your 10 most-played recent tracks that are **not** in your
    library/history; max 2 per artist.
  - Mixes need ≥ 20 counted plays; before that, onboarding artist picks seed "Picked for you"
    from those artists' top songs.
- Mixes are local, regenerate daily, and are not synced (each device builds its own from the
  same synced history, so they match).

## 13. Search

- Online search via `search` endpoint with filter params (songs/albums/artists/playlists); top
  results parsed like ANM's Top results. Continuations for paging.
- Library search: SQLite FTS5 over title, artists, album (diacritic-insensitive, prefix matching).
- Recent searches: last 30 entries (query or opened item), synced.

## 14. Playlists

- Create (name required, max 100 chars; description max 300), rename, describe, delete (confirm),
  duplicate ("<name> copy"), pin (max 8 pinned items total).
- Items ordered by fractional index (`06-data-model.md`); reorder/move without renumbering.
- Duplicates allowed; "Find duplicates" lists exact track ID repeats and same-title-artist
  repeats with one-tap removal (Parity).
- Cover: auto 2×2 collage of the first 4 distinct album covers, or a custom image (picked,
  cropped square, stored locally at 1024 px). With sync on, a 512 px JPEG (~60 KB) is uploaded
  to the private `covers` bucket in the user's Supabase Storage (free plan: 1 GB) and other
  devices download it.
- Import from link: fetch YouTube/YouTube Music playlist (continuations until done, cap 5,000),
  create a YFMP playlist named after it with a "Imported from YouTube" note; re-import offers
  "Update from source" (adds new, keeps order of existing).
- Export M3U (desktop): downloaded/local tracks with file paths; others as `https://music.youtube.com/watch?v=` URLs.

## 15. Insights computation

All from `history` (synced, so insights match across devices), computed in an isolate, cached per period:
total `ms_played`, change vs previous equal period, current streak (days with ≥ 1 counted play,
local time zone), top tracks/artists/albums by counted plays (ties: ms_played), daily minutes
series, 7×24 hour-of-week matrix, "new this period" = tracks whose first-ever play falls in the period.

## 16. Platform features

- **Media sessions**: `audio_service` on Android/iOS/macOS (lock screen, notification, headset
  buttons, Bluetooth AVRCP metadata, Android 13 media controls with like action);
  `audio_service_mpris` on Linux; `smtc_windows` on Windows. All show art, title, artist, album,
  duration, position, and like state where supported.
- **Audio focus/interruptions** (`audio_session`): pause on call/other app, resume after
  transient loss if we were playing; duck on navigation prompts; pause when headphones unplug
  (becoming noisy); never auto-resume after the user paused.
- **Android Auto** (via `audio_service` media browser): root tabs **Home** (Continue, Your mixes,
  Quick picks), **Library** (Liked songs, Playlists, Albums, Downloaded), **Recent**; voice/text
  search (`onPlayFromSearch`: best song match, or artist radio/album/playlist by type); custom
  actions Like, Shuffle, Repeat. Browse lists capped at 100 items; artwork via content provider
  URIs. Offline: only downloaded items are playable; others greyed.
- **Widgets**: Android (home_widget, RemoteViews): 4×1 strip (art, title, artist, prev/play/next)
  and 4×2 (adds progress line and like). iOS (WidgetKit extension, SwiftUI): small (art + title)
  and medium (art, title, artist, controls). Data written to the shared container (App Group on
  iOS, SharedPreferences on Android) on track/state change (throttled 1/s); art written as a
  256 px JPEG. iOS 17+: play/pause/next via `AudioPlaybackIntent` that runs in the app; iOS 15–16:
  tap opens the app. Spike S8 verifies App Groups survive SideStore signing.
- **Desktop tray**: icon (monochrome template); menu: current song (disabled label), Play/Pause,
  Next, Previous, Like, Show YFMP, Mini player, Quit. Closing the window keeps playing in the
  tray (setting; first close shows a one-time toast explaining it). Quit stops playback and syncs.
- **Discord status** (opt-in, desktop): "Listening to <title>" / "by <artist>" with elapsed time
  and the YFMP icon; cleared when paused for > 5 min or on quit. Uses a YFMP Discord application
  ID (free) stored in the app's constants.
- **Launch at startup** (opt-in) with "Start minimized to tray".
- **Opening links**: Android intent filters for `https://music.youtube.com/*`,
  `https://www.youtube.com/watch*`, `https://youtu.be/*` ("Open with YFMP"); the `yfmp://`
  scheme on all platforms. A song link plays it, album/playlist/artist links open the page.
- **Audio ramps**: play/resume, pause/stop and seek use short volume ramps so nothing clicks
  (`10` §8).
- **Artwork**: sizing, decoding, caching and sharp-cover upgrades per `10` §5.

## 17. Updates

- Check GitHub Releases latest (`api.github.com/repos/qa-p1/yfmp/releases/latest`,
  unauthenticated) on launch at most every 6 h; compare SemVer; skip pre-releases unless "beta
  builds" is on.
- UI: the You tab and desktop sidebar show "Update available" (dot), a sheet shows "What's new"
  (the release's changelog section) with Install.
- **Android**: download the APK for the device ABI → verify SHA-256 against `SHA256SUMS.txt` →
  open the system installer (`REQUEST_INSTALL_PACKAGES`, FileProvider). Same signing key so data
  is kept.
- **Windows**: download the Inno Setup installer → verify → run with `/SILENT /CLOSEAPPLICATIONS`
  → installer relaunches YFMP.
- **Linux AppImage**: download the new AppImage next to the current one → verify → atomically
  replace → restart. tar.gz installs: notify with link.
- **macOS**: verify and open the DMG; user drags to Applications (best-effort).
- **iOS**: YFMP publishes an AltStore/SideStore-compatible source JSON; users add it once in
  SideStore → Sources and updates appear there. In-app sheet shows notes + "Open SideStore" / "Download IPA".
- Never auto-install without a tap. Downloads resume; failures show plain errors.

## 18. Settings defaults

| Setting | Default | Range / options | Synced |
| --- | --- | --- | --- |
| Crossfade | Off (gapless) | 0–12 s | yes |
| Gapless albums | On | | yes |
| Autoplay radio | On | | yes |
| Skip unplayable | On | | yes |
| Loudness normalization | On | | yes |
| Default speed / preserve pitch | 1.0× / On | 0.5–2.0 | yes |
| Seek distance | 10 s | 5/10/15/30 | yes |
| Resume on launch | On | | device |
| Streaming quality Wi-Fi / mobile | High / Normal | Low, Normal, High | device |
| Download quality | High | Normal, High | device |
| Download over mobile data | Off | | device |
| Simultaneous downloads | 3 | 1–6 | device |
| Include lyrics with downloads | On | | device |
| Stream cache limit | 1 GB mobile, 2 GB desktop | 256 MB–20 GB | device |
| Stream cache retention | 30 days | 1–365 | device |
| Artwork cache limit | 300 MB | 100 MB–2 GB | device |
| Theme / accent / cover tint | System / Marigold / On | | yes |
| Reduce motion | System | System/On/Off | device |
| Lyrics size | Medium | S/M/L | yes |
| Home region | Auto (locale) | country list (ANM regions) | yes |
| Show mixes / charts on Home | On / On | | yes |
| EQ enabled / preset / preamp | Off / Flat / 0 dB | | yes |
| Balance / mono | 0 / Off | | device |
| Sleep fade | 10 s | 0–30 | yes |
| Close button (desktop) | Keep playing in tray | Tray / Quit | device |
| Launch at startup | Off | | device |
| Discord status | Off | | device |
| Pause listening history | Off | | yes |
| Check updates automatically | On | | device |
| Beta builds | Off | | device |
