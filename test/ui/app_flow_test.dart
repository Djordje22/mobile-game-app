import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/app.dart';
import 'package:gluggle/data/level_repository.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/game/move.dart';
import 'package:gluggle/game/solver.dart';
import 'package:gluggle/services/haptics_service.dart';
import 'package:gluggle/state/app_state.dart';
import 'package:gluggle/ui/board/board_layout.dart';
import 'package:gluggle/ui/board/board_view.dart';

/// Lets animations run without waiting for the endless home-screen demo.
Future<void> _run(WidgetTester tester, int milliseconds) async {
  for (var t = 0; t < milliseconds; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _tapTube(WidgetTester tester, int index) async {
  final finder = find.byType(BoardView).last;
  final view = tester.widget<BoardView>(finder);
  final rect = tester.getRect(finder);
  final board = view.controller.board;
  final layout = BoardLayout.compute(
    size: rect.size,
    tubeCount: board.length,
    capacity: board.tubes.first.capacity,
  );
  await tester.tapAt(
    rect.topLeft +
        layout.homes[index] +
        Offset(layout.tubeWidth / 2, layout.tubeHeight / 2),
  );
  await tester.pump();
}

void main() {
  late LevelRepository levels;
  late MemorySaveStore store;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    levels = await LevelRepository.load(rootBundle);
    store = MemorySaveStore();
  });

  Future<AppState> start(WidgetTester tester, [SaveData? save]) async {
    tester.view
      ..physicalSize = const Size(1080, 2280)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState(
      levels: levels,
      store: store,
      save: save ?? const SaveData(),
      haptics: HapticsService(enabled: false),
    );
    await tester.pumpWidget(GluggleApp(state: state));
    return state;
  }

  testWidgets('plays level 1 to the win screen and on to level 2', (
    tester,
  ) async {
    final state = await start(tester);
    expect(find.text('Level 1'), findsOneWidget);
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    expect(find.text('Tap a tube to pick it up'), findsOneWidget);

    final level = await levels.level(1);
    for (final Move(:from, :to) in const Solver().solve(level.board).moves) {
      await _tapTube(tester, from);
      await _tapTube(tester, to);
    }
    await _run(tester, 4000);
    expect(find.text('Level complete!'), findsOneWidget);
    expect(state.save.level, 2);
    expect(state.save.coins, 10);
    expect(state.save.results[1]!.stars, 3);
    expect(store.data.level, 2);

    await tester.tap(find.text('Next'));
    await _run(tester, 500);
    expect(find.text('Level complete!'), findsNothing);
    expect(find.text('Level 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('plays 60 levels in a row through the real screens', (
    tester,
  ) async {
    final state = await start(tester);
    await tester.tap(find.text('Play'));
    await _run(tester, 400);
    for (var number = 1; number <= 60; number++) {
      final level = await levels.level(number);
      for (final Move(:from, :to) in const Solver().solve(level.board).moves) {
        await _tapTube(tester, from);
        await _tapTube(tester, to);
      }
      // Taps are instant, so the whole level is still queued here.
      for (var i = 0; find.text('Next').evaluate().isEmpty; i++) {
        expect(i, lessThan(1500), reason: 'level $number never finished');
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.save.level, number + 1);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull, reason: 'level $number');
    }
    expect(state.save.results, hasLength(60));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('undo, extra tube and restart work from the bar', (tester) async {
    await start(tester, const SaveData(level: 12));
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    final board = (await levels.level(12)).board;
    final move = board.usefulMoves.first;
    await _tapTube(tester, move.from);
    await _tapTube(tester, move.to);
    await _run(tester, 1200);

    final controller = tester
        .widget<BoardView>(find.byType(BoardView).last)
        .controller;
    expect(controller.moves, 1);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(controller.board, board);
    expect(find.text('4'), findsOneWidget);
    await tester.tap(find.text('Tube'));
    await _run(tester, 100);
    expect(controller.board.length, board.length + 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('settings toggles are saved', (tester) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await _run(tester, 500);
    await tester.tap(find.text('Color symbols'));
    await _run(tester, 300);
    expect(store.data.colorblind, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('screens fit a small phone and a tablet', (tester) async {
    for (final size in const [Size(320, 568), Size(800, 1280)]) {
      await start(tester, const SaveData(level: 505, coins: 123456));
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      await _run(tester, 200);
      expect(tester.takeException(), isNull, reason: 'home at $size');
      await tester.tap(find.text('Play'));
      await _run(tester, 500);
      expect(tester.takeException(), isNull, reason: 'game at $size');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
