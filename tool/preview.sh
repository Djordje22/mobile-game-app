#!/bin/bash
# Adds the preview app to the GitHub release of the current version. It is a
# separate app with Google's test ads and a simulated store, to look at ads and
# purchases without real money. Run it after tool/release.sh.
set -euo pipefail
cd "$(dirname "$0")/.."

version=$(sed -nE 's/^version: ([^+]+)\+[0-9]+$/\1/p' pubspec.yaml)
flutter build apk --profile --flavor sideload --target-platform android-arm64
out=$(mktemp -d)/gluggle-preview-v$version.apk
cp build/app/outputs/flutter-apk/app-sideload-profile.apk "$out"
gh release upload "v$version" "$out" --repo Djordje22/mobile-game-app --clobber
