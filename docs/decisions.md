# Decisions and deviations from the spec

The spec in `docs/spec/` describes the target. This file records where the code knowingly differs
and why. Update it whenever a new deviation is made.

| Area | Spec | What the code does | Why |
| --- | --- | --- | --- |
| Delivery | Milestones M0–M5 with spikes and a beta per milestone (09) | Built in one pass; the first public build is `0.1.0-beta.1` | The owner asked for the whole app at once. Spikes S2, S3, S8 and S10 (device checks) still need a real iPhone and Android phone. |
| State | Riverpod with `riverpod_generator` | Riverpod 3.5 providers written by hand | Fewer generated files and faster builds; codegen can still be added per feature. |
| Models | `freezed` | Plain immutable classes with `copyWith` | Avoids another code generator; sealed classes are still used for failures and states. |
| Look (yf series) | Own tokens, Inter, white or crimson buttons (02) | Colours, type, shapes and the wordmark come from `packages/yf_kit`, the kit every yf app shares; `lib/core/design` maps them to yfmp's token names. Marigold is the default accent | The yf apps should look like one family. The kit is a copy: change it in yfdm's `packages/yf_kit` and copy it over (`tool/kit.dart check` fails CI when a copy was edited). |
| Player and lyrics | n/a | Kept their own layout and cover colours, only the font, corners and accent changed | The owner likes them as they are. |
| Mini player progress | A line along the edge | A wave of the cover's colour that fills the card as the song plays | It's the kit's progress shape, also used for downloads in yfdm. |
| Name in the app | YFMP | "yfmp" on every screen; bundle ids, file names of builds and the macOS app name stay as they were | Matches the wordmark; changing ids or the app's file name would break updates. |
| Icons | `phosphor_flutter` package | The kit's Phosphor fonts and an `YIcons` map | Exact control over weights and tree-shaking, one copy for every yf app. |
| Insights chart | Chart package | Custom painter | One small chart did not justify a dependency. |
| Database file | App documents dir | Application support dir | Keeps the DB out of user-visible Documents and iCloud/Files. |
| Pinned searches | Own table | Synced setting | They are a short list and sync for free as a setting. |
| Analyzer gate | No issues | `flutter analyze --no-fatal-infos` (errors and warnings fail; infos remain) | About 90 style infos, mostly `discarded_futures` on fire-and-forget calls. |
| Formatting | Default page width | `page_width: 200`, `trailing_commas: preserve` | Dense widget trees read better on one line. |
| CI coverage | Goldens, Supabase SQL, integration, audio, bench, size, deps jobs | Format, analyze, import rules, unit tests; build + release for 5 platforms | Those jobs need fixtures and baselines recorded on real devices; still to do. |
| Linux build | Default | `YFMP_NO_STATIC_MIMALLOC=1` switch | mimalloc's static build fails on some hosts. |
| Audio output | n/a | `YFMP_AUDIO_OUT` picks the mpv `ao` (e.g. `null`) | Headless machines and screenshot runs have no sound device. |
| Android signing | Release keystore | Release keystore from CI secrets when present, otherwise debug key | Lets CI produce installable APKs before the keystore exists. Switching keys later forces a reinstall. |
| macOS sandbox | App Sandbox on | Sandbox off (hardened entitlements for network, files, camera) | Local music folders and the loopback proxy; the app is distributed outside the App Store. |
| iOS widget | Widget extension + App Group | App Group id and widget data writer are in place; the extension target is not yet added | Needs Xcode on a Mac and the SideStore extension check (S8). |
| Discord status | On | Code present, client id empty, so the setting does nothing | Needs a registered Discord application. |
| Artist pages | Songs shelf | Falls back to the artist's Videos shelf when YouTube returns no Songs shelf | Some regions and signed-out sessions get no Songs shelf. |
| Playback errors | Skip unplayable | Skips, but stops after 3 failures in a row with a message | Prevents silent endless skipping when every stream fails (no network, blocked IP). |
| Player clients | IOS, then ANDROID (04 §6.1) | VISIONOS, then IOS, then ANDROID_VR; every URL is probed at 0, 1 MiB and 3 MiB before use, and a client whose URL is rejected is demoted for 15 min | IOS and ANDROID_VR URLs answer 403 after about 1 MiB without a PO token, and ANDROID formats are cipher-only. VISIONOS serves whole files (as in ANM Player). Remote config uses `schema: 2`; older documents are ignored. |
| Stream proxy | Fetch upstream, re-resolve on 403 | Same, plus it stops fetching when mpv hangs up and never loops on an empty chunk | `addStream` returns normally when the socket closes, which left whole-song fetches running after every seek. |
| Linux runner | Default link order | `libgcc_s` linked first (`linux/runner/CMakeLists.txt`) | `libflutter_linux_gtk.so` exports its own `_Unwind_*`; LuaJIT in system libmpv unwound through them and crashed. |
| Visual effects | Blurred-cover backgrounds, frosted bars, fades, glowing lyrics | Opaque player bar, cover blurred once on a 64 px thumbnail, no alpha gradients or per-line lyric blur | Impeller draws alpha fades with hard bands on Linux and has no raster cache, so live blurs were redone on every frame and made the app lag. |
| Desktop shelves | Mouse wheel scrolls shelves sideways | Wheel scrolls the page; Shift+wheel or hover arrows scroll the shelf | A shelf under the pointer swallowed page scrolling. |
| Media files (0.2) | Dart-only | Rust `yfmp_core` (Ogg remux, lofty tags) built by `native_toolchain_rust`, pinned in `native/rust-toolchain.toml` | No maintained Dart writer handles Ogg Opus with covers, lyrics and ReplayGain. Network and decode stay in Dart and libmpv (PLAN §4). |
| Living backdrop (0.2) | Two colour fields drifting (PLAN C3) | One 64 px opaque field of Gaussian blobs, computed once per cover and moved by transforms | Radial alpha gradients banded into hard circles on Impeller, the same problem as the old blurs. |
| Smart downloads (0.2) | Unmetered networks only | Runs on any network | There is no reliable metered-network signal on desktop; on phones it still needs `connectivity_plus`'s Wi-Fi check wired in. |
| Export downloads (0.2) | All platforms | Desktop only | Android and iOS need the system folder picker and scoped-storage copies. |
| Taste ranking (0.2) | Weights to be tuned | Play +1, finish +0.5, skip under 30 s -1, like +3, 60-day half-life, artist share 0.3 | Starting values; with no history the YouTube order is kept, so new users see no change. |
