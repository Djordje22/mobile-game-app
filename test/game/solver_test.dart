import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/game/board.dart';
import 'package:gluggle/game/difficulty_curve.dart';
import 'package:gluggle/game/generator.dart';
import 'package:gluggle/game/level.dart';
import 'package:gluggle/game/rng.dart';
import 'package:gluggle/game/solver.dart';

Board _play(Board board, SolveResult result) =>
    result.moves.fold(board, (b, move) => b.pour(move.from, move.to));

/// Plain exhaustive search, used to cross-check the real solver.
bool _bruteForceSolvable(Board start) {
  final seen = <String>{start.canonicalKey};
  final stack = [start];
  while (stack.isNotEmpty) {
    final board = stack.removeLast();
    if (board.isWon) return true;
    for (final move in board.legalMoves) {
      final next = board.pour(move.from, move.to);
      if (seen.add(next.canonicalKey)) stack.add(next);
    }
  }
  return false;
}

void main() {
  const solver = Solver();

  test('a won board needs no moves', () {
    final result = solver.solve(
      Board.of([
        [1, 1, 1, 1],
        [],
      ]),
    );
    expect(result.isSolved, isTrue);
    expect(result.moves, isEmpty);
  });

  test('solves a one-move board', () {
    final result = solver.solve(
      Board.of([
        [1, 1, 1],
        [1],
      ]),
    );
    expect(result.moves, hasLength(1));
  });

  test('pours between two identical tubes', () {
    final board = Board.of([
      [1, 1],
      [1, 1],
    ]);
    final result = solver.solve(board);
    expect(result.isSolved, isTrue);
    expect(_play(board, result).isWon, isTrue);
  });

  test('reports an unsolvable board', () {
    final result = solver.solve(
      Board.of([
        [1, 2, 1, 2],
        [2, 1, 2, 1],
      ]),
    );
    expect(result.status, SolveStatus.unsolvable);
  });

  test('reports unknown when the budget runs out', () {
    final board = LevelGenerator.randomBoard(
      const LevelSpec(colors: 12, kind: LevelKind.normal, rank: 0),
      SeededRng(5),
    );
    expect(const Solver(maxNodes: 2).solve(board).status, SolveStatus.unknown);
  });

  test('supports larger tubes', () {
    final board = Board.of([
      [1, 2, 1, 2, 1, 2],
      [2, 1, 2, 1, 2, 1],
      [],
      [],
    ], capacity: 6);
    final result = solver.solve(board);
    expect(result.isSolved, isTrue);
    expect(_play(board, result).isWon, isTrue);
  });

  test('agrees with brute force on small boards', () {
    var solvable = 0;
    var unsolvable = 0;
    for (var seed = 0; seed < 150; seed++) {
      final board = LevelGenerator.randomBoard(
        LevelSpec(
          colors: 3 + seed % 2,
          emptyTubes: 1,
          kind: LevelKind.normal,
          rank: 0,
        ),
        SeededRng(seed),
      );
      final expected = _bruteForceSolvable(board);
      final result = solver.solve(board);
      expect(result.status, isNot(SolveStatus.unknown));
      expect(result.isSolved, expected, reason: 'seed $seed: $board');
      if (expected) {
        solvable++;
        expect(_play(board, result).isWon, isTrue);
      } else {
        unsolvable++;
      }
    }
    // Both outcomes must really be covered.
    expect(solvable, greaterThan(10));
    expect(unsolvable, greaterThan(10));
  });
}
