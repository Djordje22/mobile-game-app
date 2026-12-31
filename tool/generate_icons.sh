#!/bin/sh
# Renders every launcher icon size from design/icon.png and
# design/icon_foreground.png. macOS only (uses sips).
#
# The PNGs come from the SVG files next to them, exported at 1024x1024.
set -eu
cd "$(dirname "$0")/.."
RES=android/app/src/main/res
IOS=ios/Runner/Assets.xcassets/AppIcon.appiconset

resize() { # source size target
  mkdir -p "$(dirname "$3")"
  sips -s format png -z "$2" "$2" "$1" --out "$3" >/dev/null
}

for entry in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do
  density=${entry%%:*}
  sizes=${entry#*:}
  resize design/icon.png "${sizes%%:*}" "$RES/mipmap-$density/ic_launcher.png"
  resize design/icon_foreground.png "${sizes#*:}" \
    "$RES/mipmap-$density/ic_launcher_foreground.png"
done

# iOS file names carry their size, for example Icon-App-20x20@2x.png.
for file in "$IOS"/*.png; do
  name=$(basename "$file" .png)
  points=$(echo "$name" | sed -E 's/Icon-App-([0-9.]+)x.*/\1/')
  scale=$(echo "$name" | sed -E 's/.*@([0-9])x/\1/')
  pixels=$(echo "$points * $scale / 1" | bc)
  resize design/icon.png "$pixels" "$file"
done
echo "Icons written"
