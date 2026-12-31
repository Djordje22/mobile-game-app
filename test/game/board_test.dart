import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/game/board.dart';
import 'package:gluggle/game/move.dart';
import 'package:gluggle/game/tube.dart';

void main() {
  group('Tube', () {
    test('reports top, run and free space', () {
      final tube = Tube([1, 2, 2]);
      expect(tube.top, 2);
      expect(tube.topRun, 2);
      expect(tube.freeSpace, 1);
      expect(tube.isUniform, isFalse);
      expect(tube.isComplete, isFalse);
    });

    test('an empty tube has no top and is not uniform', () {
      const tube = Tube.empty();
      expect(tube.top, isNull);
      expect(tube.topRun, 0);
      expect(tube.isUniform, isFalse);
    });

    test('is complete only when full with one color', () {
      expect(Tube([3, 3, 3, 3]).isComplete, isTrue);
      expect(Tube([3, 3, 3]).isComplete, isFalse);
      expect(Tube([3, 3, 3, 1]).isComplete, isFalse);
    });

    test('rejects more units than fit', () {
      expect(() => Tube([1, 1, 1, 1, 1]), throwsArgumentError);
    });

    test('units cannot be modified', () {
      expect(() => Tube([1]).units.add(2), throwsUnsupportedError);
    });
  });

  group('pour rules', () {
    test('moves the whole top segment', () {
      final board = Board.of([
        [1, 2, 2],
        [3, 2],
      ]);
      expect(board.pourAmount(0, 1), 2);
      expect(
        board.pour(0, 1),
        Board.of([
          [1],
          [3, 2, 2, 2],
        ]),
      );
    });

    test('moves only as many units as fit', () {
      final board = Board.of([
        [2, 2, 2],
        [1, 1, 2],
      ]);
      expect(board.pourAmount(0, 1), 1);
      expect(
        board.pour(0, 1),
        Board.of([
          [2, 2],
          [1, 1, 2, 2],
        ]),
      );
    });

    test('pours into an empty tube', () {
      final board = Board.of([
        [1, 2],
        [],
      ]);
      expect(board.pour(0, 1).tubes[1], Tube([2]));
    });

    test('rejects illegal pours', () {
      final board = Board.of([
        [1, 2],
        [2, 1],
        [],
        [2, 2, 2, 2],
      ]);
      expect(board.canPour(0, 1), isFalse, reason: 'different colors');
      expect(board.canPour(2, 0), isFalse, reason: 'empty source');
      expect(board.canPour(0, 0), isFalse, reason: 'same tube');
      expect(board.canPour(0, 3), isFalse, reason: 'full target');
      expect(board.canPour(0, 9), isFalse, reason: 'out of range');
      expect(() => board.pour(0, 1), throwsArgumentError);
    });

    test('does not change the original board', () {
      final board = Board.of([
        [1, 2],
        [],
      ]);
      board.pour(0, 1);
      expect(board.tubes[0], Tube([1, 2]));
    });

    test('pointless pours are legal but not useful', () {
      final board = Board.of([
        [1, 1, 1, 1],
        [2, 2],
        [],
      ]);
      expect(board.canPour(0, 2), isTrue);
      expect(board.canPour(1, 2), isTrue);
      expect(board.usefulMoves, isEmpty);
    });

    test('lists legal moves', () {
      final board = Board.of([
        [1, 2],
        [2],
        [],
      ]);
      expect(board.legalMoves, [
        const Move(0, 1),
        const Move(0, 2),
        const Move(1, 0),
        const Move(1, 2),
      ]);
    });
  });

  group('win', () {
    test('needs every tube empty or complete', () {
      expect(
        Board.of([
          [1, 1, 1, 1],
          [],
          [2, 2, 2, 2],
        ]).isWon,
        isTrue,
      );
      expect(
        Board.of([
          [1, 1, 1],
          [1],
        ]).isWon,
        isFalse,
      );
    });
  });

  group('canonical form', () {
    test('ignores tube order', () {
      final a = Board.of([
        [1, 2],
        [],
        [3],
      ]);
      final b = Board.of([
        [3],
        [1, 2],
        [],
      ]);
      expect(a == b, isFalse);
      expect(a.canonicalKey, b.canonicalKey);
      expect(a.canonicalHash, b.canonicalHash);
    });

    test('keeps unit order', () {
      expect(
        Board.of([
          [1, 2],
        ]).canonicalKey,
        isNot(
          Board.of([
            [2, 1],
          ]).canonicalKey,
        ),
      );
    });
  });
}
