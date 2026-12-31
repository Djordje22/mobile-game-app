import 'level.dart';
import 'tube.dart';

/// What the generator should build for one level.
class LevelSpec {
  const LevelSpec({
    required this.colors,
    required this.kind,
    required this.rank,
    this.emptyTubes = 2,
    this.capacity = Tube.defaultCapacity,
    this.hiddenLayers = false,
  });

  final int colors;
  final int emptyTubes;
  final int capacity;
  final bool hiddenLayers;
  final LevelKind kind;

  /// Which generated candidate to keep, from 0 (easiest) to 1 (hardest).
  final double rank;
}

/// The whole difficulty curve. Tune the game here, then regenerate the pack
/// with `dart run tool/generate_levels.dart`.
abstract final class DifficultyCurve {
  static const int maxColors = 14;

  /// First level at which each color count is used.
  static const List<(int, int)> _colorSteps = [
    (1, 2),
    (2, 3),
    (4, 4),
    (7, 5),
    (12, 6),
    (21, 7),
    (36, 8),
    (56, 9),
    (86, 10),
    (131, 11),
    (201, 12),
    (321, 13),
    (501, 14),
  ];

  static const int lastTutorialLevel = 3;
  static const int hardEvery = 5;
  static const int breatherEvery = 8;
  static const int firstHiddenLevel = 23;
  static const int hiddenEvery = 6;

  /// Levels over which the candidate rank climbs after colors stop growing.
  static const int _rankRampEnd = 1500;

  static LevelSpec specFor(int level) {
    if (level <= lastTutorialLevel) {
      return LevelSpec(
        colors: _baseColors(level),
        emptyTubes: level == 1 ? 1 : 2,
        kind: LevelKind.tutorial,
        rank: 0,
      );
    }
    final base = _baseColors(level);
    if (level % hardEvery == 0) {
      return LevelSpec(
        colors: _clampColors(base + 1),
        kind: LevelKind.hard,
        rank: 1,
        hiddenLayers: _isHidden(level),
      );
    }
    if (level % breatherEvery == 0) {
      return LevelSpec(
        colors: _clampColors(base - 2),
        kind: LevelKind.breather,
        rank: 0,
      );
    }
    final ramp = (level / _rankRampEnd).clamp(0.0, 1.0);
    return LevelSpec(
      colors: base,
      kind: LevelKind.normal,
      rank: 0.3 + 0.5 * ramp,
      hiddenLayers: _isHidden(level),
    );
  }

  /// The daily board: challenging, but the same size for every player.
  static const LevelSpec daily = LevelSpec(
    colors: 9,
    kind: LevelKind.daily,
    rank: 0.6,
  );

  static LevelKind kindFor(int level) => specFor(level).kind;

  static bool _isHidden(int level) =>
      level >= firstHiddenLevel &&
      (level - firstHiddenLevel) % hiddenEvery == 0;

  static int _baseColors(int level) {
    var colors = _colorSteps.first.$2;
    for (final (from, count) in _colorSteps) {
      if (level >= from) colors = count;
    }
    return colors;
  }

  static int _clampColors(int colors) => colors.clamp(3, maxColors);
}
