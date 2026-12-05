#!/usr/bin/env bash
# Regenerates every app, tray and notification icon from one drawing.
# Needs ImageMagick 6 or 7 (`convert`/`magick`). Run from the repo root.
set -euo pipefail
IM=$(command -v magick || command -v convert)
BG='#0F0F11'; ACCENT='#F5A524'
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

# Four rounded bars (the "groove" marker), drawn on a 1024 canvas with
# ImageMagick primitives so no SVG renderer is needed.
BARS="roundrectangle 260,432 355,751 48,48 roundrectangle 396,272 491,751 48,48 roundrectangle 532,512 627,751 48,48 roundrectangle 668,352 763,751 48,48"
"$IM" -size 1024x1024 xc:none -fill "$BG" -draw "roundrectangle 0,0 1023,1023 224,224" -fill "$ACCENT" -draw "$BARS" "$tmp/app.png"
"$IM" -size 1024x1024 xc:"$BG" -fill "$ACCENT" -draw "$BARS" "$tmp/full.png"
# Silhouettes are cropped to the bars so they fill small sizes.
"$IM" -size 1024x1024 xc:none -fill '#FFFFFF' -draw "$BARS" -crop 640x640+192+192 +repage "$tmp/mono.png"
"$IM" -size 1024x1024 xc:none -fill "$ACCENT" -draw "$BARS" -crop 640x640+192+192 +repage "$tmp/tray.png"

r() { "$IM" "$1" -background none -filter Lanczos -resize "$2x$2" "$3"; }

mkdir -p assets/icon
r "$tmp/app.png" 1024 assets/icon/app.png
r "$tmp/tray.png" 64 assets/icon/tray.png
for s in 16 24 32 48 64; do r "$tmp/tray.png" $s "$tmp/t$s.png"; done
"$IM" "$tmp"/t16.png "$tmp"/t24.png "$tmp"/t32.png "$tmp"/t48.png "$tmp"/t64.png assets/icon/tray.ico

# Android launcher + status-bar (white silhouette) icons.
for d in mdpi:48:24 hdpi:72:36 xhdpi:96:48 xxhdpi:144:72 xxxhdpi:192:96; do
  IFS=: read -r name launcher stat <<<"$d"
  if [ -d android/app/src/main/res ]; then
    mkdir -p "android/app/src/main/res/mipmap-$name" "android/app/src/main/res/drawable-$name"
    r "$tmp/app.png" "$launcher" "android/app/src/main/res/mipmap-$name/ic_launcher.png"
    r "$tmp/mono.png" "$stat" "android/app/src/main/res/drawable-$name/ic_stat_yfmp.png"
  fi
done

# Windows .ico
if [ -d windows/runner/resources ]; then
  for s in 16 24 32 48 64 128 256; do r "$tmp/app.png" $s "$tmp/a$s.png"; done
  "$IM" "$tmp"/a16.png "$tmp"/a24.png "$tmp"/a32.png "$tmp"/a48.png "$tmp"/a64.png "$tmp"/a128.png "$tmp"/a256.png windows/runner/resources/app_icon.ico
fi

# iOS (no transparency allowed) and macOS app icon sets: keep each file's size.
for set in ios/Runner/Assets.xcassets/AppIcon.appiconset macos/Runner/Assets.xcassets/AppIcon.appiconset; do
  [ -d "$set" ] || continue
  src="$tmp/app.png"; [[ $set == ios/* ]] && src="$tmp/full.png"
  for f in "$set"/*.png; do
    s=$("$IM" identify -format '%w' "$f" 2>/dev/null || identify -format '%w' "$f")
    r "$src" "$s" "$f"
    [[ $set == ios/* ]] && "$IM" "$f" -background "$BG" -alpha remove -alpha off "$f"
  done
done
echo "icons written"
