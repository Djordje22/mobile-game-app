# Plan

Single source of truth for what to build and in what order. To resume work,
read this file, then the latest entry in [PROGRESS.md](PROGRESS.md), and pick
the first unchecked task. "Nastavi po docs/PLAN.md" means exactly that.

**Goals, in order:** (1) revenue from ads and in-app purchases, with retention
good enough to sustain it; (2) a playable build as early as possible, then
continuous improvement.

## Working rules

- Talk to the owner in Serbian (Latin script). Code, comments, commits and docs
  are in English.
- Work autonomously. Stop only for things the owner alone can do (logins,
  accounts, payments, console approvals), and say exactly what to click or run.
- Small Conventional Commits. Push after every milestone. Tag milestones.
- Before each push: `dart format`, `flutter analyze` with zero warnings,
  `flutter test` all green. Game logic needs thorough unit tests.
- Run the app on an emulator or device when one is available and check it.
- Use the latest stable packages and read their current docs on pub.dev.
- Update this file and PROGRESS.md as part of the work.
- Deliver every new version through the in-app updater: raise `version:` in
  `pubspec.yaml` and run `tool/release.sh "note" ...`. The owner asked for this,
  so that nobody has to download the APK again.
- When all phases are done, continue with the backlog, highest revenue or
  retention impact first.

## Decisions

| Area | Decision |
|---|---|
| Framework | Flutter stable and Dart. Widgets, `CustomPainter` and explicit animations. Add Flame only if a feature needs a game loop. |
| Ads | AdMob through `google_mobile_ads` with UMP consent. Everything behind an `AdService` interface so AppLovin MAX can replace it. Mediation adapters come later. |
| IAP | `in_app_purchase` (Google Play Billing). |
| Analytics and tuning | Firebase Analytics, Crashlytics, Remote Config (Phase 6). |
| Name | **Gluggle**, store title "Gluggle: Water Sort Puzzle" (chosen by the owner on 2026-12-31 because "Glug" was taken). Dart code reads it from `lib/config/branding.dart`. |
| applicationId | `com.djordjebojovic.gluggle`. Permanent after the first Play upload, so confirm with the owner before then. |
| Repo | Public, `mobile-game-app`. The owner asked for builds there, so ask before renaming it. |
| Orientation | Portrait only. Phones first, tablets must look fine. |
| SDK levels | `targetSdk 36`. `minSdk` is what the plugins need (Flutter 3.50 defaults to 24). Must support 16 KB memory pages. |
| Updates | Two Android flavors. `sideload` (default) updates itself from GitHub releases. `play` uses Google Play in-app updates, because Google Play forbids apps that update themselves another way. |
| Update manifest | `release/latest.json` on `main`. Every sideloaded copy reads it from `raw.githubusercontent.com/Djordje22/mobile-game-app`, so **do not rename the repo, make it private, or move the file**. |
| Signing | One permanent key for all builds since v0.2.0, stored outside the repo on the owner's Mac (`android/key.properties` points to it). If it is lost, installed copies can never be updated. At the Play launch, upload this same key as the app signing key, so that sideloaded copies can move to the Play version without losing progress. |

## Phase 0: Setup

- [x] Write PLAN.md and PROGRESS.md
- [x] Detect OS and check the toolchain
- [x] Git repo with the project identity, LICENSE, README, CREDITS, .gitignore
- [x] `config/secrets.example.json`
- [x] Search the stores for name conflicts
- [x] Install Flutter, JDK and Android SDK ([SETUP_MACOS.md](SETUP_MACOS.md))
- [x] Final name: Gluggle
- [x] `flutter doctor -v` shows a green Android toolchain
- [x] `flutter create --org com.djordjebojovic --project-name gluggle --platforms android,ios .` and clean up the template
- [x] Set portrait lock, `targetSdk 36`, strict lints
- [ ] Load config with `--dart-define-from-file`. Debug always uses Google's test ad units. Release with missing IDs disables ads.
- [x] GitHub Actions on push and PR: format check, analyze, test, debug APK artifact
- [x] Create an Android 36 emulator

## Phase 1: Game logic (`lib/game/`, pure Dart, no Flutter imports)

- [x] `Tube`: capacity (default 4), ordered units bottom to top
- [x] `Board`: immutable, `copyWith`, equality, canonical hash independent of tube order
- [x] `Move(from, to)` and pour rules
  - Legal if source is not empty, source is not target, target is not full, and target is empty or its top color matches
  - Moves the whole contiguous top segment, as many units as fit
- [x] Pointless moves (complete single-color tube into an empty tube) are excluded from hints and solver but allowed for the player
- [x] Win: every tube is empty, or full with one color
- [x] Deadlock detection: cheap no-legal-moves check first, then the solver only when that passes and the board is small enough
- [x] Unbounded undo stack (the UI limits free undos)
- [x] Solver: iterative DFS or A*, visited set on canonical hashes, move ordering, node and time budget. Returns a path, `unsolvable` or `unknown`.
- [x] Generator: deterministic from a seed. Parameters are colors, capacity, empty tubes and hidden layers. Rejects trivial and unsolvable boards.
- [x] Difficulty score: solution length, branching factor, dead-end ratio, nodes expanded
- [x] Difficulty curve in one config file
  - Levels 1–3 are tutorials with 2–3 colors, then a smooth ramp to 12–14 colors
  - Every 5th level is harder ("Hard" badge, bonus coins); about every 8th is a breather
  - Hidden "?" layers from mid levels on
- [x] `tool/generate_levels.dart`: at least 1,500 verified levels in `assets/levels/levels.json`, compact encoding
- [x] Runtime generation in an isolate beyond the pack, using the same code
- [x] Daily Challenge board seeded by UTC date
- [x] Tests: rules, edge cases, win, deadlock, undo, solver on known boards, generator determinism, every shipped level solvable, difficulty rising on average

## Phase 2: Playable UI, tag `v0.1.0`

- [x] Screens: Home (Play with current level, Daily Challenge, Settings), Game, Level Complete
- [x] Native splash color (final artwork in Phase 8)
- [ ] Remove Ads button on Home, together with Phase 5, so that no button is dead. The Shop button arrived with Phase 3.
- [x] Tube layout in 1–3 rows by count and screen size
- [x] Input: tap to lift, tap target to pour, tap again or empty space to deselect, shake and light haptic on an illegal target
- [x] Pour animation: tube flies over, tilts, stream draws, levels drain and rise smoothly at about 60 fps. The next tap can be queued during it.
- [x] Completed tube: cap or glow, splash particles, sound
- [x] Win: confetti, stars or coins, Next button
- [x] HUD: level, coins, Undo with count, Restart, +1 Tube, Hint, Settings. Boosters are free behind flags in this version.
- [x] Colorblind mode with a distinct symbol per color
- [x] Haptics and low-latency pooled sounds: pour with random pitch, tube complete, win, tap, invalid. CC0 or synthesized, recorded in CREDITS.md.
- [x] Visual style: bright, glossy liquids, soft gradients, rounded tubes, 14+ clearly distinct colors, original art only
- [x] Persistence as JSON in `shared_preferences`, versioned and with a backup copy: level, best results, coins, settings, last daily
- [ ] Add ad counters and entitlements to the save as their phases land (boosters, skins and streak are in)
- [x] Settings: sound, haptics, colorblind, version
- [ ] Settings still to come with their features: music, language, privacy options, restore purchases, privacy policy
- [x] Verify: a widget test plays levels 1 to 60 in a row, progress survives an app update on the emulator, no crashes
- [ ] Verify on a real phone: smoothness, sound, vibration
- [x] APK on a GitHub pre-release tagged `v0.1.0`. It is a release-mode build signed with the debug key, because debug mode stutters. CI builds the debug APK.
- [x] Tell the owner in Serbian how to install it

## Phase 3: Economy and retention, tag `v0.2.0`

All numbers are in `lib/config/economy.dart`.

- [x] Coins: +10 per level, 25 on Hard, +20 for the first win of the day
- [x] Boosters for coins: Undo (5 free per level), +1 Tube (once per level), Hint, Skip Level (after 3 restarts of the same level). Rewarded ads for them come in Phase 4.
- [x] Daily Challenge streak rewards, escalating over days 1–7
- [x] Shop with tube styles and backgrounds for coins. Premium themes come with Phase 5.
- [x] Interactive tutorial on level 1, tips when a booster first appears
- [x] Review prompt once after the win on level 15, never after a loss. Only in the `play` flavor, and only testable on a Play track.
- [ ] Optional daily reminder notification, flag off by default, polite `POST_NOTIFICATIONS` request

### In-app updates (requested by the owner)

- [x] Check on start and on return to the app, prompt on Home, button in Settings
- [x] Download with progress, verify size and SHA-256, hand over to the Android installer, keep progress
- [x] `minVersionCode` in the manifest forces an update when an old version must go
- [x] `tool/release.sh` checks, builds, publishes and then offers the version
- [ ] Test the `play` flavor's update flow on a Play testing track (needs Phase 8)

## Phase 4: Ads

All numbers are defaults in `MonetizationConfig`, later overridable by Remote Config.

- [ ] `AdService` interface and `AdMobAdService`
- [ ] UMP consent on every launch. Load ads only when `canRequestAds` is true. "Privacy options" in Settings when required.
- [ ] Rewarded, always opt-in and kept after Remove Ads: stuck offer (+1 tube), +1 Tube, Hint, Undo refill, Skip Level, 2x coins on Level Complete, free coins in Shop (5 per day)
  - Grant only in the earned-reward callback, preload after each show, hide buttons gracefully when nothing is loaded
- [ ] Interstitial only after a win: from level 4, at least 60 s apart, not within 45 s of a rewarded ad, none in the first 3 minutes of the first session
- [ ] Adaptive anchored banner on Game from level 2, with reserved space. Home banner behind a flag, off.
- [ ] App open ad, implemented and off by default
- [ ] Record `onPaidEvent` value per placement
- [ ] Remove Ads offer after the 5th interstitial, at most once a day. It removes interstitials, banners and app open ads.
- [ ] `docs/MEDIATION.md` for AppLovin, Unity Ads, Liftoff and Meta: packages, AdMob UI steps, consent forwarding, which lack banner bidding. Adapters stay out of `pubspec.yaml` until the accounts exist.

The game is not aimed at children. Target audience in Play Console is 13+.

## Phase 5: In-app purchases

- [ ] Product IDs in a constants file

| ID | Type | Contents | Suggested price |
|---|---|---|---|
| `remove_ads` | non-consumable | No interstitials, banners, app open ads | $2.99–3.99 |
| `no_ads_bundle` | non-consumable | Remove ads, 1,000 coins, exclusive theme ("best value") | $4.99 |
| `coins_small` / `coins_medium` / `coins_large` | consumable | Coins | $0.99 / $2.99 / $4.99 |

- [ ] Purchase stream: pending, success, error, canceled, `completePurchase`
- [ ] Restore, entitlement cache, re-query owned purchases on startup, graceful UI without billing
- [ ] Client-side verification with a clear hook for server-side verification
- [ ] Document that products need an AAB with billing on a testing track first, and how to add license testers

## Phase 6: Firebase

- [ ] **Owner:** `firebase login`, then run `flutterfire configure`
- [ ] Analytics: `level_start`, `level_complete` (level, moves, seconds, boosters), `level_restart`, `stuck_detected`, `booster_use`, `ad_impression` (placement, value), `ad_reward_earned`, `iap_purchase`, `tutorial_complete`, `daily_challenge_complete`
- [ ] Crashlytics for Flutter and native errors
- [ ] Remote Config for every monetization and difficulty parameter, with in-code defaults for offline play
- [ ] Document linking AdMob and Firebase in MANUAL_STEPS.md

## Phase 7: Localization

- [ ] `flutter_localizations` with ARB files: English (default), German, French, Spanish, Portuguese (BR), Italian, Turkish, Indonesian, Serbian (Latin)
- [ ] Localized store listing texts

## Phase 8: Release, tag `v1.0.0`

- [ ] Final name confirmed. Store title at most 30 characters.
- [x] Original vector icon, adaptive icon. Source SVG in `design/`, sizes from `tool/generate_icons.sh`.
- [ ] Splash artwork, themed (monochrome) icon
- [x] Permanent signing key, gitignored `android/key.properties`
- [ ] **Owner:** back up the signing key folder outside this Mac
- [ ] Play App Signing with the same key (see Decisions). Build with `--flavor play`.
- [ ] R8 config, obfuscated release AAB with split debug info, Crashlytics symbols
- [ ] Verify target SDK 36 and 16 KB page compatibility
- [ ] Developer site in `Djordje22.github.io` (does not exist yet): `/app-ads.txt`, `/gluggle/privacy.html`, `/gluggle/`. **Owner:** AdMob publisher ID.
- [ ] `docs/STORE_LISTING.md`: title, short (80) and full (4,000) descriptions, localized versions, feature graphic 1024x500, at least 6 real screenshots with captions
- [ ] `docs/PLAY_CONSOLE.md`: content rating, 13+ audience, contains ads, advertising ID, Data safety answers, category, closed testing (12+ testers for 14 continuous days, recruit 15+), pre-launch report
- [ ] `docs/MANUAL_STEPS.md`: ordered owner checklist with the exact values to send back
- [ ] GitHub release with the AAB and a signed APK. Check that a sideloaded copy updates to the Play version.

## Backlog, highest impact first

1. [ ] Tune the first session (first win under 30 s, no early ads) and the difficulty curve from analytics
2. [ ] More themes and tube skins, plus a seasonal theme
3. [ ] New mechanics: locked tubes that open after N moves, larger tubes on special levels
4. [ ] Play Games Services: achievements, leaderboards, cloud save
5. [ ] Weekly event with a reward chest
6. [ ] Rewarded interstitial at a natural point, behind a flag
7. [ ] Performance on a low-end profile, small AAB, cold start under 2 s
8. [ ] Accessibility: large text, contrast, TalkBack labels
9. [ ] Golden and widget tests, plus an integration test that plays 3 levels
10. [ ] iOS readiness: ATT prompt, SKAdNetwork IDs, App Store listing docs
