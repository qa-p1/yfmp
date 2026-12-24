# Third-party notices

yfmp is MIT-licensed. It bundles or links the following components under their own licences.
Dart and Flutter package licences are also shown in the app under **About → Licences**.

- **[Flutter](https://github.com/flutter/flutter) and the Dart SDK**: Framework and runtime. Licence: BSD-3-Clause.
- **[libmpv / mpv](https://github.com/mpv-player/mpv) via [media_kit](https://github.com/media-kit/media-kit)**: Audio playback and filters. Licence: LGPL-2.1-or-later (bundled builds from `media_kit_libs_*`).
- **[FFmpeg](https://ffmpeg.org) (inside the libmpv builds)**: Decoding. Licence: LGPL-2.1-or-later.
- **[SQLite](https://sqlite.org) via drift / sqlite3**: Local database. Licence: Public domain.
- **[Bricolage Grotesque](https://github.com/ateliertriay/bricolage) (`packages/yf_kit/fonts/BricolageGrotesque.ttf`)**: Typeface. Licence: SIL Open Font License 1.1, see `assets/licenses/BricolageGrotesque-OFL.txt`.
- **[Phosphor Icons](https://phosphoricons.com) (`packages/yf_kit/fonts/Phosphor-*.ttf`)**: Icons. Licence: MIT, see `assets/licenses/Phosphor-MIT.txt`.
- **[lrclib.net](https://lrclib.net)**: Synced lyrics lookups (network service). Licence: Service terms of lrclib.

On Linux the `.deb` and AppImage use the system `libmpv`; its licence depends on how your
distribution built it.

The LGPL components are dynamically linked. You can replace them with your own build of the same
library version; their source code is available from the links above.
