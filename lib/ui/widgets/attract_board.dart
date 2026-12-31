import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../game/board.dart';
import '../../game/level.dart';
import '../../game/move.dart';
import '../../game/solver.dart';
import '../../state/app_state.dart';
import '../board/board_view.dart';
import '../board/game_controller.dart';

/// A small board on the home screen that keeps solving itself.
class AttractBoard extends StatefulWidget {
  const AttractBoard({super.key});

  @override
  State<AttractBoard> createState() => _AttractBoardState();
}

class _AttractBoardState extends State<AttractBoard> {
  static final Level _level = Level(
    number: 0,
    par: 1,
    board: Board.of([
      [8, 7, 5, 8],
      [7, 5, 8, 7],
      [5, 8, 7, 5],
      [],
      [],
    ]),
  );
  static final List<Move> _solution = const Solver().solve(_level.board).moves;

  final GameController _controller = GameController(_level);
  Timer? _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _schedule(const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _schedule(Duration delay) => _timer = Timer(delay, _advance);

  void _advance() {
    // Stay still while another screen covers this one.
    if (!TickerMode.valuesOf(context).enabled) {
      _schedule(const Duration(milliseconds: 700));
      return;
    }
    if (_step == _solution.length) {
      _step = 0;
      _controller.restart();
      _schedule(const Duration(milliseconds: 1100));
      return;
    }
    final move = _solution[_step];
    if (_controller.selected == null) {
      _controller.tapTube(move.from);
      _schedule(const Duration(milliseconds: 320));
    } else {
      _controller.tapTube(move.to);
      _step++;
      _schedule(
        Duration(milliseconds: _step == _solution.length ? 2600 : 1150),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ExcludeSemantics(
      child: BoardView(
        controller: _controller,
        style: app.tubeStyle,
        showSymbols: app.save.colorblind,
        interactive: false,
      ),
    );
  }
}
