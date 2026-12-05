# Third-party notices

YFMP is MIT-licensed. It bundles or links the following components under their own licences.
Dart and Flutter package licences are also shown in the app under **About → Licences**.

| Component | Use | Licence |
| --- | --- | --- |
| [Flutter](https://github.com/flutter/flutter) and the Dart SDK | Framework and runtime | BSD-3-Clause |
| [libmpv / mpv](https://github.com/mpv-player/mpv) via [media_kit](https://github.com/media-kit/media-kit) | Audio playback and filters | LGPL-2.1-or-later (bundled builds from `media_kit_libs_*`) |
| [FFmpeg](https://ffmpeg.org) (inside the libmpv builds) | Decoding | LGPL-2.1-or-later |
| [SQLite](https://sqlite.org) via drift / sqlite3 | Local database | Public domain |
| [Inter](https://rsms.me/inter/) (`assets/fonts/InterVariable.ttf`) | UI typeface | SIL Open Font License 1.1, see `assets/licenses/Inter-OFL.txt` |
| [Phosphor Icons](https://phosphoricons.com) (`assets/fonts/Phosphor-*.ttf`) | Icons | MIT, see `assets/licenses/Phosphor-MIT.txt` |
| [lrclib.net](https://lrclib.net) | Synced lyrics lookups (network service) | Service terms of lrclib |

On Linux the `.deb` and AppImage use the system `libmpv`; its licence depends on how your
distribution built it.

The LGPL components are dynamically linked. You can replace them with your own build of the same
library version; their source code is available from the links above.
