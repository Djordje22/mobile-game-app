import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/skins.dart';
import 'board_layout.dart';
import 'board_painter.dart';
import 'board_scene.dart';
import 'game_controller.dart';

/// Draws the board, animates it and turns taps into controller calls.
class BoardView extends StatefulWidget {
  const BoardView({
    required this.controller,
    required this.style,
    this.showSymbols = false,
    this.interactive = true,
    this.onPourStart,
    this.onTubeComplete,
    this.onSettled,
    this.onTap,
    super.key,
  });

  final GameController controller;
  final TubeStyle style;
  final bool showSymbols;
  final bool interactive;
  final void Function(int units)? onPourStart;
  final VoidCallback? onTubeComplete;

  /// Called when the last queued pour has finished.
  final VoidCallback? onSettled;

  /// Called for every tap that hit a tube.
  final VoidCallback? onTap;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final _FrameNotifier _frame = _FrameNotifier();
  late BoardScene _scene;
  late StreamSubscription<BoardEvent> _events;
  BoardLayout? _layout;
  Duration _lastTick = Duration.zero;
  bool _wasSettled = true;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(BoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      unawaited(_events.cancel());
      _attach();
    }
  }

  @override
  void dispose() {
    unawaited(_events.cancel());
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _attach() {
    _scene = BoardScene(widget.controller)
      ..onPourStart = ((units) => widget.onPourStart?.call(units))
      ..onTubeComplete = (() => widget.onTubeComplete?.call());
    _events = widget.controller.events.listen(_onEvent);
    _wasSettled = true;
    // The tutorial pointer moves from the very first frame.
    if (_scene.isAnimating) _wake();
  }

  void _onEvent(BoardEvent event) {
    switch (event) {
      case PourEvent():
        _scene.enqueue(event);
        _wasSettled = false;
      case ResetEvent():
        // The tube count may have changed, so the layout has to follow.
        setState(_scene.sync);
        _wasSettled = true;
      case RejectEvent(:final tube):
        _scene.reject(tube);
      case SelectEvent():
        break;
    }
    _wake();
  }

  void _wake() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    unawaited(_ticker.start());
  }

  void _onTick(Duration elapsed) {
    final layout = _layout;
    if (layout == null) return;
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    // After a dropped frame, continue smoothly instead of jumping ahead.
    _scene.tick(dt.clamp(0.0, 1 / 20), layout);
    _frame.tick();
    if (!_wasSettled && _scene.isSettled) {
      _wasSettled = true;
      widget.onSettled?.call();
    }
    if (!_scene.isAnimating) _ticker.stop();
  }

  void _onTapDown(TapDownDetails details) {
    final index = _layout?.hitTest(details.localPosition);
    if (index == null) {
      widget.controller.tapBackground();
    } else {
      widget.onTap?.call();
      widget.controller.tapTube(index);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final board = widget.controller.board;
      final layout = BoardLayout.compute(
        size: constraints.biggest,
        tubeCount: board.length,
        capacity: board.tubes.first.capacity,
        maxTubeWidth: constraints.biggest.shortestSide > 600 ? 104 : 74,
      );
      _layout = layout;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.interactive ? _onTapDown : null,
        child: RepaintBoundary(
          child: CustomPaint(
            size: constraints.biggest,
            painter: BoardPainter(
              scene: _scene,
              layout: layout,
              showSymbols: widget.showSymbols,
              style: widget.style,
              repaint: _frame,
            ),
          ),
        ),
      );
    },
  );
}

class _FrameNotifier extends ChangeNotifier {
  void tick() => notifyListeners();
}
