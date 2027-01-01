import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/game/board.dart';
import 'package:gluggle/game/game_session.dart';
import 'package:gluggle/game/level.dart';
import 'package:gluggle/game/move.dart';

Level _level(List<List<int>> tubes, {bool hidden = false, int par = 5}) =>
    Level(number: 1, board: Board.of(tubes), par: par, hasHiddenLayers: hidden);

void main() {
  test('pour, undo and move count', () {
    final session = GameSession(
      _level([
        [1, 2],
        [2, 1],
        [],
      ]),
    );
    final start = session.board;
    expect(session.canUndo, isFalse);
    expect(session.undo(), isFalse);
    expect(session.pour(const Move(0, 1)), 0);
    expect(session.moves, 0);
    expect(session.pour(const Move(0, 2)), 1);
    expect(session.pour(const Move(1, 0)), 1);
    expect(session.moves, 2);
    expect(session.undo(), isTrue);
    expect(session.undo(), isTrue);
    expect(session.board, start);
    expect(session.moves, 0);
  });

  test('undo history is unbounded', () {
    final session = GameSession(
      _level([
        [1],
        [],
      ]),
    );
    for (var i = 0; i < 500; i++) {
      session.pour(i.isEven ? const Move(0, 1) : const Move(1, 0));
    }
    var steps = 0;
    while (session.undo()) {
      steps++;
    }
    expect(steps, 500);
  });

  test('an added tube survives undo', () {
    final session = GameSession(
      _level([
        [1, 2],
        [],
      ]),
    );
    session.pour(const Move(0, 1));
    session.addTube();
    expect(session.board.length, 3);
    expect(session.undo(), isTrue);
    expect(session.board.length, 3);
    expect(session.extraTubes, 1);
    expect(session.hiddenIn(2), 0);
  });

  test('recorded steps bring back the same position', () {
    final random = math.Random(7);
    for (var round = 0; round < 40; round++) {
      final level = _level([
        [1, 2, 3, 4],
        [4, 3, 2, 1],
        [2, 1, 4, 3],
        [3, 4, 1, 2],
        [],
        [],
      ], hidden: true);
      final session = GameSession(level);
      for (var i = 0; i < 60; i++) {
        switch (random.nextInt(12)) {
          case 0 || 1:
            session.undo();
          case 2 when session.extraTubes == 0:
            session.addTube();
          default:
            final tubes = session.board.length;
            session.pour(Move(random.nextInt(tubes), random.nextInt(tubes)));
        }
      }
      final copy = GameSession.replay(level, session.steps)!;
      expect(copy.steps, session.steps);
      expect(copy.extraTubes, session.extraTubes);
      do {
        expect(copy.board, session.board);
        expect(copy.moves, session.moves);
        for (var tube = 0; tube < copy.board.length; tube++) {
          expect(copy.hiddenIn(tube), session.hiddenIn(tube));
        }
      } while (session.undo() && copy.undo());
      expect(copy.canUndo, isFalse);
    }
  });

  test('steps that do not fit the level are refused', () {
    final level = _level([
      [1, 2],
      [2, 1],
      [],
    ]);
    expect(GameSession.replay(level, ''), isNotNull);
    expect(GameSession.replay(level, '02'), isNotNull);
    for (final steps in ['01', '0', '09', '<', '02<<', '0?', '-1', '0+']) {
      expect(GameSession.replay(level, steps), isNull, reason: steps);
    }
  });

  test('hidden layers reveal when exposed and stay revealed', () {
    final session = GameSession(
      _level([
        [1, 2, 2, 3],
        [],
      ], hidden: true),
    );
    expect(session.hiddenIn(0), 3);
    session.pour(const Move(0, 1));
    expect(session.hiddenIn(0), 1);
    session.undo();
    expect(session.hiddenIn(0), 1);
  });

  group('deadlock', () {
    test('no useful moves is a deadlock', () {
      final board = Board.of([
        [1, 2, 1, 2],
        [2, 1, 2, 1],
      ]);
      expect(hasNoUsefulMoves(board), isTrue);
      expect(isDeadlocked(board), isTrue);
    });

    test('finished tubes do not count as moves', () {
      final board = Board.of([
        [1, 2, 1, 2],
        [2, 1, 2, 1],
        [3, 3, 3, 3],
      ]);
      expect(isDeadlocked(board), isTrue);
    });

    test('a lost position with moves left is found by the solver', () {
      final board = Board.of([
        [1, 2, 2, 3],
        [1, 1, 3, 1],
        [3, 2, 2, 3],
        [4, 4],
        [4, 4],
      ]);
      expect(hasNoUsefulMoves(board), isFalse);
      expect(isDeadlocked(board), isTrue);
    });

    test('a winnable or won board is not a deadlock', () {
      expect(
        isDeadlocked(
          Board.of([
            [1, 1, 1],
            [1],
          ]),
        ),
        isFalse,
      );
      expect(
        isDeadlocked(
          Board.of([
            [1, 1, 1, 1],
            [],
          ]),
        ),
        isFalse,
      );
    });
  });

  test('stars follow par', () {
    final level = _level([
      [1],
    ], par: 10);
    expect(level.starsFor(10), 3);
    expect(level.starsFor(12), 3);
    expect(level.starsFor(13), 2);
    expect(level.starsFor(18), 1);
  });
}
