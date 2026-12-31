#!/bin/bash
# Publishes the version in pubspec.yaml to GitHub. Every installed copy then
# offers it as an update.
#
# Usage: tool/release.sh "First note" "Second note" ...
#
# The notes are shown to players. Raise `version:` in pubspec.yaml first, both
# the name and the build number after the plus sign. An Android emulator must be
# running, because the finished APK is started there before it is published.
set -euo pipefail
cd "$(dirname "$0")/.."

REPO=Djordje22/mobile-game-app
MANIFEST=release/latest.json
APK=build/app/outputs/flutter-apk/app-sideload-release.apk
# SHA-256 of the permanent signing certificate. Android refuses updates that
# are signed with any other key.
CERTIFICATE=c54e8e4672481e96adc6431c4b38e8d35b8409e7a461c75896dc261cc846f64f

fail() {
  echo "error: $*" >&2
  exit 1
}

[ $# -gt 0 ] || fail "write at least one release note"
[ "$(git branch --show-current)" = main ] || fail "not on main"
[ -z "$(git status --porcelain)" ] || fail "commit or remove local changes"
git fetch -q origin main
git merge-base --is-ancestor origin/main HEAD || fail "main is behind origin"

version=$(sed -nE 's/^version: ([^+]+)\+([0-9]+)$/\1/p' pubspec.yaml)
code=$(sed -nE 's/^version: ([^+]+)\+([0-9]+)$/\2/p' pubspec.yaml)
emulator=$(adb devices | awk '/^emulator-.*device$/ { print $1; exit }')
[ -n "$emulator" ] || fail "start the emulator first: emulator -avd gluggle_api36"
[ -n "$version" ] && [ -n "$code" ] || fail "bad version in pubspec.yaml"
tag="v$version"
! git rev-parse -q --verify "refs/tags/$tag" >/dev/null || fail "$tag exists"
if [ -f "$MANIFEST" ]; then
  last=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["versionCode"])' "$MANIFEST")
  [ "$code" -gt "$last" ] || fail "build number $code must be above $last"
fi

echo "Checking..."
flutter analyze >/dev/null &
analyze=$!
flutter test >/dev/null &
tests=$!
dart format --output=none --set-exit-if-changed . >/dev/null || fail "run dart format"
wait "$analyze" || fail "flutter analyze found problems"
wait "$tests" || fail "tests failed"

echo "Building $tag..."
defines=()
[ -f config/secrets.json ] && defines=(--dart-define-from-file=config/secrets.json)
flutter build apk --release --flavor sideload \
  --target-platform android-arm,android-arm64 ${defines[@]+"${defines[@]}"}
certificates=$("$ANDROID_HOME"/build-tools/36.0.0/apksigner verify \
  --print-certs "$APK")
[[ "$certificates" == *"SHA-256 digest: $CERTIFICATE"* ]] ||
  fail "the APK is not signed with the release key (android/key.properties)"

# Release builds are optimized differently from all others. One of them once
# crashed on start although every test had passed.
echo "Starting it on $emulator..."
app=com.djordjebojovic.gluggle
adb -s "$emulator" install -r "$APK" >/dev/null || fail "the APK does not install"
adb -s "$emulator" logcat -c
adb -s "$emulator" shell am start -W -n "$app/.MainActivity" >/dev/null
sleep 10
pid=$(adb -s "$emulator" shell pidof "$app" || true)
crash=$(adb -s "$emulator" logcat -d -b crash | grep "$app" || true)
[ -n "$pid" ] && [ -z "$crash" ] || fail "the app crashes on start"

name="gluggle-$tag.apk"
out=$(mktemp -d)
cp "$APK" "$out/$name"
printf -- '- %s\n' "$@" >"$out/notes.md"

echo "Publishing..."
git tag -a "$tag" -m "$tag"
git push -q origin main "$tag"
gh release create "$tag" "$out/$name" --repo "$REPO" --prerelease \
  --title "$tag" --notes-file "$out/notes.md"

# The manifest goes last, so that players never see an update that they cannot
# download.
url="https://github.com/$REPO/releases/download/$tag/$name"
curl -sfL --retry 5 --retry-all-errors -o "$out/download.apk" "$url"
cmp "$out/$name" "$out/download.apk" || fail "the published APK is damaged"
python3 - "$out/$name" "$version" "$code" "$url" "$MANIFEST" "$@" <<'PY'
import hashlib
import json
import sys

apk, version, code, url, manifest, *notes = sys.argv[1:]
data = open(apk, "rb").read()
try:
    minimum = json.load(open(manifest)).get("minVersionCode", 0)
except FileNotFoundError:
    minimum = 0
with open(manifest, "w") as file:
    json.dump(
        {
            "versionCode": int(code),
            "versionName": version,
            "minVersionCode": minimum,
            "url": url,
            "sha256": hashlib.sha256(data).hexdigest(),
            "size": len(data),
            "notes": notes,
        },
        file,
        indent=2,
        ensure_ascii=False,
    )
    file.write("\n")
PY
git add "$MANIFEST"
git commit -q -m "chore(release): offer $tag as an update"
git push -q origin main
echo "Installed copies see it within about 5 minutes (GitHub caches the file)."
echo "Done: https://github.com/$REPO/releases/tag/$tag"
