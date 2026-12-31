import 'board.dart';
import 'difficulty_curve.dart';
import 'level.dart';
import 'rng.dart';
import 'solver.dart';
import 'tube.dart';

/// Builds solvable boards. The same seed and spec always give the same level.
class LevelGenerator {
  const LevelGenerator({
    this.candidates = 6,
    this.solver = const Solver(maxNodes: 20000),
  });

  /// Boards generated per level. The curve's rank picks one of them.
  final int candidates;
  final Solver solver;

  /// Bump only together with a regenerated level pack, because it changes
  /// every generated level.
  static const int _seedSalt = 0x676C7567;

  static const int _maxAttempts = 400;

  Level forLevelNumber(int number) => generate(
    spec: DifficultyCurve.specFor(number),
    seed: mixSeed(_seedSalt, number),
    number: number,
  );

  /// Everyone gets the same board on the same UTC date.
  Level forDate(DateTime date) {
    final utc = date.toUtc();
    final day = utc.year * 10000 + utc.month * 100 + utc.day;
    return generate(
      spec: DifficultyCurve.daily,
      seed: mixSeed(_seedSalt, day, 1),
      number: day,
    );
  }

  Level generate({
    required LevelSpec spec,
    required int seed,
    required int number,
  }) {
    final rng = SeededRng(seed);
    final found = <({Board board, int par, double score})>[];
    for (
      var attempt = 0;
      attempt < _maxAttempts && found.length < candidates;
      attempt++
    ) {
      final board = randomBoard(spec, rng);
      if (_isTrivial(board)) continue;
      final result = solver.solve(board);
      if (!result.isSolved) continue;
      found.add((
        board: board,
        par: result.moves.length,
        score: difficultyScore(spec.colors, result),
      ));
    }
    if (found.isEmpty) {
      throw StateError('No solvable board for level $number');
    }
    // Break score ties by discovery order so sorting stays deterministic.
    final order = List.generate(found.length, (i) => i)
      ..sort((a, b) {
        final byScore = found[a].score.compareTo(found[b].score);
        return byScore != 0 ? byScore : a.compareTo(b);
      });
    final pick = found[order[((found.length - 1) * spec.rank).round()]];
    return Level(
      number: number,
      board: pick.board,
      par: pick.par,
      kind: spec.kind,
      hasHiddenLayers: spec.hiddenLayers,
    );
  }

  static Board randomBoard(LevelSpec spec, SeededRng rng) {
    final units = [
      for (var color = 1; color <= spec.colors; color++)
        for (var i = 0; i < spec.capacity; i++) color,
    ];
    rng.shuffle(units);
    // Shuffle which palette colors are used, so small levels vary in color.
    final palette = List.generate(DifficultyCurve.maxColors, (i) => i + 1);
    rng.shuffle(palette);
    return Board([
      for (var i = 0; i < spec.colors; i++)
        Tube([
          for (var j = 0; j < spec.capacity; j++)
            palette[units[i * spec.capacity + j] - 1],
        ], capacity: spec.capacity),
      for (var i = 0; i < spec.emptyTubes; i++)
        Tube.empty(capacity: spec.capacity),
    ]);
  }

  /// Rejects boards that hand the player an already finished tube.
  static bool _isTrivial(Board board) =>
      board.tubes.any((tube) => tube.isComplete);

  /// Rough difficulty. Solution length dominates; dead ends, low branching and
  /// extra search effort add to it.
  static double difficultyScore(int colors, SolveResult result) {
    final effort = result.nodesExpanded / (result.moves.length + 1);
    return result.moves.length +
        colors * 0.5 +
        result.deadEndRatio * 20 +
        (effort > 20 ? 20 : effort) * 0.5 -
        (result.branchingFactor > 10 ? 10 : result.branchingFactor) * 0.3;
  }
}
