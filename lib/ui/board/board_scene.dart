import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../../game/move.dart';
import 'board_layout.dart';
import 'game_controller.dart';
import 'tube_physics.dart';

/// Color id drawn for units the player has not uncovered yet.
const int hiddenColor = 0;

/// What one tube currently looks like. It may lag behind the logical board
/// while pours are still being animated.
class VisualTube {
  VisualTube(List<int> units, this.hidden) : units = [...units];

  List<int> units;
  int hidden;

  /// 0 at rest, 1 when picked up.
  double lift = 0;

  /// Seconds left in the "no" shake.
  double shake = 0;

  /// 0 without a cork, 1 when it is fully in place.
  double cork = 0;

  /// Seconds since the tube was completed, or null.
  double? glow;

  int colorAt(int index) => index < hidden ? hiddenColor : units[index];

  bool isComplete(int capacity) =>
      units.length == capacity && units.every((unit) => unit == units.first);
}

/// A tube flying over another one and emptying into it.
class Pour {
  Pour(this.event, {required this.direction, required this.startLift});

  final PourEvent event;

  /// How far the tube was picked up when it took off.
  final double startLift;

  /// 1 when the tube tilts to the right, -1 when it tilts to the left.
  final int direction;

  double time = 0;
  bool started = false;
  bool landed = false;

  Move get move => event.move;
  double get pourSeconds => 0.17 + 0.085 * event.amount;
  double get endOfPour => moveSeconds + pourSeconds;
  double get total => endOfPour + returnSeconds;

  static const double moveSeconds = 0.21;
  static const double returnSeconds = 0.2;

  double get approach => (time / moveSeconds).clamp(0.0, 1.0);
  double get pouring => ((time - moveSeconds) / pourSeconds).clamp(0.0, 1.0);
  double get retreat => ((time - endOfPour) / returnSeconds).clamp(0.0, 1.0);

  /// Units that have left the source.
  double get drained =>
      event.amount *
      Curves.easeInOutSine.transform((pouring / 0.9).clamp(0, 1));

  /// Units that have arrived in the target.
  double get filled =>
      event.amount *
      Curves.easeInOutSine.transform(((pouring - 0.1) / 0.9).clamp(0, 1));
}

/// Position and tilt of a flying tube. [pivot] is its pouring lip corner.
class FlightPose {
  const FlightPose(this.pivot, this.angle);

  final Offset pivot;
  final double angle;
}

class Droplet {
  Droplet(this.position, this.velocity, this.radius, this.color);

  Offset position;
  Offset velocity;
  final double radius;
  final int color;
  double age = 0;

  static const double lifetime = 0.75;
}

/// Animation state of the whole board, advanced by [tick].
class BoardScene {
  BoardScene(this.controller) {
    sync();
  }

  final GameController controller;

  /// Called when liquid starts to flow, with the number of units.
  void Function(int units)? onPourStart;
  void Function()? onTubeComplete;

  late List<VisualTube> tubes;
  final List<Pour> active = [];
  final List<PourEvent> _waiting = [];
  final List<Droplet> droplets = [];
  final math.Random _random = math.Random();

  /// Free-running clock for looping effects.
  double clock = 0;

  /// True when every pour has been shown.
  bool get isSettled => active.isEmpty && _waiting.isEmpty;

  bool get isAnimating =>
      !isSettled ||
      droplets.isNotEmpty ||
      controller.pointedTube != null ||
      tubes.indexed.any((entry) {
        final (index, tube) = entry;
        return tube.lift != _liftTarget(index) ||
            tube.shake > 0 ||
            tube.glow != null ||
            tube.cork != _corkTarget(tube);
      });

  /// Drops all animations and shows the logical board as it is.
  void sync() {
    active.clear();
    _waiting.clear();
    droplets.clear();
    final board = controller.board;
    tubes = [
      for (var i = 0; i < board.length; i++)
        VisualTube(board[i].units, controller.hiddenIn(i)),
    ];
    for (final tube in tubes) {
      tube.cork = _corkTarget(tube);
    }
  }

  void enqueue(PourEvent event) => _waiting.add(event);

  void reject(int index) => tubes[index].shake = shakeSeconds;

  static const double shakeSeconds = 0.32;
  static const double glowSeconds = 0.7;

  void tick(double dt, BoardLayout layout) {
    clock += dt;
    _startPours(layout);
    for (final pour in [...active]) {
      _advance(pour, dt, layout);
    }
    _startPours(layout);

    for (var i = 0; i < tubes.length; i++) {
      final tube = tubes[i];
      tube.lift = _approach(tube.lift, _liftTarget(i), dt * 9);
      tube.shake = math.max(0, tube.shake - dt);
      tube.cork = _approach(tube.cork, _corkTarget(tube), dt * 3.6);
      if (tube.glow case final glow?) {
        tube.glow = glow + dt > glowSeconds ? null : glow + dt;
      }
    }
    for (final drop in droplets) {
      drop.age += dt;
      drop.velocity += Offset(0, layout.tubeWidth * 22 * dt);
      drop.position += drop.velocity * dt;
    }
    droplets.removeWhere((drop) => drop.age > Droplet.lifetime);
  }

  /// Starts waiting pours in order. A pour that shares a tube with an earlier
  /// unfinished one has to wait, and so does anything that depends on it.
  void _startPours(BoardLayout layout) {
    final busy = <int>{
      for (final pour in active) ...[
        pour.move.from,
        if (!pour.landed) pour.move.to,
      ],
    };
    for (final event in [..._waiting]) {
      final move = event.move;
      if (!busy.contains(move.from) && !busy.contains(move.to)) {
        _waiting.remove(event);
        active.add(
          Pour(
            event,
            direction: _pourDirection(move, layout),
            startLift: tubes[move.from].lift,
          ),
        );
      }
      busy
        ..add(move.from)
        ..add(move.to);
    }
  }

  void _advance(Pour pour, double dt, BoardLayout layout) {
    pour.time += dt;
    if (!pour.started && pour.time >= Pour.moveSeconds) {
      pour.started = true;
      onPourStart?.call(pour.event.amount);
    }
    if (!pour.landed && pour.time >= pour.endOfPour) {
      pour.landed = true;
      final source = tubes[pour.move.from];
      final target = tubes[pour.move.to];
      source.units.length -= pour.event.amount;
      source.hidden = pour.event.hiddenInSource;
      target.units.addAll(List.filled(pour.event.amount, pour.event.color));
      if (target.isComplete(layout.capacity)) {
        target.glow = 0;
        _burst(pour.move.to, pour.event.color, layout);
        onTubeComplete?.call();
      }
    }
    if (pour.time >= pour.total) {
      active.remove(pour);
      tubes[pour.move.from].lift = 0;
    }
  }

  void _burst(int index, int color, BoardLayout layout) {
    final width = layout.tubeWidth;
    final mouth = layout.homes[index] + Offset(width / 2, width * 0.1);
    for (var i = 0; i < 16; i++) {
      final angle = -math.pi / 2 + (_random.nextDouble() - 0.5) * 1.9;
      final speed = width * (5 + _random.nextDouble() * 5);
      droplets.add(
        Droplet(
          mouth + Offset((_random.nextDouble() - 0.5) * width * 0.6, 0),
          Offset(math.cos(angle), math.sin(angle)) * speed,
          width * (0.05 + _random.nextDouble() * 0.07),
          color,
        ),
      );
    }
  }

  double _liftTarget(int index) => controller.selected == index ? 1 : 0;

  double _corkTarget(VisualTube tube) =>
      controller.board.tubes.first.capacity == tube.units.length &&
          tube.isComplete(tube.units.length) &&
          !active.any((pour) => identical(tubes[pour.move.from], tube))
      ? 1
      : 0;

  static double _approach(double value, double target, double step) =>
      value < target
      ? math.min(target, value + step)
      : math.max(target, value - step);

  /// Tilt away from the screen edge: the tube's body needs room beside the
  /// target. The natural side is the one the source already stands on.
  int _pourDirection(Move move, BoardLayout layout) {
    final sourceX = layout.homes[move.from].dx;
    final targetX = layout.homes[move.to].dx;
    final xs = layout.homes.map((home) => home.dx);
    final spaceLeft = targetX - xs.reduce(math.min);
    final spaceRight = xs.reduce(math.max) - targetX;
    final needed = layout.tubeHeight * 0.6;
    if (sourceX < targetX && spaceLeft >= needed) return 1;
    if (sourceX > targetX && spaceRight >= needed) return -1;
    return spaceLeft >= spaceRight ? 1 : -1;
  }

  /// Liquid standing in a flying source tube, in units.
  double sourceLevel(Pour pour) =>
      tubes[pour.move.from].units.length - (pour.landed ? 0 : pour.drained);

  FlightPose poseOf(Pour pour, BoardLayout layout) {
    final width = layout.tubeWidth;
    final direction = pour.direction;
    final home = layout.homes[pour.move.from];
    final rest =
        home +
        Offset(direction > 0 ? width : 0, -width * liftFactor * pour.startLift);

    final before = pour.landed
        ? sourceLevel(pour) + pour.event.amount
        : tubes[pour.move.from].units.length.toDouble();
    double angleAt(double units) => TubePhysics.pourAngle(
      level: units * layout.unitHeight,
      width: width,
      height: layout.tubeHeight,
    );
    Offset pivotAt(double angle) {
      final target = layout.homes[pour.move.to];
      // Keep the tilted wall clear of the target's rim.
      final clearance = math.min(
        width * 0.95,
        width * (0.62 / math.tan(angle) + 0.16),
      );
      return target + Offset(width / 2 - direction * width * 0.07, -clearance);
    }

    if (pour.retreat > 0) {
      final t = Curves.easeInOut.transform(pour.retreat);
      final angle = angleAt(before - pour.event.amount);
      final back = home + Offset(direction > 0 ? width : 0, 0);
      return FlightPose(
        Offset.lerp(pivotAt(angle), back, t)!,
        angle * (1 - Curves.easeOut.transform(pour.retreat)),
      );
    }
    if (pour.pouring > 0) {
      final angle = angleAt(before - pour.drained);
      return FlightPose(pivotAt(angle), angle);
    }
    final angle = angleAt(before);
    return FlightPose(
      Offset.lerp(
        rest,
        pivotAt(angle),
        Curves.easeInOut.transform(pour.approach),
      )!,
      angle * Curves.easeInQuad.transform(pour.approach),
    );
  }

  /// How far a picked-up tube rises, relative to its width.
  static const double liftFactor = 0.42;
}
