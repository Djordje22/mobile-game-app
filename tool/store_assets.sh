#!/bin/sh
# Collects everything the Play Console asks for in build/store/, and packs it
# as build/gluggle-store-assets.zip: icon, feature graphic, and for each
# language the texts and seven 1080x1920 screenshots. macOS only (uses sips).
set -eu
cd "$(dirname "$0")/.."
out=build/store
rm -rf "$out"
flutter test tool/store_screenshots_test.dart >/dev/null
# Google Play refuses pictures with transparency, so they become JPEG files.
for picture in "$out"/*/*.png; do
  sips -s format jpeg -s formatOptions 90 "$picture" \
    --out "${picture%.png}.jpg" >/dev/null
  rm "$picture"
done
for folder in store/listing/*; do
  cp "$folder/title.txt" "$folder/short.txt" "$folder/full.txt" \
    "$out/$(basename "$folder")/"
done
cp store/feature_graphic.png "$out/"
sips -s format png -z 512 512 design/icon.png --out "$out/icon_512.png" >/dev/null
rm -f build/gluggle-store-assets.zip
(cd build && zip -qr gluggle-store-assets.zip store)
ls -lh build/gluggle-store-assets.zip
