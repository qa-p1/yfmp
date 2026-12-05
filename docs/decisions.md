# Decisions and deviations from the spec

The spec in `docs/spec/` describes the target. This file records where the code knowingly differs
and why. Update it whenever a new deviation is made.

| Area | Spec | What the code does | Why |
| --- | --- | --- | --- |
| Delivery | Milestones M0–M5 with spikes and a beta per milestone (09) | Built in one pass; the first public build is `0.1.0-beta.1` | The owner asked for the whole app at once. Spikes S2, S3, S8 and S10 (device checks) still need a real iPhone and Android phone. |
| State | Riverpod with `riverpod_generator` | Riverpod 3.5 providers written by hand | Fewer generated files and faster builds; codegen can still be added per feature. |
| Models | `freezed` | Plain immutable classes with `copyWith` | Avoids another code generator; sealed classes are still used for failures and states. |
| Icons | `phosphor_flutter` package | Phosphor TTFs bundled under `assets/fonts` and an `YIcons` map | Exact control over weights and tree-shaking. |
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
