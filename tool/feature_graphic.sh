#!/bin/sh
# Exports design/feature_graphic.html to store/feature_graphic.png with the
# Chrome that is installed on this Mac.
set -eu
cd "$(dirname "$0")/.."
profile=$(mktemp -d)
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --hide-scrollbars --allow-file-access-from-files \
  --user-data-dir="$profile" --window-size=1024,500 \
  --screenshot="$PWD/store/feature_graphic.png" \
  "file://$PWD/design/feature_graphic.html" 2>/dev/null
sips -g pixelWidth -g pixelHeight -g hasAlpha store/feature_graphic.png
