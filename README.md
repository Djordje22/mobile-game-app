# Glug! Water Sort Puzzle (working title)

A color sort puzzle game for Android, built with Flutter. Pour colored liquid
between tubes until every tube holds a single color.

The name is not final. The repository is called `mobile-game-app` until it is.

## Status

Early development. There is no playable build yet. See
[docs/PLAN.md](docs/PLAN.md) for the roadmap and
[docs/PROGRESS.md](docs/PROGRESS.md) for the log.

## Building

Set up the toolchain on macOS with [docs/SETUP_MACOS.md](docs/SETUP_MACOS.md).
Build and run instructions will be added with the Flutter project.

## Configuration

Ad unit IDs live in `config/secrets.json`, which is gitignored. Copy
`config/secrets.example.json` to create it. Debug builds always use Google's
official test ad units, and release builds without real IDs run with ads off.

## License

All rights reserved. You can read the code, but you may not reuse it or
republish the game. See [LICENSE](LICENSE). The owner can switch to MIT later
by replacing that file. Asset licenses are in [CREDITS.md](CREDITS.md).
