# 03 · Screens and UX

## 1. Information architecture

```
Home ─ Today's pick (hero) · Continue · Quick picks · Your mixes · Trending · Albums · Region top · Moods & genres
Search ─ Idle (recent, moods & genres) · Suggestions · Results (Top / Songs / Albums / Artists / Playlists / In your library)
Library ─ Pinned · Liked songs · Playlists · Songs · Albums · Artists · Downloaded · Local files · Smart lists
You ─ Insights · Devices · Downloads · Settings · About
Detail pages (pushed from anywhere): Album · Artist · Playlist · Mix · Smart list · Mood/genre · Track info
Player layers: Mini player · Full player (Now playing / Lyrics / Queue / Studio) · Devices sheet
Global: Command palette (desktop) · Context menus · Toasts · Update prompt · Setup flows (Sync, Android Auto, Local files)
```

Routing (`go_router`): `/home`, `/search`, `/library/...`, `/you/...`, `/album/:id`, `/artist/:id`,
`/playlist/:id`, `/mix/:id`, `/mood/:params`, `/settings/:section`. Each tab keeps its own
navigation stack (StatefulShellRoute). Deep links: `yfmp://` for pairing and opening content
(`yfmp://album/<id>` etc.); YouTube Music share links pasted into Search open the matching page.

## 2. Shells per form factor

**Compact (< 600, phones):** large-title pages; bottom tab bar (Home, Search, Library, You;
icon + label, 64 dp + safe area); floating mini player 8 dp above the tab bar, 8 dp side inset,
radius 14; full player as a full-screen layer.

**Medium (600–1023, tablets, small windows):** navigation rail (72 dp) with the four
destinations; mini player as a bottom bar across the content; full player as a full-screen
layer with two columns in landscape (art left, controls/lyrics right).

**Expanded (≥ 1024, desktop):**
```
┌──────────┬───────────────────────────────────────────┬───────────────┐
│ Sidebar  │ Content (pushed pages, scrolls)            │ Right panel   │
│ 240 px   │                                            │ 340 px, opt.  │
│ Home     │                                            │ Now playing / │
│ Search   │                                            │ Lyrics / Queue│
│ Library  │                                            │               │
│ You      │                                            │               │
│ ──────── │                                            │               │
│ Pinned + │                                            │               │
│ playlists│                                            │               │
├──────────┴───────────────────────────────────────────┴───────────────┤
│ Player bar 84 px: art·title·like | ⇄ ⏮ ▶ ⏭ ↻  progress | lyrics queue devices studio volume mini │
└────────────────────────────────────────────────────────────────────────┘
```
Sidebar collapsible to 72 px (icons only). Right panel toggled from the player bar; remembers
the last tab. Window minimum 360×600; below 1024 px the medium shell applies. Custom title bar
on Windows/Linux (drag area + window buttons); native on macOS.

## 3. Global patterns

- **Large titles**: Home, Search, Library, You use `largeTitle` that collapses into a 56 dp app
  bar on scroll (detail pages: the hero collapses into an app bar with the title, tinted).
- **Pull to refresh** on Home, Library lists and detail pages (mobile). Desktop: refresh via
  F5/Ctrl+R and the More menu.
- **Context menu** (long-press / right-click / More button), same items everywhere for a track:
  Play next · Add to queue · Like/Unlike · Add to playlist… · Download/Remove download · Go to album ·
  Go to artist (chooser if several) · Start radio · Share link · Track info · Remove from this playlist
  (when in one) · Remove from library (when saved). Albums/playlists/artists get their equivalents
  (Play, Shuffle, Play next, Add to queue, Save/Follow, Download, Pin, Share, Edit/Delete for own playlists).
- **Multi-select** (long-press a row on mobile, Ctrl/Shift-click on desktop): action bar with
  Play, Add to queue, Add to playlist, Download, Like, Remove.
- **Undo**: removing from a playlist or the library, clearing the queue and other bulk removals
  show a toast with Undo (5 s). Deleting a playlist asks for confirmation instead.
- **Offline**: OfflineBanner; online-only rows dimmed with `cloud-slash` and a tap explains
  "Needs internet. Download it to play offline."
- **Loading**: Skeletons matching the final layout; never a centred spinner for page content.
  Cached data shows instantly; background refresh is silent unless it fails (then a small
  inline "Couldn't refresh. Retry").
- **Errors**: inline ErrorState with Retry; messages come from the error catalogue (§8).
- **Haptics** (mobile): light impact on like, long-press menu, queue reorder pick-up/drop; none on scroll.
- **Polish rules**: every screen follows the "papercuts we never ship" list and the rendering
  and animation rules in `10-performance-and-polish.md` §3–4 and §13.

## 4. Onboarding (first run only)

1. **Welcome**: wordmark, one line "Your music, everywhere you are.", button "Get started".
2. **Pick artists you like** (skippable): search field + grid of popular artists from the
   region's charts (circular tiles, multi-select with a tick). "Continue" enabled at 0 (label
   "Skip") or more. Picks seed Home until there's history.
3. **You're in**: short list of what's possible (download, lyrics, sync later), button "Start listening".
Permissions are requested in context, never upfront (notifications on Android when the first
download starts; local files when importing).

Later setup cards on Home (dismissible; a dismissed card never returns): "Use YFMP on all your
devices" (Sync, from day 2), "Use YFMP in your car" (Android only, from day 3, since car
connections can't be detected reliably), "Add your own music" (from day 5). At most one card at a time.

## 5. Home

Order (sections hide when empty; cached for instant paint; refresh on open if older than 30 min):
1. Large title "Home"; trailing: Devices icon (only when sync is on; Fill + accent when playing remotely).
2. Setup card (if any).
3. **Today's pick** (hero, first content on screen): `SectionHeader` "Today's pick" (first
   section: 4 px top margin), then one `HeroCard`, full content width, radius `card 14`,
   padding 12, gap 14. Background is a 135° gradient between two tones of the item's cover
   palette (same tinting algorithm as the player, 02 §3; dark ≈ tones 20→14, light ≈ tones
   92→95), text from that palette at ≥ 4.5:1. Layout is a strict two-column grid: art 112
   (compact) / 160 (expanded, card max 720 wide) on the left; the right column is exactly the
   art's height, top group aligned to the art's top edge and the action row to its bottom edge.
   Top group, each one line with ellipsis: why line ("More like <track>", `label` 12/16 600,
   tint accent), title (20/24 700), "Artist · Album|Single|Playlist" (14/18 500, secondary).
   Action row: Marigold Play pill (34 tall) left, Save (plus-circle, 24) right-aligned.
   Tap card → opens the item; Play starts it. Picked once per day (04 §12), so it doesn't
   reshuffle on every open. Hidden when nothing qualifies (no history and no network).
4. **Continue**: 2×3 `QuickGrid` (compact) / 2×4 (expanded) of the last played collections and
   songs (art 48, title, play-on-hover on desktop).
5. **Quick picks**: songs in a horizontally paged grid of 4 rows (compact) / 3 columns of 4
   (expanded); related to recent listening, falling back to charts.
6. **Your mixes**: tiles for Daily Mix 1–3, On repeat, Forgotten favourites, Discover (see §04).
   Mix tile art: 2×2 collage of top covers with the mix name set in `title2` on a tinted band.
7. **Trending globally** (ranked list of 10, numbered), **Trending albums** (shelf),
   **Top in <Region>** (ranked list).
8. **Moods & genres**: shelf of coloured tiles (colour from YouTube's own tile, darkened to
   pass contrast) leading to mood pages.
Empty (no history and no network): EmptyState "Search for a song to get started." + Search button.

## 6. Search

- **Idle**: search field (auto-focus on desktop, not on mobile tab switch); "Recent" list
  (tracks, artists, albums, queries; clear one or all); Moods & genres grid.
- **Typing**: debounced 250 ms; suggestion list mixes query completions (YT suggestions) with
  instant matches from your library (marked "In your library"). Enter/submit runs the search.
- **Results**: ChipBar (Top, Songs, Albums, Artists, Playlists, In your library). Top = best
  match card (large) + Songs (4) + Artists shelf + Albums shelf + Playlists shelf, each with
  "See all" switching the chip. Each chip view paginates infinitely (continuations).
- Pasting a YouTube/YouTube Music link opens the item (song plays, album/playlist opens,
  playlist offers "Import as playlist").
- No results: "Nothing matched “query”. Try fewer words or check the spelling."

## 7. Library

- Large title "Library"; trailing: "+" (New playlist), sort/view menu.
- ChipBar: Playlists · Songs · Albums · Artists · Downloaded · Local files.
- Top area (no chip selected): **Pinned** (up to 8 tiles), **Liked songs** row (count), then a
  combined list of playlists, saved albums and followed artists sorted by "Recently played"
  (default) / Recently added / Alphabetical / Creator. Grid or list toggle.
- Smart lists live under Playlists as system items: Recently added, Recently played, Most played.
- Songs: all saved, liked and downloaded songs and local files; filter field; sort (Recently
  added, Title, Artist, Album, Most played); "Shuffle all" button at the top.
- Downloaded: everything available offline, total size, "Manage downloads" → You/Downloads.
- Local files (mobile): "Import files" button; desktop: watched folders list with "Add folder".
- Empty states: Playlists "Make a playlist for any mood." [New playlist]; Songs "Songs you like
  or download show up here."; Downloaded "Download songs to play them without internet."

## 8. Detail pages

**Album**: CollectionHeader (art 240, "Album · 2024" / "Single" / "EP", title, artist link,
"12 songs · 41 min", actions). Track list with numbers, disc separators, explicit badges,
downloaded state; songs you own marked "Saved". Footer: release date, label/copyright if provided.
"More by <artist>" shelf. Missing tracks (region-blocked) dimmed with reason on tap.

**Artist**: wide header image (top 40% height, fades into tint) with name in `display`, monthly
audience if YouTube provides it, actions Play (top songs radio), Shuffle, Follow, More (Start radio,
Share). Sections: Popular (5 + "See all"), Albums, Singles & EPs, In your library (if any), Fans
also like (circular shelf), About (description, expandable).

**Playlist (own)**: header with custom cover or 2×2 collage, name, description, "N songs · duration",
actions (Play, Shuffle, Download, More: Edit details, Change cover, Find duplicates, Export M3U
(desktop), Duplicate, Pin, Delete). Edit mode: drag handles, multi-select remove. Bottom:
"Suggested songs" (10, from related), each with "+" that slides it into the list (Parity).

**Playlist (YouTube)**: same, read-only; actions Save to library / Import as playlist / Download.

**Mix / Smart list**: like playlist, read-only, "Updated today" note; Save as playlist.

## 9. Player

### 9.1 Mini player (compact/medium)
Art 40 (radius 6), title (`bodyStrong`), artist (`subhead` text2), play/pause, next; 2 px progress
line along the bottom edge; tint at 18% blended into surface. Tap → full player. Swipe up → full
player. Swipe left/right → next/previous with the cards sliding. Long-press → Devices sheet.
When controlling another device: subtitle replaced by "Playing on <device>", `devices` icon Fill.

### 9.2 Full player (compact)
```
 ╲╱  (drag handle / close)     Playing from Album · Name      ⋯
 ┌──────────────────────────┐
 │        ARTWORK           │   (scales 0.88 when paused)
 └──────────────────────────┘
 Title                                   ♥
 Artist
 ━━━━━━━━━━●──────────────  1:20 / 3:41
     ⇄      ⏮      ( ▶ )      ⏭      ↻
 🎚 Studio   ❝ Lyrics   ≡ Queue   📡 Devices        (icon + label row)
```
Background: artwork tint gradient (§02 2.4). Title/artist tap → album/artist. "Playing from"
tap → the context page. More: track context menu + Sleep timer, Speed shortcut.
Swipe left/right on artwork = next/previous. Volume: hardware buttons (no slider on mobile).
Lyrics preview card under the controls on tall phones (≥ 800 dp): next two lines, tap → Lyrics.

### 9.3 Lyrics view
Full-screen within the player (art shrinks to a 48 px header row with title + controls row
compact). Synced: lines in `lyric` style, active line full opacity, others 40%; auto-scroll keeps
the active line at 30% from top; manual scroll pauses auto-scroll for 4 s with a "Back to now"
pill. Tap a line → seek. Plain lyrics: static scroll, note "Not synced". Actions: Copy, Edit,
Refetch, font size (3 steps). No lyrics: "No lyrics found for this song." + Search again / Add lyrics.
Editor: text area for plain/LRC, "Sync" mode: play and tap a big button as each line starts to
stamp times; nudge ±0.1 s per line; Save writes a user version that wins over fetched lyrics.

### 9.4 Queue
Sections: **Now playing** (row), **Up next** (user-queued, "Clear"), **Playing from <context>**
(remaining context tracks), **Autoplay** (greyed preview of radio picks when the queue is about
to end, with toggle). Drag reorder (handles), swipe to remove (undo toast), tap to jump.
Header actions: Shuffle/Repeat toggles, Save as playlist, Find in queue, Saved queues (save/restore/delete).

### 9.5 Studio (tabs: Playback · Sound · Timer · Markers) (Parity + crossfade)
- **Playback**: speed slider 0.5–2.0 (step 0.05, presets 0.75/1/1.25/1.5), Preserve pitch toggle;
  seek distance (5/10/15/30 s); Crossfade (0–12 s, Off = gapless); Autoplay radio; Skip unplayable.
- **Sound**: Equalizer toggle + preset chips (Flat, Bass boost, Treble boost, Vocal, Rock,
  Electronic, Acoustic, Custom, + saved presets) + 10 vertical band sliders (32 Hz–16 kHz,
  ±12 dB) + Preamp (±12 dB); Balance (L–R), Mono; Loudness normalization; Output device
  (desktop list; mobile opens the system output picker).
- **Timer**: Sleep timer presets (15/30/45/60 min, End of song) + custom minutes (1–1440),
  remaining time, Cancel; Fade before sleep (0–30 s); Stop after current.
- **Markers**: A–B repeat (Set A, Set B, Clear; loop indicator on progress bar), Bookmarks for
  this track (add with optional label, list, tap to jump, delete).
Compact: Studio opens as a sheet over the player. Expanded: right-panel tab.

### 9.6 Desktop player bar and now-playing panel
Bar: left (art 56, title, artist, like), centre (transport + progress with times), right
(lyrics, queue, devices, studio, volume, mini-player). Hover on progress shows time tooltip.
Right panel "Now playing": large tinted art, title, artist, credits, "Next up" preview,
lyrics snippet. Full-screen mode (F11 or from More): large tinted art + lyrics side by side.

### 9.7 Mini player window (desktop)
Always-on-top frameless window, two sizes: **Strip** 380×96 (art, title, controls, progress) and
**Square** 300×300 (art with controls fading in on hover). Draggable anywhere; remembers
position per screen; double-click returns to the main window.

### 9.8 Devices sheet (Connect)
List: This device (name, "Playing"/"Idle"), other online devices with what they play
(art, title, position), offline devices greyed "Last seen 2 h ago". Tap a device → becomes the
playback target ("Play here" for this device). When targeting a remote device, mini/full player
show its state and send commands; volume slider controls the remote. No sync set up: card
explaining Connect with "Set up sync".

## 10. You

Header: device name (editable), sync status line ("Synced 2 min ago" / "Sync off" / "Sync paused: restore your Supabase project").
Rows: Insights (with this week's minutes), Devices, Downloads (with count and size), Settings, About.

**Insights**: period chips (7 days, 30 days, 90 days, Year, All time). Cards: Listening time
(total + change vs previous period), Streak (days), Top songs (5), Top artists (5, circular),
Top albums (5), Daily minutes (bar chart, `fl_chart`), Listening clock (24-segment radial or
7×24 heat grid on expanded), New this period (songs first heard). Every list "See all".

**Downloads**: SegmentedTabs Queue · Downloaded · Failed; header shows overall progress and
storage used; per-row pause/resume/cancel/retry; bulk Pause all / Resume all / Retry failed /
Cancel all; Downloaded tab sorted by date with Remove (swipe/menu) and "Remove all".

**About**: version, build, channel, "What's new", licences, source link, Export logs, legal note.

## 11. Settings (sections; every change saves instantly)

Defaults and exact behaviour in `04-behaviour.md` §18.
1. **Playback**: crossfade, gapless albums, autoplay radio, skip unplayable, normalization,
   default speed, seek distance, resume on launch, play counting (info only).
2. **Audio quality**: streaming on Wi-Fi, streaming on mobile data, downloads quality.
3. **Downloads**: download over mobile data, simultaneous downloads, include lyrics, desktop
   download folder.
4. **Storage**: usage breakdown (Downloads, Stream cache, Artwork, Lyrics, Database, Logs),
   cache limits, Clear stream cache / artwork / lyrics, **Back up library**, **Restore from
   backup**, automatic weekly backup folder (desktop) (`10` §15).
5. **Appearance**: theme (System/Light/Dark), accent, tint with cover art, reduce motion
   (System/On/Off), lyrics text size.
6. **Home**: region, show mixes, show charts.
7. **Sync & devices**: Set up sync / status / this device's name / Add a device (QR) /
   Update sync database / Sign out on this device / Disconnect sync / Delete cloud data.
8. **Library**: local files (import or folders), show local files in Songs.
9. **Android Auto** (Android): how to enable, test button.
10. **Desktop**: close button behaviour (Keep playing in tray / Quit), launch at startup,
    start minimized, media keys, global shortcuts, Discord status, mini player size.
11. **Privacy**: pause listening history, clear search history, clear listening history.
12. **Updates**: check automatically, check now, beta builds (off).
13. **About** (link) and **Reset**: Clear caches · Reset app (keeps downloads) · Erase everything
    (type ERASE to confirm).

## 12. Keyboard shortcuts (desktop; `?` opens the list)

| Keys | Action |
| --- | --- |
| Space | Play/pause (when focus isn't in a text field) |
| ← / → | Seek back/forward by seek distance; Shift = 30 s |
| Ctrl/Cmd + ← / → | Previous / next |
| ↑ / ↓ | Volume ±5% (when player bar or nothing focused) |
| M | Mute |
| L | Like current song |
| S / R | Shuffle / cycle repeat |
| Q / Y / D | Toggle queue / lyrics / devices panel |
| Ctrl/Cmd + K | Command palette |
| Ctrl/Cmd + F or / | Search |
| Ctrl/Cmd + , | Settings |
| Ctrl/Cmd + N | New playlist |
| Ctrl/Cmd + Shift + M | Mini player |
| F11 | Full-screen player |
| Esc | Close panel/dialog/full-screen |
| Alt + ← / → | Back / forward navigation |
Media keys always work (also globally via OS media controls). Optional global shortcuts
(user-assigned, off by default) via `hotkey_manager`.

**Command palette**: fuzzy search across library + online (online results appended as they
arrive), commands ("Play/pause", "Next", "Shuffle on", "Sleep in 30 minutes", "Go to Downloads",
"Open settings: Appearance", "Toggle theme"…). Ranking ported from ANM `quick-find-ranking.ts`
(exact prefix > word prefix > fuzzy; library boosts). Arrow keys + Enter; Enter on a song plays it,
Shift+Enter queues it.

## 13. Copy rules

- Sentence case; verbs on buttons ("Download album", not "Album download").
- Errors: what happened + what to do ("Couldn't load this album. Check your connection and try again.").
- Never blame the user; no exclamation marks; no jargon ("Supabase project" is allowed only in
  the sync setup, where it's explained once).
- Numbers: "1 song", "2 songs"; durations "41 min", "1 hr 12 min"; times "3:41".
- All strings in `lib/l10n/app_en.arb` with descriptions for translators; no string
  concatenation for sentences (ICU plurals/selects).

### Error catalogue (user-facing messages)
| Code | Message |
| --- | --- |
| `offline` | You're offline. Downloaded music still plays. |
| `network` | Couldn't reach YouTube Music. Check your connection and try again. |
| `youtubeChanged` | YouTube Music changed something on its side. Try again later or update YFMP. |
| `unplayable` | This song can't be played right now. Skipping to the next one. |
| `regionBlocked` | This song isn't available in your region. |
| `notFound` | This page doesn't exist anymore. |
| `storageFull` | Your device is out of space. Free some space or remove downloads. |
| `downloadFailed` | Download failed. Retry, or check your connection. |
| `syncPaused` | Sync is paused because your Supabase project is asleep. Open Supabase to restore it; it's free. |
| `syncAuth` | Sign in again to keep syncing. |
| `syncSchemaOld` | Your sync database needs a quick update. |
| `syncLimit` | Your Supabase project hit a free-plan limit. Sync will resume when it resets. |
| `permission` | YFMP needs permission to do that. Open settings to allow it. |
| `localFileMissing` | This file was moved or deleted. |
| `onOtherDevice` | This song is a file on <device>. It can only play there. |
| `unknown` | Something went wrong. Try again. If it keeps happening, export logs from About. |
