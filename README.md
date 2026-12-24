<img src="assets/icon/app.png" width="96" alt="yfmp icon">

# yfmp

**Your fav music player.** It plays YouTube Music and your own files, with synced lyrics and offline downloads. The cover sets the mood, everything else stays out of the way.

Free, open source, no account, no ads. Android, iPhone and iPad, Windows, Mac and Linux.

## What it does

- **Find music:** a Home built from what you play, search with filters, charts in Search, and artist, album and playlist pages.
- **Player:** full screen over a blurred, drifting cover, with synced lyrics (lrclib and YouTube), tap to seek and a lyrics editor.
- **Queue:** Up next, shuffle, repeat, autoplay, gapless playback and crossfade.
- **Studio:** 10-band EQ, bass and treble, speed and pitch, loudness levelling, mono, sleep timer and A–B repeat.
- **Library:** liked songs, playlists (M3U export), albums, artists, history, smart lists, files on this device.
- **Offline:** downloads, offline mode and a stream cache.
- **Insights and sync:** listening time, top songs and artists, streaks, and optional sync through your own Supabase project.
- **On computers:** player bar, right panel, tray, media keys, shortcuts and a command palette. It opens `music.youtube.com`, `youtube.com/watch`, `youtu.be` and `yfmp://` links.

## Get it

Get the latest build from [Releases](https://github.com/qa-p1/yfmp/releases). `<v>` in a file name is the version. Check files against `SHA256SUMS.txt` in the release.

- **Android:** `YFMP-<v>-android-universal.apk`, or the smaller `arm64-v8a`, `armeabi-v7a` or `x86_64` file. Allow "install unknown apps".
- **iPhone and iPad:** `YFMP-<v>-iOS-unsigned.ipa`. It is unsigned: sideload it with SideStore or AltStore.
- **Windows:** `YFMP-<v>-windows-x64-setup.exe`, or the portable `YFMP-<v>-windows-x64-portable.zip`. The installer is per user and needs no admin. SmartScreen may warn because it is unsigned.
- **Mac:** `YFMP-<v>-macOS.dmg`. It is unsigned: right-click and choose Open the first time, or run `xattr -dr com.apple.quarantine /Applications/YFMP.app`.
- **Linux:** `yfmp_<v>_amd64.deb`, `YFMP-<v>-x86_64.AppImage` or `YFMP-<v>-linux-x64.tar.gz`. It needs `libmpv` (`libmpv2` on Debian and Ubuntu, `mpv` on Arch).

## How it works

- **Flutter** draws every screen, with `yf_kit`, the design kit all yf apps share.
- **The engine** talks to YouTube Music itself, in Dart.
- **libmpv** plays the sound. It reads from a small proxy on your own device, which caches a song while it plays.
- **Rust** (`yfmp_core`) makes the downloaded files, with cover, lyrics and tags.
- **SQLite** holds your library on the device.

## Privacy

yfmp has no account, no analytics and no server of its own. It goes online for this:

- **YouTube Music:** to search, browse and stream. YouTube sees the songs you stream, like any player.
- **lrclib.net:** to look up synced lyrics.
- **GitHub:** to check for updates, and to fetch the settings for talking to YouTube from this repository.
- **Your Supabase project:** only if you turn on sync. Your library is then stored in your own project, and its keys are kept in the system's secure store.

The stream proxy listens only on `127.0.0.1`. Report security problems as [SECURITY.md](SECURITY.md) says.

## Disclaimer

yfmp is not affiliated with, endorsed by, or connected to YouTube or Google. It uses public YouTube Music web endpoints, which can change without notice.

## Build it

You need Flutter 3.50.2 (Dart 3.14) and Rust through `rustup`. The Rust version is pinned in `native/rust-toolchain.toml`.

```sh
flutter pub get
flutter run                      # current platform
flutter build apk --release      # Android
flutter build ios --release --no-codesign
flutter build macos --release
flutter build windows --release
flutter build linux --release && tool/package_linux.sh <version>   # .deb / .tar.gz / AppImage
```

Linux needs `clang cmake ninja-build pkg-config libgtk-3-dev libmpv-dev libsecret-1-dev libayatana-appindicator3-dev libx11-dev libxi-dev`. On hosts where mimalloc's static build fails, set `YFMP_NO_STATIC_MIMALLOC=1`.

Checks before a push:

```sh
dart format --set-exit-if-changed lib test tool
flutter analyze --no-fatal-infos
dart run tool/check_imports.dart
flutter test
```

Release builds for all five platforms come from `.github/workflows/build.yml`. Push a `v*` tag or run the workflow with a `release_tag` input to publish a GitHub release. Android release signing uses the `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` secrets when they are set; otherwise APKs are debug-signed.

## Where things are

- `lib/core/`: design system, widgets, errors, logging, settings.
- `lib/data/`: the drift database and repositories.
- `lib/engine/`: YouTube (InnerTube), audio, lyrics, downloads, local files, sync, insights, platform.
- `lib/features/`: the screens.
- `native/`: the Rust core for media files.
- `packages/yf_kit/`: the [shared design kit](packages/yf_kit/README.md), a copy. Change it in yfdm.
- `config/`: the settings for talking to YouTube. `supabase/`: the database for sync.
- [docs/spec/](docs/spec/00-README.md): the product and engineering spec. [docs/decisions.md](docs/decisions.md): where the build differs from it.
- [AGENTS.md](AGENTS.md): rules for working on the code and the docs.

## The yf series

- [yfdm](https://github.com/qa-p1/yfdm): your fav download manager.
- [yfmp](https://github.com/qa-p1/yfmp): your fav music player.
- [yfme](https://github.com/qa-p1/yfme): your fav me, one private chat with yourself.
- [yfph](https://github.com/qa-p1/yfph): your phone as the hardware your computer is missing.
- [yfvp](https://github.com/qa-p1/yfvp): your fav video player.

## Licence

[MIT](LICENSE). Third-party licences are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
