# Progress log

Newest entry first.

## 2026-12-31: v0.1.0, first playable version

**Done**

- Toolchain installed: Flutter 3.50.1, JDK 21, Android SDK 36, and the
  `gluggle_api36` emulator.
- The owner chose the name **Gluggle**. The repo stays `mobile-game-app`.
- Phase 1: rules, solver, generator, 1,500 verified levels, difficulty curve.
- Phase 2: home, game, win and settings screens, pour animation, boosters,
  sounds, saves, colorblind symbols, hidden layers, Daily Challenge board.
- CI, launcher icon, `v0.1.0` pre-release.

**Decisions**

- The board is one `CustomPainter`. Taps change the logical board at once and
  `BoardScene` animates behind it, so quick taps queue up safely.
- The tilt of a pouring tube comes from the liquid level (`TubePhysics`), so
  the liquid always just reaches the lip.
- Own random generator (`SeededRng`), because Dart does not promise a stable
  sequence for `Random(seed)`. Changing it or the seed salt changes all levels.
- The generator keeps one of six candidates per level. The curve picks how hard.
- Boosters are free until Phases 3 and 4 (`FeatureFlags.freeBoosters`).
- `flutter_launcher_icons` and `flutter_native_splash` only resolved to very
  old versions, so icons come from `tool/generate_icons.sh` instead.

**Open issues**

- Not tested on a real phone yet: smoothness, sound and vibration.
- The APK is signed with this machine's debug key. The first build with the
  real upload key will need an uninstall, which erases progress.
- Leaving a level loses the moves made in it.
- Installed Flutter is 3.50.1. 3.50.4 is out.

**Next:** Phase 3, economy and retention.

## 2026-12-31: Phase 0 started

**Done**

- Wrote PLAN.md, the macOS setup guide and the base repo files.
- Created the public GitHub repo under the temporary name `mobile-game-app`.
- Checked the toolchain. Flutter, a JDK and the Android SDK are missing, and
  only `adb` is installed. Current stable Flutter is 3.50.4, whose Android
  defaults (3.50.1 source) are compileSdk 36, targetSdk 36, minSdk 24 and
  NDK 28.2.13676358.
- Searched both stores for the name "Glug".

**Name conflict (resolved: Gluggle)**

- "Glug: Color Puzzle" (`com.wetmittens.glug`) is on Google Play, dated
  2026-12-18. It is the same genre: pour colored liquid between vials. It
  advertises having no ads.
- "Glug Glug Liquid Pour Puzzle" (`com.digcy.glugglug`) is a pouring puzzle on
  Google Play, dated 2026-12-05.
- Both show 10+ installs. Several water-tracking apps are also called "Glug".
- No app with these names appeared in Google Play (US) or App Store search:
  Gluggle, Gluggo, Glugsy, Pourvana, Sploshy. This is a store search only, not
  a trademark check.

**Next**

1. Owner installs the toolchain with SETUP_MACOS.md.
2. Create the Flutter project and CI, then start Phase 1.

CI is not set up yet because there is no Flutter project for it to check.
