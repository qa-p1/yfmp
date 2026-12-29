# Decisions and deviations from the spec

The spec in `docs/spec/` describes the target. This file records where the code knowingly differs
and why. Update it whenever a new deviation is made.

## Build and tools

- **Delivery**
  - Spec: Milestones M0–M5 with spikes and a beta per milestone (09).
  - Code: Built in one pass; the first public build is `0.1.0-beta.1`.
  - Why: The owner asked for the whole app at once. Spikes S2, S3, S8 and S10 (device checks) still need a real iPhone and Android phone.
- **State**
  - Spec: Riverpod with `riverpod_generator`.
  - Code: Riverpod 3.5 providers written by hand.
  - Why: Fewer generated files and faster builds; codegen can still be added per feature.
- **Models**
  - Spec: `freezed`.
  - Code: Plain immutable classes with `copyWith`.
  - Why: Avoids another code generator; sealed classes are still used for failures and states.
- **Analyzer gate**
  - Spec: No issues.
  - Code: `flutter analyze --no-fatal-infos` (errors and warnings fail; infos remain).
  - Why: About 90 style infos, mostly `discarded_futures` on fire-and-forget calls.
- **Formatting**
  - Spec: Default page width.
  - Code: `page_width: 200`, `trailing_commas: preserve`.
  - Why: Dense widget trees read better on one line.
- **CI coverage**
  - Spec: Goldens, Supabase SQL, integration, audio, bench, size, deps jobs.
  - Code: Format, analyze, import rules, unit tests; build + release for 5 platforms.
  - Why: Those jobs need fixtures and baselines recorded on real devices; still to do.
- **Linux build**
  - Spec: Default.
  - Code: `YFMP_NO_STATIC_MIMALLOC=1` switch.
  - Why: mimalloc's static build fails on some hosts.
- **Linux runner**
  - Spec: Default link order.
  - Code: `libgcc_s` linked first (`linux/runner/CMakeLists.txt`).
  - Why: `libflutter_linux_gtk.so` exports its own `_Unwind_*`; LuaJIT in system libmpv unwound through them and crashed.

## Look and screens

- **Look (yf series)**
  - Spec: Own tokens, Inter, white or crimson buttons (02).
  - Code: Colours, type, shapes and the wordmark come from `packages/yf_kit`, the kit every yf app shares; `lib/core/design` maps them to yfmp's token names. Marigold is the default accent.
  - Why: The yf apps should look like one family. The kit is a copy: change it in yfdm's `packages/yf_kit` and copy it over (`tool/kit.dart check` fails CI when a copy was edited).
- **Player and lyrics**
  - Spec: n/a.
  - Code: Kept their own layout and cover colours, only the font, corners and accent changed.
  - Why: The owner likes them as they are.
- **Mini player progress**
  - Spec: A line along the edge.
  - Code: A wave of the cover's colour that fills the card as the song plays.
  - Why: It's the kit's progress shape, also used for downloads in yfdm.
- **Name in the app**
  - Spec: "YFMP", in capitals.
  - Code: "yfmp" on every screen; bundle ids, file names of builds and the macOS app name stay as they were.
  - Why: Matches the wordmark; changing ids or the app's file name would break updates.
- **Icons**
  - Spec: `phosphor_flutter` package.
  - Code: The kit's Phosphor fonts and an `YIcons` map.
  - Why: Exact control over weights and tree-shaking, one copy for every yf app.
- **Insights chart**
  - Spec: Chart package.
  - Code: Custom painter.
  - Why: One small chart did not justify a dependency.
- **Visual effects**
  - Spec: Blurred-cover backgrounds, frosted bars, fades, glowing lyrics.
  - Code: Opaque player bar, cover blurred once on a 64 px thumbnail, no alpha gradients or per-line lyric blur.
  - Why: Impeller draws alpha fades with hard bands on Linux and has no raster cache, so live blurs were redone on every frame and made the app lag.
- **Desktop shelves**
  - Spec: Mouse wheel scrolls shelves sideways.
  - Code: Wheel scrolls the page; Shift+wheel or hover arrows scroll the shelf.
  - Why: A shelf under the pointer swallowed page scrolling.
- **Living backdrop (0.2)**
  - Spec: Two colour fields drifting (PLAN C3).
  - Code: One 64 px opaque field of Gaussian blobs, computed once per cover and moved by transforms.
  - Why: Radial alpha gradients banded into hard circles on Impeller, the same problem as the old blurs.

## Playback and data

- **Database file**
  - Spec: App documents dir.
  - Code: Application support dir.
  - Why: Keeps the DB out of user-visible Documents and iCloud/Files.
- **Pinned searches**
  - Spec: Own table.
  - Code: Synced setting.
  - Why: They are a short list and sync for free as a setting.
- **Artist pages**
  - Spec: Songs shelf.
  - Code: Falls back to the artist's Videos shelf when YouTube returns no Songs shelf.
  - Why: Some regions and signed-out sessions get no Songs shelf.
- **Playback errors**
  - Spec: Skip unplayable.
  - Code: Skips, but stops after 3 failures in a row with a message.
  - Why: Prevents silent endless skipping when every stream fails (no network, blocked IP).
- **Player clients**
  - Spec: IOS, then ANDROID (04 §6.1).
  - Code: VISIONOS, then IOS, then ANDROID_VR; every URL is probed at 0, 1 MiB and 3 MiB before use, and a client whose URLs break off after the first part is demoted for 15 min.
  - Why: IOS and ANDROID_VR URLs answer 403 after about 1 MiB without a PO token, and ANDROID formats are cipher-only. VISIONOS serves whole files (as in ANM Player). Remote config uses `schema: 2`; older documents are ignored.
- **Refused links (0.6.1)**
  - Spec: If the clients fail, the song is `unplayable`.
  - Code: Up to 9 rounds of questions within about 12 s before a song counts as unplayable, 5 when no client has any link. Every third round asks all clients, the others only the best one. A link refused from its first byte does not demote its client.
  - Why: Measured on 2026-12-29: YouTube picks a media server by chance for each `player` answer, and some refuse every byte of a link (403), whichever IP asks and on the backup server named in the link too. Waiting does not help, but a new answer does: VISIONOS gave a link that plays within 2 to 6 questions in 12 of 13 cases, the other clients in 0 of 9. "Not a bot" and "not available" come and go the same way.
- **Stream proxy**
  - Spec: Fetch upstream, re-resolve on 403.
  - Code: Same, plus it stops fetching when mpv hangs up and never loops on an empty chunk.
  - Why: `addStream` returns normally when the socket closes, which left whole-song fetches running after every seek.
- **Media files (0.2)**
  - Spec: Dart-only.
  - Code: Rust `yfmp_core` (Ogg remux, lofty tags) built by `native_toolchain_rust`, pinned in `native/rust-toolchain.toml`.
  - Why: No maintained Dart writer handles Ogg Opus with covers, lyrics and ReplayGain. Network and decode stay in Dart and libmpv (PLAN §4).
- **Smart downloads (0.2)**
  - Spec: Unmetered networks only.
  - Code: Runs on any network.
  - Why: There is no reliable metered-network signal on desktop. Phones have one since 0.6.1 (`engine/platform/mobile_data.dart`, by the names of the networks that are up); so far only streaming uses it.
- **Export downloads (0.2)**
  - Spec: All platforms.
  - Code: Desktop only.
  - Why: Android and iOS need the system folder picker and scoped-storage copies.
- **Taste ranking (0.2)**
  - Spec: Weights to be tuned.
  - Code: Play +1, finish +0.5, skip under 30 s -1, like +3, 60-day half-life, artist share 0.3.
  - Why: Starting values; with no history the YouTube order is kept, so new users see no change.

## Platforms

- **Audio output**
  - Spec: n/a.
  - Code: `YFMP_AUDIO_OUT` picks the mpv `ao` (e.g. `null`).
  - Why: Headless machines and screenshot runs have no sound device.
- **Android signing**
  - Spec: Release keystore.
  - Code: Release keystore from CI secrets when present, otherwise debug key.
  - Why: Lets CI produce installable APKs before the keystore exists. Switching keys later forces a reinstall.
- **macOS sandbox**
  - Spec: App Sandbox on.
  - Code: Sandbox off (hardened entitlements for network, files, camera).
  - Why: Local music folders and the loopback proxy; the app is distributed outside the App Store.
- **iOS widget**
  - Spec: Widget extension + App Group.
  - Code: App Group id and widget data writer are in place; the extension target is not yet added.
  - Why: Needs Xcode on a Mac and the SideStore extension check (S8).
- **Discord status**
  - Spec: On.
  - Code: Code present, client id empty, so the setting does nothing.
  - Why: Needs a registered Discord application.
