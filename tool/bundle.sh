#!/bin/bash
# Builds the file for Google Play: build/play/gluggle-v<version>.aab, with the
# symbols that make its crash reports readable next to it.
#
# An Android emulator must be running. The same code is started there first,
# because only release builds are shrunk and obfuscated.
set -euo pipefail
cd "$(dirname "$0")/.."

fail() {
  echo "error: $*" >&2
  exit 1
}

[ -f android/key.properties ] || fail "android/key.properties is missing"
version=$(sed -nE 's/^version: ([^+]+)\+[0-9]+$/\1/p' pubspec.yaml)
emulator=$(adb devices | awk '/^emulator-.*device$/ { print $1; exit }')
[ -n "$emulator" ] || fail "start the emulator first: emulator -avd gluggle_api36"
out=build/play
mkdir -p "$out/symbols-v$version"

flags=(--release --flavor play --obfuscate
  "--split-debug-info=$out/symbols-v$version")
if [ -f config/secrets.json ]; then
  flags+=(--dart-define-from-file=config/secrets.json)
else
  echo "warning: no config/secrets.json, so this build has no ads" >&2
fi

flutter build appbundle "${flags[@]}"
cp build/app/outputs/bundle/playRelease/app-play-release.aab \
  "$out/gluggle-v$version.aab"

flutter build apk "${flags[@]}" --target-platform android-arm64
apk=build/app/outputs/flutter-apk/app-play-release.apk
python3 tool/check_native_libs.py "$out/gluggle-v$version.aab"
badging=$("$ANDROID_HOME"/build-tools/36.0.0/aapt2 dump badging "$apk")
[[ "$badging" == *"targetSdkVersion:'36'"* ]] || fail "target SDK is not 36"

echo "Starting it on $emulator..."
app=com.djordjebojovic.gluggle
adb -s "$emulator" install -r "$apk" >/dev/null || fail "it does not install"
adb -s "$emulator" logcat -c
adb -s "$emulator" shell am start -W -n "$app/.MainActivity" >/dev/null
sleep 10
pid=$(adb -s "$emulator" shell pidof "$app" || true)
crash=$(adb -s "$emulator" logcat -d -b crash | grep "$app" || true)
[ -n "$pid" ] && [ -z "$crash" ] || fail "the app crashes on start"
ls -lh "$out"
