import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/game/difficulty_curve.dart';
import 'package:gluggle/game/generator.dart';
import 'package:gluggle/game/level.dart';
import 'package:gluggle/game/solver.dart';

List<String> _loadPack() {
  final json = jsonDecode(
    File('assets/levels/levels.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return (json['levels']! as List<Object?>).cast<String>();
}

/// Level numbers in this slice that are not solvable or not well formed.
List<int> _badLevels(List<String> pack, int start, int step) {
  const solver = Solver(maxNodes: 200000);
  final bad = <int>[];
  for (var i = start; i < pack.length; i += step) {
    final level = Level.decode(pack[i], number: i + 1);
    final counts = <int, int>{};
    for (final tube in level.board.tubes) {
      for (final color in tube.units) {
        counts[color] = (counts[color] ?? 0) + 1;
      }
    }
    final capacity = level.board.tubes.first.capacity;
    final result = solver.solve(level.board);
    var board = level.board;
    for (final move in result.moves) {
      board = board.pour(move.from, move.to);
    }
    final ok =
        result.isSolved &&
        board.isWon &&
        counts.values.every((count) => count == capacity) &&
        counts.length == DifficultyCurve.specFor(i + 1).colors;
    if (!ok) bad.add(i + 1);
  }
  return bad;
}

void main() {
  final pack = _loadPack();

  test('has at least 1,500 levels', () {
    expect(pack.length, greaterThanOrEqualTo(1500));
  });

  test('every shipped level is well formed and solvable', () async {
    const workers = 4;
    final bad = await Future.wait([
      for (var w = 0; w < workers; w++)
        Isolate.run(() => _badLevels(pack, w, workers)),
    ]);
    expect(bad.expand((part) => part), isEmpty);
  });

  test('no two levels are identical', () {
    expect(pack.toSet().length, pack.length);
  });

  test('the pack matches the generator', () {
    const generator = LevelGenerator();
    for (final number in [1, 2, 17, 50, 230, 700, 1500]) {
      expect(generator.forLevelNumber(number).encode(), pack[number - 1]);
    }
  });

  test('difficulty rises on average', () {
    // Compare average solution length over wide level ranges.
    double average(int from, int to) {
      var sum = 0;
      for (var n = from; n <= to; n++) {
        sum += Level.decode(pack[n - 1], number: n).par;
      }
      return sum / (to - from + 1);
    }

    final averages = [
      average(1, 10),
      average(11, 35),
      average(36, 85),
      average(86, 200),
      average(201, 500),
      average(501, 1500),
    ];
    for (var i = 1; i < averages.length; i++) {
      expect(averages[i], greaterThan(averages[i - 1]), reason: '$averages');
    }
  });
}
