import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/game/board.dart';
import 'package:gluggle/game/level.dart';
import 'package:gluggle/game/move.dart';
import 'package:gluggle/ui/board/board_layout.dart';
import 'package:gluggle/ui/board/board_scene.dart';
import 'package:gluggle/ui/board/game_controller.dart';
import 'package:gluggle/ui/board/tube_physics.dart';

Level _level(List<List<int>> tubes) =>
    Level(number: 9, board: Board.of(tubes), par: 5);

void main() {
  group('TubePhysics', () {
    const width = 1.0;
    const height = 3.7;

    /// Area under the surface line, integrated numerically.
    double volume(double lipSide, double farSide) {
      const steps = 20000;
      var sum = 0.0;
      for (var i = 0; i < steps; i++) {
        final x = (i + 0.5) / steps;
        sum += math.max(0, farSide + (lipSide - farSide) * x) / steps;
      }
      return sum * width;
    }

    test('tilting keeps the volume', () {
      for (final level in [0.4, 0.82, 1.64, 2.46, 3.28]) {
        for (final degrees in [0, 10, 30, 50, 70, 80]) {
          final surface = TubePhysics.surface(
            level: level,
            angle: degrees * math.pi / 180,
            width: width,
          );
          expect(
            volume(surface.lipSide, surface.farSide),
            closeTo(level, 0.01),
            reason: 'level $level at $degrees degrees',
          );
        }
      }
    });

    test('the pour angle brings the liquid exactly to the lip', () {
      for (final level in [0.6, 1.0, 1.64, 2.46, 3.28]) {
        final angle = TubePhysics.pourAngle(
          level: level,
          width: width,
          height: height,
        );
        final surface = TubePhysics.surface(
          level: level,
          angle: angle,
          width: width,
        );
        expect(surface.lipSide, closeTo(height, 0.01), reason: '$level');
      }
    });

    test('an emptier tube tilts further', () {
      double angle(double level) =>
          TubePhysics.pourAngle(level: level, width: width, height: height);
      expect(angle(1), greaterThan(angle(2)));
      expect(angle(2), greaterThan(angle(3)));
      expect(angle(0), TubePhysics.maxTilt);
    });
  });

  group('BoardLayout', () {
    test('every tube fits, for all counts and screen shapes', () {
      for (final size in const [
        Size(320, 420),
        Size(360, 560),
        Size(412, 700),
        Size(800, 1000),
        Size(900, 500),
      ]) {
        for (var count = 2; count <= 17; count++) {
          final layout = BoardLayout.compute(
            size: size,
            tubeCount: count,
            capacity: 4,
          );
          expect(layout.homes, hasLength(count));
          for (final home in layout.homes) {
            expect(home.dx, greaterThanOrEqualTo(0));
            expect(home.dy, greaterThanOrEqualTo(0));
            expect(home.dx + layout.tubeWidth, lessThanOrEqualTo(size.width));
            expect(home.dy + layout.tubeHeight, lessThanOrEqualTo(size.height));
          }
        }
      }
    });

    test('a full late-game board stays easy to tap on a small phone', () {
      final layout = BoardLayout.compute(
        size: const Size(360, 520),
        tubeCount: 17,
        capacity: 4,
      );
      expect(layout.tubeWidth, greaterThan(34));
    });

    test('hit testing finds the tube under the finger', () {
      final layout = BoardLayout.compute(
        size: const Size(360, 560),
        tubeCount: 11,
        capacity: 4,
      );
      for (var i = 0; i < layout.homes.length; i++) {
        final center =
            layout.homes[i] +
            Offset(layout.tubeWidth / 2, layout.tubeHeight / 2);
        expect(layout.hitTest(center), i);
      }
      expect(layout.hitTest(const Offset(-50, -50)), isNull);
    });
  });

  group('GameController', () {
    test('select, deselect, pour and reject', () {
      final controller = GameController(
        _level([
          [1, 2],
          [2, 1],
          [],
        ]),
      );
      addTearDown(controller.dispose);
      final events = <BoardEvent>[];
      controller.events.listen(events.add);

      controller.tapTube(2);
      expect(controller.selected, isNull, reason: 'an empty tube');
      controller.tapTube(0);
      expect(controller.selected, 0);
      controller.tapTube(0);
      expect(controller.selected, isNull);

      controller
        ..tapTube(0)
        ..tapTube(1);
      expect(events.last, isA<RejectEvent>());
      expect(controller.selected, isNull);
      expect(controller.moves, 0);

      controller
        ..tapTube(0)
        ..tapTube(2);
      expect(events.last, isA<PourEvent>());
      expect(controller.moves, 1);
    });

    test('adds one tube per level and restart gives it back', () {
      final controller = GameController(
        _level([
          [1, 2],
          [2, 1],
          [],
        ]),
      );
      addTearDown(controller.dispose);
      controller.addTube();
      expect(controller.board.length, 4);
      expect(controller.canAddTube, isFalse);
      controller.addTube();
      expect(controller.board.length, 4);
      controller.restart();
      expect(controller.board.length, 3);
      expect(controller.canAddTube, isTrue);
    });

    test('a hint picks up the right tube', () async {
      final controller = GameController(
        _level([
          [1, 1, 1],
          [1],
        ]),
      );
      addTearDown(controller.dispose);
      expect(await controller.requestHint(), HintResult.shown);
      expect(controller.pointedTube, controller.hint!.to);
      final hint = controller.hint!;
      expect(controller.selected, hint.from);
      controller.tapTube(hint.to);
      expect(controller.isWon, isTrue);
      expect(controller.hint, isNull);
    });

    test('the tutorial pointer leads all the way to a win', () {
      final controller = GameController(
        _level([
          [8, 8, 1, 1],
          [1, 1, 8, 8],
          [],
        ]),
        isGuided: true,
      );
      addTearDown(controller.dispose);
      for (var i = 0; i < 20 && !controller.isWon; i++) {
        controller.tapTube(controller.pointedTube!);
      }
      expect(controller.isWon, isTrue);
      expect(controller.pointedTube, isNull);
    });

    test('reports a lost position, and undo clears it', () async {
      // Color 4 can still be merged, but the rest is proven unsolvable.
      final controller = GameController(
        _level([
          [1, 2, 2, 3],
          [1, 1, 3, 1],
          [3, 2, 2, 3],
          [4, 4],
          [4, 4],
        ]),
      );
      addTearDown(controller.dispose);
      final stuck = Completer<void>();
      controller.addListener(() {
        if (controller.isStuck && !stuck.isCompleted) stuck.complete();
      });
      controller
        ..tapTube(3)
        ..tapTube(4);
      await stuck.future.timeout(const Duration(seconds: 10));
      controller.undo();
      expect(controller.isStuck, isFalse);
    });

    test('a winnable position is not reported as lost', () async {
      final controller = GameController(
        _level([
          [1, 2, 1, 2],
          [2, 1, 2, 1],
          [],
          [],
        ]),
      );
      addTearDown(controller.dispose);
      controller
        ..tapTube(0)
        ..tapTube(2);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(controller.isStuck, isFalse);
    });
  });

  group('BoardScene', () {
    test('fast input is queued and ends on the logical board', () {
      final controller = GameController(
        _level([
          [1, 2, 1, 2],
          [2, 1, 2, 1],
          [],
          [],
        ]),
      );
      addTearDown(controller.dispose);
      final scene = BoardScene(controller);
      controller.events.listen((event) {
        if (event is PourEvent) scene.enqueue(event);
      });
      final layout = BoardLayout.compute(
        size: const Size(360, 560),
        tubeCount: 4,
        capacity: 4,
      );
      var pours = 0;
      scene.onPourStart = (_) => pours++;

      const moves = [
        Move(0, 2),
        Move(1, 3),
        Move(1, 2),
        Move(0, 3),
        Move(0, 2),
        Move(1, 3),
        Move(1, 2),
        Move(0, 3),
      ];
      // Every tap lands before the first animation frame.
      for (final move in moves) {
        controller
          ..tapTube(move.from)
          ..tapTube(move.to);
      }
      expect(controller.isWon, isTrue);
      expect(scene.isSettled, isFalse);

      var frames = 0;
      while (!scene.isSettled && frames < 5000) {
        scene.tick(1 / 60, layout);
        for (final pour in scene.active) {
          final pose = scene.poseOf(pour, layout);
          expect(pose.angle, inInclusiveRange(0, TubePhysics.maxTilt + 1e-6));
          expect(pose.pivot.dx.isFinite && pose.pivot.dy.isFinite, isTrue);
        }
        frames++;
      }
      expect(pours, moves.length);
      for (var i = 0; i < scene.tubes.length; i++) {
        expect(scene.tubes[i].units, controller.board[i].units);
      }
    });

    test('goes idle after the last effect', () {
      final controller = GameController(
        _level([
          [1, 1, 1],
          [1],
        ]),
      );
      addTearDown(controller.dispose);
      final scene = BoardScene(controller);
      controller.events.listen((event) {
        if (event is PourEvent) scene.enqueue(event);
      });
      final layout = BoardLayout.compute(
        size: const Size(300, 400),
        tubeCount: 2,
        capacity: 4,
      );
      controller
        ..tapTube(1)
        ..tapTube(0);
      for (var i = 0; i < 60 * 4; i++) {
        scene.tick(1 / 60, layout);
      }
      expect(scene.isAnimating, isFalse);
      expect(scene.tubes[0].cork, 1);
    });
  });
}
