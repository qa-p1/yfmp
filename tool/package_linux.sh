#!/usr/bin/env bash
# Packages a `flutter build linux --release` bundle as .tar.gz, .deb and
# (when appimagetool is on PATH) AppImage. Usage: tool/package_linux.sh VERSION
# Run from the repo root; output lands in dist/.
set -euo pipefail
VERSION=${1:?version}
ARCH=${ARCH:-amd64}
BUNDLE=build/linux/x64/release/bundle
ID=io.github.qap1.yfmp
OUT=dist
mkdir -p "$OUT"

# Portable tarball.
tar -C "$BUNDLE" -czf "$OUT/YFMP-$VERSION-linux-x64.tar.gz" .

# Debian package: app in /opt/yfmp, launcher in /usr/bin.
pkg=$(mktemp -d)
mkdir -p "$pkg/DEBIAN" "$pkg/opt/yfmp" "$pkg/usr/bin" "$pkg/usr/share/applications" \
  "$pkg/usr/share/metainfo" "$pkg/usr/share/icons/hicolor/512x512/apps" "$pkg/usr/share/doc/yfmp"
cp -r "$BUNDLE"/. "$pkg/opt/yfmp/"
ln -s /opt/yfmp/yfmp "$pkg/usr/bin/yfmp"
cp linux/packaging/$ID.desktop "$pkg/usr/share/applications/"
cp linux/packaging/$ID.metainfo.xml "$pkg/usr/share/metainfo/"
convert assets/icon/app.png -resize 512x512 "$pkg/usr/share/icons/hicolor/512x512/apps/$ID.png" 2>/dev/null \
  || cp assets/icon/app.png "$pkg/usr/share/icons/hicolor/512x512/apps/$ID.png"
cp LICENSE "$pkg/usr/share/doc/yfmp/copyright"
size=$(du -sk "$pkg" | cut -f1)
cat > "$pkg/DEBIAN/control" <<CTRL
Package: yfmp
Version: $VERSION
Section: sound
Priority: optional
Architecture: $ARCH
Installed-Size: $size
Depends: libgtk-3-0t64 | libgtk-3-0, libmpv2 | libmpv1, libsecret-1-0, libdbus-1-3
Maintainer: YFMP contributors <noreply@users.noreply.github.com>
Homepage: https://github.com/qa-p1/yfmp
Description: Your music, everywhere you are
 A calm music player for YouTube Music and your own files, with synced
 lyrics, offline downloads, smart mixes and optional device sync.
CTRL
cat > "$pkg/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -e
command -v update-desktop-database >/dev/null && update-desktop-database -q /usr/share/applications || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q /usr/share/icons/hicolor || true
POST
chmod 755 "$pkg/DEBIAN/postinst"
dpkg-deb --root-owner-group --build "$pkg" "$OUT/yfmp_${VERSION}_${ARCH}.deb"
rm -rf "$pkg"

# AppImage (bundles the app; libmpv comes from the system).
if command -v appimagetool >/dev/null; then
  app=$(mktemp -d)/YFMP.AppDir
  mkdir -p "$app/usr/bin"
  cp -r "$BUNDLE"/. "$app/usr/bin/"
  cp linux/packaging/$ID.desktop "$app/$ID.desktop"
  cp assets/icon/app.png "$app/$ID.png"
  printf '#!/bin/sh\nHERE="$(dirname "$(readlink -f "$0")")"\nexec "$HERE/usr/bin/yfmp" "$@"\n' > "$app/AppRun"
  chmod +x "$app/AppRun"
  ARCH=x86_64 appimagetool --no-appstream "$app" "$OUT/YFMP-$VERSION-x86_64.AppImage"
fi
ls -la "$OUT"
