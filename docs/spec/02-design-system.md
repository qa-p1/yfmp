# 02 · Design system

The look of yfmp: colour, type, spacing, icons, motion and components.

All values here become code in `lib/core/design/` (tokens) and are the only values widgets may
use. No literal colours, sizes, durations or font weights in feature code (lint-enforced, §08).

## 1. Character

**Inspired by Apple Music, not a copy.** What we take: artwork as the main source of colour,
very large bold titles that collapse into the navigation bar on scroll, a player tinted by the
cover, synced lyrics as a first-class view, calm light and dark themes.

**What makes yfmp its own:**
- Warm neutrals (paper-white and warm near-black) instead of pure white/black and cool greys.
- Marigold accent, used sparingly: primary buttons, progress, active tab, now-playing marker.
- The **Groove marker**: the now-playing row shows a small marigold dot that breathes (scale
  1.0 → 0.7, 1.6 s, ease-in-out) instead of the usual bouncing equalizer bars.
- Thick, tactile progress bar: 4 px at rest, grows to 10 px while touched; time labels ride
  above the thumb while scrubbing.
- Home leads with **your** listening (Continue strip, your mixes) before charts.
- The **Studio** panel (sound tools) as a distinct, named place in the player.

**Anti-"AI-generated" rules (hard rules, checked in design review):**
1. No decorative gradients, blobs, mesh backgrounds or glows. Gradients exist only as artwork
   tints and scrims for legibility.
2. Blur/frosting only on two surfaces: the mini player and the desktop player bar, both over
   content. Nowhere else. On low-end devices or with "Reduce transparency" they fall back to a
   solid surface (`10` §3 rule 4).
3. No sparkle/magic icons, no emoji, no "AI" wording, no exclamation marks in copy.
4. No generic hero illustrations; empty states use one Phosphor icon and one sentence.
5. One accent colour. Semantic colours (danger, success) only for their meaning.
6. Shadows only under artwork in the player and on floating menus.
7. Real hierarchy through type size and weight, not boxes and borders.

## 2. Colour

### 2.1 Theme modes
System (default), Light, Dark. Switches live. True-black option: LATER.

### 2.2 Tokens

Contrast ratios computed with the WCAG 2.x formula (the values are against bg / s1 / s2 / s3).

#### Dark: surfaces and lines

- `bg` `#0F0F11`: app background.
- `surface1` `#17171A`: cards, sheets, sidebar.
- `surface2` `#202024`: raised controls, inputs, chips.
- `surface3` `#2A2A2F`: pressed/selected fills.
- `line` `#FFFFFF` @ 8%: hairlines, dividers.
- `scrim` `#000000` @ 55%: behind sheets/dialogs.

#### Dark: text

- `text1` `#F4F2EE`: primary text, icons. Contrast: 17.1 / 16.0 / 14.5 / 12.8.
- `text2` `#ABA79F`: secondary text, metadata, timestamps. Contrast: 8.0 / 7.5 / 6.8 / 6.0.
- `text3` `#7A766F`: **disabled only** (WCAG-exempt) and decorative. Contrast: 4.2 / …

#### Dark: accent and status

- `accent` `#F5A524`: buttons, progress, active tab, links. Contrast: 9.4 / 8.8 / 8.0 / 7.0.
- `accentPressed` `#E3931A`: pressed accent.
- `onAccent` `#1A1204`: text/icons on accent fills. Contrast: 9.1 on accent.
- `danger` `#FF6A5F`: destructive, errors. Contrast: 6.8 / … / 5.1.
- `success` `#3DD68C`: done, downloaded. Contrast: 10.2 / …

#### Light: surfaces and lines

- `bg` `#FBFAF7`: app background (warm paper).
- `surface1` `#FFFFFF`: cards, sheets, sidebar.
- `surface2` `#F2F0EB`: controls, inputs, chips.
- `surface3` `#E8E5DE`: pressed/selected.
- `line` `#1A1204` @ 9%: hairlines.
- `scrim` `#17140F` @ 40%.

#### Light: text

- `text1` `#17140F`: primary. Contrast: 17.6 / 18.4 / 16.1 / 14.6.
- `text2` `#57534C`: secondary. Contrast: 7.3 / 7.6 / 6.7 / 6.1.
- `text3` `#857F76`: disabled/decorative only.

#### Light: accent and status

- `accent` `#F5A524`: **fills only** (buttons with `onAccent` label, selected chips). Contrast: 1.96 on bg: never for text or thin strokes.
- `accentStrong` `#9A5B00`: accent **text, icons, progress bars, toggles, focus ring** on bg/s1/s2. Contrast: 5.2 / 5.4 / 4.8 (s3: 4.3, so not on s3).
- `onAccent` `#1A1204`: label on accent fill. Contrast: 9.1.
- `danger` `#C2352B`. Contrast: 5.2 / 5.5 / 4.8.
- `success` `#167A48`. Contrast: 5.1 / 5.4 / 4.7.

A unit test (`test/design/contrast_test.dart`) recomputes every text/background pair listed
here and fails below 4.5:1 (text) or 3:1 (non-text UI such as progress bars and focus rings).

### 2.3 Accent choices (Settings → Appearance)
Marigold (default) plus five alternates, each with a dark value, a light-text value and an
on-accent colour, all passing the same tests: Tomato `#FF7A59`/`#B23A1A`, Fern `#7BCB5A`/`#2F7A1F`,
Lagoon `#3FB6C9`/`#0E6E7E`, Rose `#F27BA0`/`#A3305A`, Slate `#B9C2CF`/`#47505C`.
(Light-text values to be finalised by the contrast test; adjust lightness only, keep hue.)

### 2.4 Artwork tinting
Applies to: full player, lyrics view, album/playlist/artist headers, desktop now-playing panel,
Android/iOS widgets. Toggle: Settings → Appearance → "Tint with cover art" (default on).

1. Decode the artwork at 128×128 and quantize with `material_color_utilities`
   (`QuantizerCelebi`, 128 colours), then `Score.score()` to get the seed colour.
2. Build a `TonalPalette` from the seed's hue and chroma (chroma clamped to 16–48 so the result is
   never neon or grey-dead).
3. Dark theme: background gradient top `tone 22` → bottom `tone 10`; surfaces `tone 28`;
   text `tone 95`/`tone 80`; player accent `tone 80` of the seed if its chroma ≥ 24, else the brand accent.
4. Light theme: background `tone 92` → `tone 97`; text `tone 10`/`tone 30`; accent `tone 40` (or
   brand `accentStrong`).
5. Every derived text/background pair is checked at runtime; on failure, fall back to the theme's
   neutral text colours. Never ship unreadable lyrics.
6. Results are cached in the `artwork_palettes` table by artwork URL, so a cover is analysed once.
7. Palette changes cross-fade over 420 ms (respecting Reduce motion: instant).

## 3. Typography

Font: **Inter** (variable, bundled under `assets/fonts/`, OFL). Use the `opsz` axis where
available (Inter 4 Display cut for sizes ≥ 28). Tabular figures (`FontFeature.tabularFigures()`)
for all times, counts and durations.

### Titles

- `display`: 40/44, weight 800, tracking −1.5%. Player title on desktop, album title hero ≥ 600 px wide.
- `largeTitle`: 32/38, weight 800, tracking −1.2%. Screen titles (Home, Search, Library, You).
- `title1`: 24/30, weight 700, tracking −0.8%. Album/playlist titles on phone, section titles on desktop.
- `title2`: 20/26, weight 700, tracking −0.5%. Section titles on phone ("Quick picks").
- `headline`: 17/22, weight 600, tracking −0.3%. Song title in player, list group headers.

### Text and labels

- `body`: 15/22, weight 400, tracking 0. Default text.
- `bodyStrong`: 15/22, weight 600, tracking 0. Row titles.
- `callout`: 14/20, weight 500, tracking 0. Buttons, chips.
- `subhead`: 13/18, weight 500, tracking 0. Row subtitles, metadata.
- `footnote`: 12/16, weight 500, tracking +0.2%. Captions, timestamps, badges.
- `micro`: 11/14, weight 600, tracking +1%. Tab labels, tiny badges.

### Lyrics

- `lyric`: 28/36 (phone) · 34/44 (desktop), weight 700, tracking −1%. Lyrics view lines.

Rules: sentence case everywhere (no ALL CAPS except the 3-letter "EP" and "LP"); max two
weights per component; titles truncate with ellipsis after 2 lines (lists: 1 line); the app must
render without clipping at 200% system text scale (tested, §08).

## 4. Layout and spacing

- 4-pt grid. Spacing scale: `xxs 2 · xs 4 · s 8 · m 12 · l 16 · xl 20 · xxl 24 · 3xl 32 · 4xl 40 · 5xl 56`.
- Page gutters: compact 16, medium 24, expanded 32. Section gap: 32 (compact), 40 (expanded).
- Breakpoints by window width: **compact** < 600, **medium** 600–1023, **expanded** ≥ 1024.
- Content max width on expanded: 1280 (centred) except lists, which stretch.
- Minimum tap target 48×48 dp (44 pt on iOS visual size is fine if hit area is 48).
- Artwork sizes: row 48 (compact) / 40 (desktop dense rows); tile 156 compact / 184 expanded;
  hero 240 compact / 280 expanded; player art = min(width − 48, 420) on phone.

Radii: `artSmall 6` (rows), `art 10` (tiles), `artLarge 14` (hero, player), `card 14`,
`sheet 22` (top corners), `control 12` (inputs), `pill 999` (buttons, chips). Artists are circles.

## 5. Elevation and surfaces

Flat by default. Layering is done with surface tokens, not shadows. Exceptions:
- Player artwork: shadow `0 18 44` black @ 38% (dark) / 18% (light); removed when paused artwork shrinks.
- Menus/popovers: shadow `0 8 24` black @ 30% + 1 px `line` border.
- Mini player and desktop player bar: `surface1` @ 82% + background blur 24 px, 1 px `line` top border.

## 6. Iconography (Phosphor)

- Weights: **Regular** at 20–28 px; **Bold** at ≤ 16 px; **Fill** for active/selected states
  (active tab, liked heart, downloaded, repeat-one, playing).
- Sizes: 16 (inline badges), 20 (rows, buttons), 24 (tab bar, toolbar), 28 (player secondary),
  32 (prev/next), play/pause 34 inside a 64 px accent circle (phone player) / 40 px circle (bar).
- Icons never carry meaning alone in primary actions: tab bar and player secondary row have
  labels or tooltips; every icon button has a semantics label.

Canonical icon map (Phosphor names):

### Navigation

- **Home**: `house`; active: `house` Fill.
- **Search**: `magnifying-glass`; active: Bold.
- **Library**: `books`; active: Fill.
- **You**: `user-circle`; active: Fill.

### Playback

- **Play / Pause**: `play` / `pause` (Fill always).
- **Next / Previous**: `skip-forward` / `skip-back` (Fill).
- **Shuffle**: `shuffle`; active: accent tint + dot.
- **Repeat / Repeat one**: `repeat` / `repeat-once`; active: accent tint.
- **Queue**: `queue`.
- **Lyrics**: `quotes`; active: Fill.
- **Devices**: `devices`; active: Fill when remote.
- **Studio**: `sliders-horizontal`.
- **Sleep timer**: `moon`; active: Fill when running.

### Actions

- **Like**: `heart`; active: `heart` Fill, accent.
- **Download / Downloaded / Downloading**: `arrow-circle-down` / `check-circle` Fill / progress ring.
- **More**: `dots-three` (horizontal; vertical on Android rows: `dots-three-vertical`).
- **Add to playlist**: `plus-circle`.
- **Share**: `share-network` (Android/desktop), `export` (iOS).
- **Settings**: `gear-six`.

### Information and state

- **Insights**: `chart-bar`.
- **Offline**: `cloud-slash`.
- **Local file**: `file-audio`.
- **Explicit**: text badge "E" (not an icon).
- **Error**: `warning-circle`.

## 7. Motion

- `micro`: 120 ms, `Curves.easeOut`. Press states, toggles.
- `standard`: 220 ms, `Cubic(0.2, 0, 0, 1)`. Most transitions, chips, list inserts.
- `emphasis`: 320 ms, `Cubic(0.05, 0.7, 0.1, 1)`. Sheets, page pushes.
- `player`: 420 ms, `Cubic(0.05, 0.7, 0.1, 1)`. Mini ↔ full player.
- `exit`: 180 ms, `Cubic(0.3, 0, 1, 1)`. Dismissals.

Signature motions:
- **Mini → full player**: container transform; artwork flies from the mini player to its place,
  background tint fades in, controls stagger 30 ms apart. Drag down on the full player follows
  the finger; release past 25% height or velocity > 700 dp/s closes.
- **Paused artwork**: scales to 0.88 with `standard`; playing returns to 1.0.
- **Large title collapse**: title shrinks into the app bar between scroll 0 and 52 px.
- **Groove marker** as in §1.
- **Lyrics**: active line glides to 30% from the top with `emphasis`; past lines fade to 40% opacity.

Reduce motion (OS setting or Settings → Appearance): replace movement with 120 ms fades; no
breathing marker (static dot); no artwork scaling.

## 8. Components (library in `lib/core/widgets/`)

Each component has: variants, states (default, hover, pressed, focused, disabled, loading),
semantics, golden tests in light/dark at compact/expanded.

### Buttons and chips

- `YButton`: primary (accent fill, onAccent label), secondary (surface2), tertiary (text), destructive; sizes 40/48; optional leading icon; loading spinner keeps width.
- `YIconButton`: 48 hit area, tooltip on desktop, semantics label required.
- `PlayButton`: accent circle 64/48/40; shows play/pause/buffering ring.
- `ShuffleButton`: round secondary next to Play on collection headers.
- `YChip` / `ChipBar`: filter chips, single/multi select, horizontally scrolling with edge fade.
- `SegmentedTabs`: Downloads/Studio tabs; pill indicator slides.

### Rows, tiles and headers

- `TrackRow`: art (or index for albums), title, explicit badge, subtitle (artists · album/duration), state (downloaded tick, downloading ring, unavailable dim), Groove marker when playing, trailing like + more; swipe actions on mobile (left: add to queue; right: like).
- `MediaTile`: square art + title + subtitle; artists circular; context-menu on long-press/right-click.
- `HeroCard`: Home's Today's pick: cover-tinted gradient card under a section header (art 112/160; right column = art height: why line, title, artist · kind on top, Play pill + Save at the bottom); one per screen.
- `CollectionHeader`: tinted hero: art, eyebrow (Album · 2024), title, artist link, stats, action row (Play, Shuffle, Like/Save, Download, More).
- `SectionHeader`: title2 + optional "See all".
- `ShelfRow`: horizontal scroller of tiles; desktop shows arrow buttons on hover; wheel scroll maps to horizontal.
- `QuickGrid`: 2-column (compact) / 3–4 column grid of compact song or collection tiles.
- `SettingsTile`: title, description, control (switch, value, chevron); instant save.
- `DeviceTile`: platform icon, name, what it's playing, "Play here".
- `ArtworkImage`: decodes at display size, fades in 150 ms, placeholder with music-note glyph on `surface2`.
- `Badge`: "E", "Downloaded", "Local", "On <device>".

### Sliders, sheets and messages

- `ProgressBar`: 4 → 10 px on touch; buffered range in `text3`@30%; accessible slider semantics with time values.
- `VolumeSlider`: desktop; scroll wheel adjusts 5%.
- `YSheet`: bottom sheet (compact) / centred dialog (medium+) with the same content.
- `ContextMenu`: sheet on mobile, popover menu on desktop; same item list.
- `Toast`: bottom, above mini player, 4 s, optional Undo action; max one at a time.
- `EmptyState`: icon 40 + one sentence + optional action.
- `ErrorState`: `warning-circle` + plain message + Retry; never raw exception text.
- `OfflineBanner`: slim bar under app bar: "You're offline. Showing downloaded music."
- `Skeleton`: static blocks in `surface2`, opacity pulse 0.6–1.0 over 1.2 s (no moving shimmer).

## 9. App icon and brand marks

**Concept "Groove":** a warm marigold square; a near-black record centred; one marigold groove
arc on the record's upper right, as if light catches it; a small marigold label dot. Reads at 16 px.

Master SVG (1024×1024; platforms apply their own mask):

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#F5A524"/>
  <circle cx="512" cy="512" r="318" fill="#17140F"/>
  <path d="M 512 284 A 228 228 0 0 1 724 430" fill="none" stroke="#F5A524"
        stroke-width="30" stroke-linecap="round" opacity="0.9"/>
  <circle cx="512" cy="512" r="58" fill="#F5A524"/>
  <circle cx="512" cy="512" r="12" fill="#17140F"/>
</svg>
```

Deliverables (generated by `tool/make_icons.dart` from the master, committed):
- Android adaptive icon (foreground = record on transparent, background = marigold), plus
  **monochrome** layer for Android 13 themed icons.
- iOS: 1024 light, dark variant (record on `#17140F` background with marigold rim), tinted variant.
- Windows `.ico` (16–256), Linux PNGs (16–512) + `.desktop` entry, macOS `.icns`.
- Tray icons: monochrome 16/22/32 px templates (white and black variants; macOS template image).
- Notification small icon (Android): white silhouette of the record + groove.
- Wordmark: "YFMP" in Inter Display 800, tracking −2%, used only in About and the first-run screen.

The icon is final only after a review at 16, 32, 48 and 180 px on light and dark wallpapers.

## 10. Accessibility (MUST)

- Contrast per §2 (tested). Focus ring: 2 px `accent`/`accentStrong` + 2 px offset, visible on keyboard focus only.
- Every interactive element has a semantics label and role; images of covers are decorative
  (excluded) unless they're the only content.
- Text scale up to 200% without clipping or overlap (layout tests at 1.0, 1.3, 2.0).
- Screen readers: logical order; player announces track changes politely; sliders expose value text ("1 minute 20 seconds of 3 minutes 41").
- Full keyboard operation on desktop; logical focus traversal per region (sidebar → content → player bar).
- Reduce motion respected (§7). No information by colour alone (downloaded = icon + label in semantics).
- Touch targets ≥ 48 dp. Swipe actions always have a menu alternative.
