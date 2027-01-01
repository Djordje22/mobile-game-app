# Progress log

Newest entry first.

## 2027-01-01: v0.5.0, levels in progress and the daily reminder

**Done**

- The current level and the Daily Challenge continue where the player left them,
  with the undo history, free undos, the extra tube and revealed layers.
  Restarts count across visits too, so Skip stays unlocked.
- Daily reminder at 19:00, only while the puzzle of the day is unsolved: three
  evenings in a row, one more a few days later, then silence until the player
  returns. Tapping it opens the Daily Challenge.
- After the Daily Challenge, the reward track shows the finished day.
- MANUAL_STEPS.md says what can never be changed in the Play Console and AdMob.

**Decisions**

- A level in progress is a list of steps that is replayed (`SavedGame`,
  `GameSession.replay`). It has its own key next to the save, so that a move
  does not write the whole save and its backup. Steps that do not fit the level
  are dropped, for example after an update that changed the level.
- The reminder is our own `Reminders.kt` with `AlarmManager`. The plugin
  `flutter_local_notifications` 23 needs compile SDK 37 and desugaring, which is
  much for one notification. The alarm is inexact, because exact alarms need a
  permission that Google Play reserves for clocks and calendars.

**Fixed**

- The first level opened after the menu had no tap sound and no vibration. The
  listener was a lazy `late` field that nothing touched until the next level.

**Next:** the owner's accounts (MANUAL_STEPS.md). Without them: gameplay video,
music, backlog.

## 2026-12-31: v0.4.0, nine languages and Google Play preparation (Phases 7 and 8)

**Done**

- The game speaks English, German, Spanish, French, Indonesian, Italian,
  Portuguese (BR), Serbian (Latin) and Turkish. It follows the phone, and
  Settings has a choice.
- `test/ui/language_test.dart` opens every screen in every language on two small
  phones, one of them with the largest system text. It fails on overflow, cut
  text and words that break in the middle.
- Developer website with the privacy policy: <https://djordje22.github.io>.
- Store texts in nine languages, seven screenshots per language, the feature
  graphic, a themed icon and a splash picture.
- `tool/bundle.sh` builds and checks the AAB for Google Play.
- STORE_LISTING.md and PLAY_CONSOLE.md, with an answer for every form.

**Decisions**

- Fredoka lacks đ, Đ, ş and Ş. `tool/extend_font.py` builds them from its own
  shapes. The font license allows this. The file also became half as large.
- Text grows with the system setting up to 115%. More would break the panels.
- Screenshots are drawn from the real widgets by a test, so they can be redone
  in all languages with one command after every change of the look.
- The privacy policy says that Firebase is not in the game yet. Update it before
  Phase 6 ships.

**Fixed**

- The No Ads offer was cramped on phones and unreadable at 320 px, with one
  letter per line. The price button now sits below the text there.
- Screen readers merged the back button with the title next to it.
- A long coin count could push the buttons off a small screen.

**Open issues**

- The translations were not checked by native speakers. Ask the testers.
- Real ads and payments still need the owner's accounts.
- Leaving a level loses the moves made in it.

**Next:** the owner's accounts (MANUAL_STEPS.md). Without them: gameplay video,
daily reminder, saving a level in progress, backlog.

## 2026-12-31: v0.3.0, ads and purchases (Phases 4 and 5)

**Done**

- Rewarded videos, interstitials, banner and consent through AdMob.
- Seven products through Google Play Billing: No Ads, the No Ads bundle and
  five coin packs.
- The preview app shows both with test ads and a simulated store. Checked on the
  emulator: consent, banner, video for coins, doubled win, interstitial, buying
  coins and the bundle.
- MANUAL_STEPS.md for the owner, MEDIATION.md for later.

**Decisions**

- Release builds without real AdMob IDs disable the ads SDK in the manifest.
  Test IDs never ship, so players see no ads until the owner sends the IDs.
- What is not on sale is hidden. The shop shows no money prices until the
  products exist in Play Console.
- Coins are saved before a purchase is confirmed to Google. If the game closes
  in between, the next start finishes it, and the purchase token prevents paying
  twice.
- The banner uses the older, lower adaptive size on purpose. The new large one
  covered 14% of the screen and pushed the tubes against the buttons.

**Fixed before release**

- The release build crashed on start, although debug and profile builds and all
  tests were fine. R8 had removed a constructor that the ads SDK's database
  needs. `proguard-rules.pro` keeps it, and `tool/release.sh` now starts the
  finished APK on an emulator before publishing.

**Open issues**

- Real ads and real payments are untested. They need the owner's AdMob and Play
  Console accounts.
- Not tested on a real phone by the developer.
- Leaving a level loses the moves made in it.

**Next:** Phase 7 (languages) and Phase 8 (store listing, privacy policy),
because nothing can be sold before the game is on a Play testing track. Phase 6
needs the owner's Firebase login.

## 2026-12-31: v0.2.0, in-app updates and Phase 3

**Done**

- The game updates itself: prompt on Home, download, verification, Android's
  installer, progress kept. Checked from start to finish on the API 36
  emulator with a local server (0.2.0 to 0.2.1).
- Permanent signing key and two flavors, `sideload` and `play`.
- `tool/release.sh` publishes a version and offers it to installed copies.
- Phase 3: coin prices, boosters, Skip, daily streak, shop with 5 tube styles
  and 6 backgrounds, tutorial, tips, review prompt.

**Decisions**

- The updater opens Android's own installer instead of installing in the
  background. Android 14+ does not let an app restart itself after a
  background install, while the installer offers an "Open" button. The player
  taps "Update" and "Open". Android does not allow skipping that confirmation.
- The review prompt and Play updates are small Kotlin files in the `play`
  flavor. The `in_app_review` plugin still applies the deprecated Kotlin
  Gradle plugin.
- Glass is dark on dark backgrounds. With pale glass, the gray liquid was
  nearly invisible there. `test/ui/skins_test.dart` checks every combination.

**Open issues**

- v0.1.0 has another signature, so it must be uninstalled first. This happens
  only once, and its progress is lost.
- Not tested on a real phone yet: smoothness, sound, vibration, and the
  installer screens of phone makers such as Samsung and Xiaomi.
- Leaving a level loses the moves made in it.

**Next:** Phase 4, ads.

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
