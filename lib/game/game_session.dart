import 'dart:math' as math;

import 'board.dart';
import 'level.dart';
import 'move.dart';
import 'solver.dart';

/// Quick, synchronous part of deadlock detection.
bool hasNoUsefulMoves(Board board) => !board.isWon && board.usefulMoves.isEmpty;

/// Full deadlock check. Runs the solver, so call it off the UI isolate.
///
/// Returns true only when the position is proven lost. A search that runs out
/// of budget counts as "not stuck".
bool isDeadlocked(Board board, {int maxNodes = 15000}) {
  if (board.isWon) return false;
  if (hasNoUsefulMoves(board)) return true;
  final solver = Solver(
    maxNodes: maxNodes,
    maxDuration: const Duration(milliseconds: 1500),
  );
  return solver.solve(board).status == SolveStatus.unsolvable;
}

/// One attempt at a level: current board, undo history and hidden layers.
class GameSession {
  GameSession(this.level)
    : _board = level.board,
      _hidden = _initialHidden(level);

  final Level level;
  final List<Board> _history = [];
  final List<int> _hidden;
  Board _board;
  int _moves = 0;
  int _extraTubes = 0;

  Board get board => _board;

  /// Pours made so far. Undo takes one back.
  int get moves => _moves;
  int get extraTubes => _extraTubes;
  bool get canUndo => _history.isNotEmpty;
  bool get isWon => _board.isWon;

  /// Number of units at the bottom of [tube] still shown as "?".
  int hiddenIn(int tube) => _hidden[tube];

  /// Applies the pour and returns the number of units moved, or 0 if illegal.
  int pour(Move move) {
    final amount = _board.pourAmount(move.from, move.to);
    if (amount == 0) return 0;
    _history.add(_board);
    _board = _board.pour(move.from, move.to);
    _moves++;
    _reveal();
    return amount;
  }

  /// Steps back one pour. Units that were revealed stay revealed.
  bool undo() {
    if (_history.isEmpty) return false;
    _board = _history.removeLast();
    _moves--;
    return true;
  }

  /// Adds an empty tube to the board and to the history, so undo keeps it.
  void addTube() {
    _board = _board.withExtraTube();
    for (var i = 0; i < _history.length; i++) {
      _history[i] = _history[i].withExtraTube();
    }
    _hidden.add(0);
    _extraTubes++;
  }

  void _reveal() {
    for (var i = 0; i < _board.length; i++) {
      final tube = _board[i];
      _hidden[i] = math.min(_hidden[i], tube.length - tube.topRun);
    }
  }

  static List<int> _initialHidden(Level level) => [
    for (final tube in level.board.tubes)
      level.hasHiddenLayers ? tube.length - tube.topRun : 0,
  ];
}
