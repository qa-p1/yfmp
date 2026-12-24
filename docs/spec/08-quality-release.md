# 08 · Quality, CI and releases

The rules for code, tests, builds and releases.

## 1. Code standards

- Lints: `very_good_analysis` + `riverpod_lint`; zero warnings policy (`flutter analyze
  --fatal-infos`). `dart format` enforced in CI.
- Custom checks (`tool/check_imports.dart`, run in CI):
  - `engine/` and `data/` must not import Flutter widgets/material (05 §3).
  - Feature code must not use literal `Color(`, `Colors.`, `TextStyle(fontSize:`, raw
    `Duration(milliseconds:` for animations, or `EdgeInsets` with non-token numbers; use tokens.
  - No `print`; use the logger.
  - No `dynamic` outside JSON parsing files (`parsing/`, `*_json.dart`).
- Files ≤ 400 lines, `build` methods ≤ ~80 lines (extract widgets), functions ≤ ~60 lines;
  reviewers enforce, CI warns above 500 lines.
- Immutable models (`freezed`), sealed classes for states and failures, exhaustive `switch`.
- No business logic in widgets; widgets read state and send intents.
- Every public engine API has a doc comment stating behaviour and failure codes.
- Strings only from ARB; `tool/check_strings.dart` flags quoted user-facing text in widgets.
- Comments explain *why*; no commented-out code; no TODO without an issue number.

## 2. Repository rules (AGENTS.md / CLAUDE.md)

- Branches: `main` is always releasable; work on `feat/…`, `fix/…`; squash merge.
- Commits: Conventional Commits (`feat:`, `fix:`, `perf:`, `refactor:`, `test:`, `ci:`, `docs:`).
- **Changelog rule (adopted from ANM):** every user-noticeable change adds one line under
  `## Unreleased` in `CHANGELOG.md`: `- **Short title**: One plain sentence.` (title 3–48 chars,
  entry < 200 chars, written for listeners, most important first). Changes users never notice
  put `[no changelog]` in the commit message. CI (`tool/check_changelog.dart`) enforces it.
- Releases rename `## Unreleased` to `## X.Y.Z - YYYY-MM-DD` and bump `pubspec.yaml` version.

## 3. Testing strategy

- **Unit** (`flutter test`)
  - What: queue rules (04 §1–5), filter chain strings, format choice, loudness math, HLC, fractional index, sync merge/apply, LRC parser, lyrics ranking, mixes, insights, search ranking, region detection, update version compare, remote-config validation, deep-link parsing.
  - Gate: engine + data line coverage ≥ 85%.
- **Parsers** (recorded fixtures)
  - What: every InnerTube response type (home, charts, search per filter, album, single, EP, artist, playlist + continuation, next/related, lyrics, player for IOS/ANDROID, moods) parsed into expected models.
  - Gate: 100% fixture pass.
- **Database** (drift in-memory + file fixtures)
  - What: DAOs, FTS, migrations from every previous schema.
  - Gate: all.
- **Supabase SQL** (Postgres 15 service container + `auth.uid()` shim)
  - What: migrations apply cleanly; RLS isolation; LWW trigger; storage path policy.
  - Gate: all.
- **Widget** (`flutter_test`)
  - What: every screen in loading / empty / error / offline / data states; context menus; sheets; keyboard shortcuts; text scale 1.0/1.3/2.0 without overflow (fails on RenderFlex overflow).
  - Gate: all.
- **Golden** (`alchemist` with bundled Inter)
  - What: key screens (Home, Search results, Album, Artist, Playlist, full player, lyrics, queue, Studio tabs, You, Insights, Downloads, Settings, onboarding, sync setup steps, mini window) × light/dark × compact/expanded.
  - Gate: reviewed on change.
- **Accessibility** (`meetsGuideline` (tap target, label, contrast) + `contrast_test.dart`)
  - What: every screen.
  - Gate: all.
- **Integration** (`integration_test` on Linux (xvfb) in CI)
  - What: first run → search (fixture HTTP server) → play (local test audio through proxy) → queue → like → download → offline playback → restart resumes.
  - Gate: all.
- **Audio** (Linux CI with media_kit headless)
  - What: decks play a generated tone file; gapless transition; crossfade gain curve sampled from mpv `volume`; filter changes don't stop playback.
  - Gate: all.
- **Live canary** (scheduled daily workflow)
  - What: real YouTube Music: search, album, artist, resolve + fetch first 64 KB of a stream, lrclib lookup.
  - Gate: opens/updates a GitHub issue on failure; doesn't block releases.
- **Device QA** (manual checklist per release (§8))
  - What: real iPhone (SideStore), Android phone, Linux, Windows.
  - Gate: before tagging.

Fixtures: `tool/record_fixtures.dart` records InnerTube responses (scrubs visitor data and
cookies), stored gzipped in `test_fixtures/youtube/`. A fake HTTP layer serves them in tests;
tests never hit the network (except the canary).

## 4. CI/CD (GitHub Actions; public repo → free standard runners)

**`ci.yml`** (every push and PR):
1. `format` → `analyze` → `check_imports`, `check_strings`, `check_changelog`.
2. `test` (Linux): unit, parsers, DB, widget, accessibility, golden (Linux only; goldens are
   generated on Linux), coverage gate.
3. `sql` (Linux + Postgres service): migrations and RLS tests.
4. `integration` (Linux, xvfb): integration + audio tests.
5. `bench` (Linux): micro benchmarks + desktop UI scenarios in profile mode + startup + RSS;
   compared with `bench/baseline.json`; fails on regressions per `10` §12; posts a summary table
   as the job summary.
6. `size`: `--analyze-size` for the Android arm64 APK on every PR; all artefact sizes on `main`;
   fails on > 1 MB growth without a baseline update (`10` §10).
7. `deps`: `dependency_validator` (unused/undeclared) and the 35-direct-dependency cap.
8. `build-smoke`: Android release APK (Linux) on every PR; full matrix on `main`.
Widget tests run with `leak_tracker_flutter_testing` enabled (`test/flutter_test_config.dart`).
A weekly `soak.yml` runs the 1 h playback soak (`10` §9).

**`build.yml`** (push to `main`, and called by release): matrix

- **Android** on ubuntu-latest: `flutter build apk --release --split-per-abi` + universal APK; signed with release keystore from secrets.
- **iOS** on macos-latest: `flutter build ios --release --no-codesign` → `Payload/Runner.app` zipped to `YFMP-<v>-iOS-unsigned.ipa` (widget extension included).
- **Windows** on windows-latest: `flutter build windows --release` → portable zip + Inno Setup installer (`iscc`).
- **Linux** on ubuntu-22.04 (older glibc for compatibility): `flutter build linux --release` → tar.gz + AppImage (appimagetool; bundles libmpv and its deps).
- **macOS** on macos-latest: `flutter build macos --release` → unsigned DMG (`hdiutil`).

Artifacts kept 14 days; each job runs a smoke launch where possible (Linux/Windows/macOS: start
the app with `--smoke-test` flag that boots, plays a bundled 2 s tone through the engine, exits 0).

**`release.yml`** (tag `vX.Y.Z` pushed after the release commit):
build all → collect assets → `SHA256SUMS.txt` → release notes from the changelog section →
GitHub Release (published; `-beta.N` tags marked pre-release) → regenerate the SideStore source
JSON (`tool/sidestore_source.dart`) and commit it to `gh-pages`
(`https://qa-p1.github.io/yfmp/sidestore.json`).

**`canary.yml`**: daily 06:17 UTC live YouTube Music checks (§3).

Secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEY_PASSWORD`. The keystore is generated once by the owner (`keytool`), backed up
offline; **losing it means users must uninstall to update**. No other secrets exist.

Caching: pub cache, Gradle, CocoaPods keyed on lockfiles. Concurrency groups cancel superseded runs.
Third-party actions pinned to full commit SHAs.

## 5. Versioning

SemVer `MAJOR.MINOR.PATCH`; build number = `github.run_number` offset (monotonic for Android
`versionCode`). Pre-releases `X.Y.Z-beta.N`. `1.0.0` is the first public release (end of M5).

## 6. Platform build specifics

- **Android**: `applicationId io.github.qap1.yfmp`; minSdk 24; permissions: INTERNET,
  FOREGROUND_SERVICE, FOREGROUND_SERVICE_MEDIA_PLAYBACK, FOREGROUND_SERVICE_DATA_SYNC (downloads),
  POST_NOTIFICATIONS (asked at first download), WAKE_LOCK, REQUEST_INSTALL_PACKAGES (updater),
  CAMERA (QR scan, asked when scanning). Android Auto: `automotive_app_desc.xml` + `<meta-data
  android:name="com.google.android.gms.car.application">`. Media-style notification with like action.
  Edge-to-edge (required when targeting Android 15+): draw behind system bars, pad with insets.
  Predictive back: `android:enableOnBackInvokedCallback="true"` + predictive page transitions.
  Intent filters for YouTube links (04 §16). Release builds with `--split-debug-info`.
- **iOS**: bundle ID `io.github.qap1.yfmp`; widget `io.github.qap1.yfmp.widget`; App Group
  `group.io.github.qap1.yfmp` (spike S8 confirms SideStore keeps it working); `UIBackgroundModes:
  audio`; `NSCameraUsageDescription` (QR); `LSApplicationQueriesSchemes`: `sidestore`;
  `ITSAppUsesNonExemptEncryption: false`; `CADisableMinimumFrameDurationOnPhone: true`
  (120 Hz on ProMotion); deployment target 15.0.
- **Windows**: MSIX not used; Inno Setup per-user install (no admin), Start menu shortcut, `yfmp://` protocol registration.
- **Linux**: `.desktop` file with `MimeType=x-scheme-handler/yfmp`, icons, AppStream metadata;
  AppImage update metadata (zsync) optional LATER.
- **macOS**: hardened runtime off (unsigned), `com.apple.security.network.client`, URL scheme `yfmp`.

## 7. Licences

- yfmp: MIT (`LICENSE`).
- `THIRD_PARTY_NOTICES.md` generated by `tool/licenses.dart` from `flutter pub deps` +
  `LicenseRegistry`, plus native components: libmpv and FFmpeg (from media_kit's prebuilt
  libraries: exact licence (LGPL vs GPL build) and source links confirmed in spike S6),
  Inter (OFL 1.1), Phosphor (MIT), SQLite (public domain). Shown in About → Licences.
- If a bundled native library is GPL, the combined binaries are distributed under GPL-compatible
  terms (MIT is compatible) and the README/notices link the corresponding sources for each release.

## 8. Release checklist (manual, per release)

- [ ] CI green on the tag commit; canary green within the last 24 h.
- [ ] Android: install over previous version, library intact; background play 10 min screen off; Android Auto (DHU or car) browse/search/play; widget controls.
- [ ] iPhone (SideStore): install/update via source; lock-screen controls; next track while locked; widget; sync and Connect with desktop.
- [ ] Linux and Windows: install/update path; tray; media keys; mini window; close-to-tray; Discord (opt-in).
- [ ] macOS artefact launches in CI smoke (best-effort).
- [ ] Offline: airplane mode → downloads play, online items explain.
- [ ] Sync: fresh setup on a new Supabase project from scratch with the guide only.
- [ ] Performance targets (`10` §2) measured: device benchmarks on R2 (and R3 if available), Performance HUD run on the iPhone (R1), desktop runs on R4/R5; results committed to `bench/results/`.
- [ ] Papercuts list (`10` §13) walked through on phone and desktop.
- [ ] Backup → erase → restore round trip on one device.
- [ ] Changelog reads well for listeners; screenshots in README updated if UI changed.
