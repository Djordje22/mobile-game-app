# macOS toolchain setup (Apple silicon)

Requires Homebrew. No step needs `sudo`. Allow about 10 GB of disk space.

## 1. JDK, Flutter, Android command-line tools

```sh
brew update
brew install openjdk@21
brew install --cask flutter android-commandlinetools
```

## 2. Environment variables

```sh
cat >> ~/.zshrc <<'EOF'

# Flutter / Android development
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
export ANDROID_HOME="/opt/homebrew/share/android-commandlinetools"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
EOF
source ~/.zshrc
```

## 3. Android SDK packages

`--sdk_root` is required: with the Homebrew layout, `sdkmanager` cannot find
the SDK on its own. Running it means you accept the
[Android SDK terms](https://developer.android.com/studio/terms).

```sh
sdkmanager --sdk_root="$ANDROID_HOME" \
  "platform-tools" "platforms;android-36" "build-tools;36.0.0" \
  "ndk;28.2.13676358" "cmake;3.22.1" "emulator" \
  "system-images;android-36;google_apis;arm64-v8a"
```

## 4. Point Flutter at them and check

```sh
flutter config --jdk-dir "$JAVA_HOME" --android-sdk "$ANDROID_HOME"
flutter doctor -v
```

"Android toolchain" must be green. The Xcode and CocoaPods warnings can be
ignored until the iOS build.

## 5. Emulator (optional)

```sh
avdmanager create avd -n gluggle_api36 -d pixel_7 \
  -k "system-images;android-36;google_apis;arm64-v8a"
emulator -avd gluggle_api36
```
