import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../../config/feature_flags.dart';
import '../../game/board.dart';
import '../../game/game_session.dart';
import '../../game/level.dart';
import '../../game/move.dart';
import '../../game/solver.dart';

/// Something the board view has to show.
sealed class BoardEvent {
  const BoardEvent();
}

/// Liquid moves between two tubes.
class PourEvent extends BoardEvent {
  const PourEvent({
    required this.move,
    required this.amount,
    required this.color,
    required this.hiddenInSource,
  });

  final Move move;
  final int amount;
  final int color;

  /// Hidden units left in the source after this pour.
  final int hiddenInSource;
}

/// The board changed without a pour (undo, restart, extra tube).
class ResetEvent extends BoardEvent {
  const ResetEvent();
}

class RejectEvent extends BoardEvent {
  const RejectEvent(this.tube);

  final int tube;
}

class SelectEvent extends BoardEvent {
  const SelectEvent();
}

/// Input and rules for one level. Taps change the logical board at once; the
/// view catches up with animations, so a player never waits for them.
class GameController extends ChangeNotifier {
  GameController(Level level) : _session = GameSession(level);

  GameSession _session;
  final StreamController<BoardEvent> _events = StreamController.broadcast(
    sync: true,
  );

  int? _selected;
  Move? _hint;
  int _undosLeft = GameRules.undosPerLevel;
  bool _isStuck = false;
  bool _isThinking = false;
  bool _isDisposed = false;

  /// Changes with every board change. Results of background work that started
  /// from an older revision are dropped.
  int _revision = 0;

  Stream<BoardEvent> get events => _events.stream;
  Level get level => _session.level;
  Board get board => _session.board;
  int get moves => _session.moves;
  int? get selected => _selected;
  Move? get hint => _hint;
  int get undosLeft => _undosLeft;
  bool get isWon => _session.isWon;

  /// The position is proven lost.
  bool get isStuck => _isStuck;
  bool get isThinking => _isThinking;
  bool get canUndo =>
      !isWon &&
      _session.canUndo &&
      (_undosLeft > 0 || FeatureFlags.freeBoosters);
  bool get canAddTube =>
      !isWon && _session.extraTubes < GameRules.extraTubesPerLevel;
  bool get canHint => !isWon && !_isThinking;

  int hiddenIn(int tube) => _session.hiddenIn(tube);

  void tapTube(int index) {
    if (isWon) return;
    final selected = _selected;
    if (selected == null) {
      if (board[index].isEmpty) return;
      _select(index);
    } else if (selected == index) {
      _select(null);
    } else if (board.canPour(selected, index)) {
      _pour(Move(selected, index));
    } else {
      _selected = null;
      _hint = null;
      _events.add(RejectEvent(index));
      notifyListeners();
    }
  }

  void tapBackground() {
    if (_selected != null) _select(null);
  }

  void undo() {
    if (!canUndo) return;
    if (_undosLeft == 0) _undosLeft = GameRules.undosPerLevel;
    _undosLeft--;
    _session.undo();
    _reset();
  }

  void restart() {
    _session = GameSession(level);
    _undosLeft = GameRules.undosPerLevel;
    _reset();
  }

  void addTube() {
    if (!canAddTube) return;
    _session.addTube();
    _reset();
  }

  /// Shows the next solver move. Returns false when there is none to show.
  Future<bool> requestHint() async {
    if (!canHint) return true;
    _isThinking = true;
    notifyListeners();
    final revision = _revision;
    final board = this.board;
    final result = await Isolate.run(() => _solveForHint(board));
    if (_isDisposed) return true;
    _isThinking = false;
    if (revision != _revision) {
      notifyListeners();
      return true;
    }
    if (result.moves.isEmpty) {
      notifyListeners();
      return false;
    }
    _hint = result.moves.first;
    _selected = _hint!.from;
    _events.add(const SelectEvent());
    notifyListeners();
    return true;
  }

  void _select(int? index) {
    _selected = index;
    if (index == null || index != _hint?.from) _hint = null;
    _events.add(const SelectEvent());
    notifyListeners();
  }

  void _pour(Move move) {
    final color = board[move.from].top!;
    final amount = _session.pour(move);
    _selected = null;
    _hint = null;
    _revision++;
    _events.add(
      PourEvent(
        move: move,
        amount: amount,
        color: color,
        hiddenInSource: hiddenIn(move.from),
      ),
    );
    notifyListeners();
    unawaited(_checkDeadlock());
  }

  void _reset() {
    _selected = null;
    _hint = null;
    _isStuck = false;
    _revision++;
    _events.add(const ResetEvent());
    notifyListeners();
  }

  Future<void> _checkDeadlock() async {
    if (isWon) return;
    final revision = _revision;
    final board = this.board;
    final stuck =
        hasNoUsefulMoves(board) || await Isolate.run(() => isDeadlocked(board));
    if (_isDisposed || revision != _revision || !stuck) return;
    _isStuck = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_events.close());
    super.dispose();
  }
}

SolveResult _solveForHint(Board board) => const Solver(
  maxNodes: 60000,
  maxDuration: Duration(seconds: 3),
).solve(board);
