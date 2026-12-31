# Progress log

Newest entry first.

## 2026-12-31: Phase 0 started

**Done**

- Wrote PLAN.md, the macOS setup guide and the base repo files.
- Created the public GitHub repo under the temporary name `mobile-game-app`.
- Checked the toolchain. Flutter, a JDK and the Android SDK are missing, and
  only `adb` is installed. Current stable Flutter is 3.50.4, whose Android
  defaults (3.50.1 source) are compileSdk 36, targetSdk 36, minSdk 24 and
  NDK 28.2.13676358.
- Searched both stores for the name "Glug".

**Name conflict (open, owner decides)**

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
