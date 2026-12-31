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

| Path | Contents |
|---|---|
| `lib/game/` | Rules, solver, generator, difficulty curve. Pure Dart. |
| `lib/ui/board/` | Board rendering, pour animation, input |
| `lib/ui/screens/` | Home, game, settings |
| `tool/generate_levels.dart` | Regenerates `assets/levels/levels.json` |
| `tool/synth_sounds.py` | Regenerates `assets/audio/` |

## Configuration

Ad unit IDs live in `config/secrets.json`, which is gitignored. Copy
`config/secrets.example.json` to create it. Debug builds always use Google's
official test ad units, and release builds without real IDs run with ads off.

## License

All rights reserved. You can read the code, but you may not reuse it or
republish the game. See [LICENSE](LICENSE). The owner can switch to MIT later
by replacing that file. Asset licenses are in [CREDITS.md](CREDITS.md).
