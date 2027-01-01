import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../../config/economy.dart';
import '../../game/board.dart';
import '../../game/game_session.dart';
import '../../game/level.dart';
import '../../game/move.dart';
import '../../game/saved_game.dart';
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

enum HintResult {
  shown,
  noSolution,

  /// Nothing happened, for example because the board changed meanwhile.
  ignored,
}

/// Input and rules for one level. Taps change the logical board at once; the
/// view catches up with animations, so a player never waits for them.
class GameController extends ChangeNotifier {
  /// Continues [saved] if it belongs to [level].
  GameController(Level level, {this.isGuided = false, SavedGame? saved})
    : _session = GameSession(level) {
    if (saved != null && saved.isFor(level)) {
      final session = GameSession.replay(level, saved.steps);
      if (session != null && !session.isWon) {
        _session = session;
        _undosLeft = saved.undosLeft;
        unawaited(_checkDeadlock());
      }
    }
    _updateGuide();
  }

  /// Points at the next solver move all the time, for the tutorial.
  final bool isGuided;

  GameSession _session;
  final StreamController<BoardEvent> _events = StreamController.broadcast(
    sync: true,
  );

  int? _selected;
  Move? _hint;
  Move? _guide;
  int _undosLeft = Economy.undosPerLevel;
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

  /// What the player did so far, see [GameSession.steps].
  String get steps => _session.steps;
  bool get isWon => _session.isWon;

  /// The position is proven lost.
  bool get isStuck => _isStuck;
  bool get isThinking => _isThinking;

  /// There is a move to take back. It may still need a refill first.
  bool get canUndo => !isWon && _session.canUndo;
  bool get canAddTube =>
      !isWon && _session.extraTubes < Economy.extraTubesPerLevel;
  bool get canHint => !isWon && !_isThinking;

  /// Tube the pointer should show right now, or null.
  int? get pointedTube {
    if (_hint case final hint?) return hint.to;
    final guide = _guide;
    if (guide == null) return null;
    if (_selected == null) return guide.from;
    return _selected == guide.from ? guide.to : null;
  }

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
    if (!canUndo || _undosLeft == 0) return;
    _undosLeft--;
    _session.undo();
    _reset();
  }

  void refillUndos() {
    _undosLeft = Economy.undosPerLevel;
    notifyListeners();
  }

  void restart() {
    _session = GameSession(level);
    _undosLeft = Economy.undosPerLevel;
    _reset();
  }

  void addTube() {
    if (!canAddTube) return;
    _session.addTube();
    _reset();
  }

  /// Shows the next solver move.
  Future<HintResult> requestHint() async {
    if (!canHint) return HintResult.ignored;
    _isThinking = true;
    notifyListeners();
    final revision = _revision;
    final board = this.board;
    final result = await Isolate.run(() => _solveForHint(board));
    if (_isDisposed) return HintResult.ignored;
    _isThinking = false;
    if (revision != _revision) {
      notifyListeners();
      return HintResult.ignored;
    }
    if (result.moves.isEmpty) {
      notifyListeners();
      return HintResult.noSolution;
    }
    _hint = result.moves.first;
    _selected = _hint!.from;
    _events.add(const SelectEvent());
    notifyListeners();
    return HintResult.shown;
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
    _updateGuide();
    notifyListeners();
    unawaited(_checkDeadlock());
  }

  void _reset() {
    _selected = null;
    _hint = null;
    _isStuck = false;
    _revision++;
    _updateGuide();
    _events.add(const ResetEvent());
    notifyListeners();
  }

  /// Tutorial boards are tiny, so this is fast enough for the UI isolate.
  void _updateGuide() {
    if (!isGuided) return;
    final moves = const Solver(maxNodes: 2000).solve(board).moves;
    _guide = moves.isEmpty ? null : moves.first;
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
