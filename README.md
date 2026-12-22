# yfmp

A free, ad-free, account-free YouTube Music player for **iOS, Android, Windows, macOS and Linux**,
built with Flutter. Part of the yf series: it shares its look (`packages/yf_kit`) with
[yfdm](https://github.com/qa-p1/yfdm). The cover sets the mood, everything else stays out of the way.

## Download

Grab the latest build from [Releases](../../releases):

| Platform | File | Notes |
| --- | --- | --- |
| Android | `YFMP-*-android-universal.apk` (or the `arm64-v8a` / `armeabi-v7a` / `x86_64` split) | Allow "install unknown apps". |
| iOS | `YFMP-*-iOS-unsigned.ipa` | Unsigned: sideload with SideStore or AltStore. |
| Windows | `YFMP-*-windows-x64-setup.exe` or the portable `.zip` | Per-user install, no admin needed. SmartScreen may warn (unsigned). |
| macOS | `YFMP-*-macOS.dmg` | Unsigned: right-click → Open the first time, or `xattr -dr com.apple.quarantine /Applications/YFMP.app`. |
| Linux | `.deb`, `.AppImage` or `.tar.gz` | Needs `libmpv` (`libmpv2` on Debian/Ubuntu, `mpv` on Arch). |

Check files against `SHA256SUMS.txt` in the release.

## Features

- Home with quick picks, mixes, charts and moods; search with filters; artist, album, playlist pages.
- Full player over a blurred, drifting cover; synced lyrics (lrclib + YouTube) with tap-to-seek; lyrics editor.
- Queue with Up next, shuffle, repeat, autoplay, gapless playback and crossfade.
- Studio: 10-band EQ, bass/treble, speed and pitch, loudness levelling, mono, sleep timer, A–B repeat.
- Library: liked songs, playlists (M3U export), albums, artists, history, smart lists, files on this device.
- Downloads and offline mode; stream cache.
- Insights: listening time, top songs and artists, streaks.
- Optional sync through **your own** Supabase project (no YFMP server exists).
- Desktop: player bar, right panel, tray, media keys, shortcuts, command palette.
- Deep links: `music.youtube.com`, `youtube.com/watch`, `youtu.be` and `yfmp://`.

## Build from source

Requires Flutter 3.50.2 (Dart 3.14).

```sh
flutter pub get
flutter run                      # current platform
flutter build apk --release      # Android
flutter build ios --release --no-codesign
flutter build macos --release
flutter build windows --release
flutter build linux --release && tool/package_linux.sh 0.1.0   # .deb / .tar.gz / AppImage
```

Linux needs `libgtk-3-dev libmpv-dev libsecret-1-dev libayatana-appindicator3-dev libx11-dev libxi-dev`.
On hosts where mimalloc's static build fails, set `YFMP_NO_STATIC_MIMALLOC=1`.

Checks run in CI:

```sh
dart format --set-exit-if-changed lib test tool
flutter analyze --no-fatal-infos
dart run tool/check_imports.dart
flutter test
```

Release builds for all five platforms come from `.github/workflows/build.yml`. Push a `v*` tag or run
the workflow with a `release_tag` input to publish a GitHub release. Android release signing uses the
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD`
secrets when they are set; otherwise APKs are debug-signed.

## Project layout

```
packages/yf_kit  the look every yf app shares (a copy: change it in yfdm)
lib/core       design system, widgets, errors, logging, settings
lib/data       drift database and repositories
lib/engine     YouTube (InnerTube), audio, lyrics, downloads, local files, sync, insights, platform
lib/features   screens
docs/spec      the product and engineering spec
```

See [docs/decisions.md](docs/decisions.md) for where the build differs from the spec.

## Disclaimer

YFMP is not affiliated with, endorsed by, or connected to YouTube or Google. It uses public
YouTube Music web endpoints, which can change without notice.

## Licence

MIT. Third-party licences are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
