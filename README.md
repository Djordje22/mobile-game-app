# Gluggle: Water Sort Puzzle

A color sort puzzle game for Android, built with Flutter. Pour colored liquid
between tubes until every tube holds a single color.

<p>
  <img src="docs/screenshots/home.png" width="240" alt="Home screen">
  <img src="docs/screenshots/level.png" width="240" alt="A hard level with 16 tubes">
</p>

## Status

Early development. Playable builds are on the
[releases page](https://github.com/Djordje22/mobile-game-app/releases). See
[docs/PLAN.md](docs/PLAN.md) for the roadmap and
[docs/PROGRESS.md](docs/PROGRESS.md) for the log.

## Building

Set up the toolchain on macOS with [docs/SETUP_MACOS.md](docs/SETUP_MACOS.md).

```sh
flutter pub get
flutter run                  # debug build on a connected device or emulator
flutter test                 # unit, widget and level pack tests
flutter build apk --release
```

`flutter build apk --profile` makes **Gluggle Preview**, a separate app with
Google's test ads and a simulated store. It installs next to the real game.

There are two Android flavors. `sideload` is the default and updates itself
from GitHub releases. `play` is for Google Play and uses Play's in-app updates:
`tool/bundle.sh` builds and checks its AAB.

All text is in `lib/l10n/app_<language>.arb`. `flutter pub get` turns it into
Dart code. The store texts are in `store/listing/`.

| Path | Contents |
|---|---|
| `lib/game/` | Rules, solver, generator, difficulty curve. Pure Dart. |
| `lib/ui/board/` | Board rendering, pour animation, input |
| `lib/ui/screens/` | Home, game, shop, settings |
| `lib/update/` | In-app updates |
| `lib/ads/`, `lib/config/monetization_config.dart` | Ads and when they may appear |
| `lib/store/` | Real-money products and purchases |
| `lib/config/economy.dart` | Coins, prices and rewards |
| `tool/generate_levels.dart` | Regenerates `assets/levels/levels.json` |
| `tool/synth_sounds.py` | Regenerates `assets/audio/` |

## Releasing

1. Raise `version:` in `pubspec.yaml`, both the name and the number after `+`.
2. Commit and start the emulator (`emulator -avd gluggle_api36`). The script
   starts the finished APK there before it publishes anything.
3. Run the script with notes for the players:

   ```sh
   tool/release.sh "New levels" "Fixed the sound on some phones"
   ```

It runs all checks, publishes a signed APK and updates `release/latest.json`.
Installed copies read that file and offer the new version. It needs
`android/key.properties` with the permanent signing key. Android refuses
updates that are signed with any other key.

## Configuration

Ad unit IDs live in `config/secrets.json`, which is gitignored. Copy
`config/secrets.example.json` to create it. Debug builds always use Google's
official test ad units, and release builds without real IDs run with ads off.
The owner's steps for AdMob and Google Play are in
[docs/MANUAL_STEPS.md](docs/MANUAL_STEPS.md).

## License

All rights reserved. You can read the code, but you may not reuse it or
republish the game. See [LICENSE](LICENSE). The owner can switch to MIT later
by replacing that file. Asset licenses are in [CREDITS.md](CREDITS.md).
