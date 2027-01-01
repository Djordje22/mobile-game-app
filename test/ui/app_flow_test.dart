import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/ads/ad_service.dart';
import 'package:gluggle/app.dart';
import 'package:gluggle/config/economy.dart';
import 'package:gluggle/data/level_repository.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/game/move.dart';
import 'package:gluggle/game/solver.dart';
import 'package:gluggle/services/haptics_service.dart';
import 'package:gluggle/state/app_state.dart';
import 'package:gluggle/ui/board/board_layout.dart';
import 'package:gluggle/ui/board/board_view.dart';
import 'package:gluggle/ui/board/game_controller.dart';
import 'package:gluggle/update/update_backend.dart';
import 'package:gluggle/update/update_controller.dart';
import 'package:gluggle/update/update_info.dart';

import '../support/fakes.dart';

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

class _UpdateSource implements UpdateBackend {
  int installs = 0;

  @override
  Future<AvailableUpdate?> check(int currentVersionCode) async =>
      AvailableUpdate(
        info: UpdateInfo(
          versionCode: 9,
          versionName: '0.9.0',
          url: Uri.parse('https://example.com/a.apk'),
          sha256: 'a' * 64,
          size: 1,
          notes: const ['Shiny things'],
        ),
      );

  @override
  Future<bool> download(void Function(double progress) onProgress) async =>
      true;

  @override
  Future<InstallStart> install() async {
    installs++;
    return InstallStart.started;
  }

  @override
  Future<bool> canInstall() async => true;

  @override
  Future<void> requestPermission() async {}
}

void main() {
  late LevelRepository levels;
  late MemorySaveStore store;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    levels = await LevelRepository.load(rootBundle);
    store = MemorySaveStore();
  });

  Future<AppState> start(
    WidgetTester tester, [
    SaveData? save,
    UpdateController? updates,
    FakeAds? ads,
    FakeStore? billing,
    FakeReminders? reminders,
  ]) async {
    tester.view
      ..physicalSize = const Size(1080, 2280)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState(
      levels: levels,
      store: store,
      save: save ?? const SaveData(),
      games: await store.loadGames(),
      haptics: HapticsService(enabled: false),
      updates: updates,
      ads: ads,
      billing: billing,
      reminders: reminders,
    );
    await state.store.start();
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
    expect(
      state.save.coins,
      Economy.startCoins + Economy.coinsPerLevel + Economy.firstWinOfDayBonus,
    );
    expect(find.text('First win today'), findsOneWidget);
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

  GameController controllerOf(WidgetTester tester) =>
      tester.widget<BoardView>(find.byType(BoardView).last).controller;

  testWidgets('boosters are paid with owned ones first, then coins', (
    tester,
  ) async {
    final state = await start(
      tester,
      const SaveData(level: 12, coins: 70, boosters: {Booster.tube: 1}),
    );
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    final board = (await levels.level(12)).board;
    final move = board.usefulMoves.first;
    final controller = controllerOf(tester);

    // Five free undos, the sixth costs coins and refills them.
    for (var i = 0; i < 6; i++) {
      await _tapTube(tester, move.from);
      await _tapTube(tester, move.to);
      await _run(tester, 1100);
      expect(controller.moves, 1);
      await tester.tap(find.text('Undo'));
      await tester.pump();
      expect(controller.board, board);
    }
    expect(state.save.coins, 70 - Economy.prices[Booster.undo]!);
    expect(controller.undosLeft, Economy.undosPerLevel - 1);

    await tester.tap(find.text('Tube'));
    await _run(tester, 100);
    expect(controller.board.length, board.length + 1);
    expect(state.save.boosterCount(Booster.tube), 0);
    expect(state.save.coins, 50);

    // Restart gives the slot back, but the next tube costs more than 50.
    await _tapTube(tester, move.from);
    await _tapTube(tester, move.to);
    await _run(tester, 1100);
    await tester.tap(find.text('Restart'));
    await _run(tester, 100);
    await tester.tap(find.text('Tube'));
    await _run(tester, 500);
    expect(find.text('Not enough coins'), findsOneWidget);
    expect(controller.board.length, board.length);
    expect(state.save.coins, 50);
    await tester.tap(find.text('Close'));
    await _run(tester, 100);
    expect(find.text('Not enough coins'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a level in progress is still there after leaving the game', (
    tester,
  ) async {
    const save = SaveData(level: 12, boosters: {Booster.tube: 1});
    final state = await start(tester, save);
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    final first = controllerOf(tester);
    Future<void> pour() async {
      final move = controllerOf(tester).board.usefulMoves.first;
      await _tapTube(tester, move.from);
      await _tapTube(tester, move.to);
      await _run(tester, 1100);
    }

    await pour();
    await pour();
    await tester.tap(find.text('Tube'));
    await _run(tester, 100);
    await pour();
    await tester.tap(find.text('Undo'));
    await _run(tester, 100);
    await pour();
    final board = first.board;
    expect(first.moves, 3);

    void expectSame() {
      final controller = controllerOf(tester);
      expect(controller, isNot(same(first)));
      expect(controller.board, board);
      expect(controller.moves, 3);
      expect(controller.undosLeft, Economy.undosPerLevel - 1);
      expect(controller.canAddTube, isFalse);
    }

    await tester.tap(find.bySemanticsLabel('Home'));
    await _run(tester, 500);
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    expectSame();

    // The same after the app was closed.
    await tester.pumpWidget(const SizedBox());
    await start(tester, state.save);
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    expectSame();
    await tester.tap(find.text('Undo'));
    await _run(tester, 100);
    expect(controllerOf(tester).moves, 2);

    await tester.tap(find.text('Restart'));
    await _run(tester, 100);
    await tester.pumpWidget(const SizedBox());
    await start(tester, state.save);
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    expect(controllerOf(tester).moves, 0);
    expect(controllerOf(tester).board, (await levels.level(12)).board);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  /// Solves the open level and waits for the win panel.
  Future<void> win(WidgetTester tester, {String button = 'Next'}) async {
    final board = controllerOf(tester).board;
    for (final Move(:from, :to) in const Solver().solve(board).moves) {
      await _tapTube(tester, from);
      await _tapTube(tester, to);
    }
    for (var i = 0; find.text(button).evaluate().isEmpty; i++) {
      expect(i, lessThan(1500));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _run(tester, 700);
  }

  testWidgets('a video or coins pay for a booster', (tester) async {
    final ads = FakeAds();
    final state = await start(
      tester,
      const SaveData(level: 12, coins: 70, boosters: {}),
      null,
      ads,
    );
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    final controller = controllerOf(tester);
    final tubes = controller.board.length;
    expect(find.byKey(const ValueKey('banner-game')), findsOneWidget);

    // Leaving the video early gives nothing.
    ads.isWatched = false;
    await tester.tap(find.text('Tube'));
    await _run(tester, 400);
    await tester.tap(find.text('Free'));
    await _run(tester, 100);
    expect(controller.board.length, tubes);

    ads.isWatched = true;
    await tester.tap(find.text('Tube'));
    await _run(tester, 400);
    await tester.tap(find.text('Free'));
    await _run(tester, 100);
    expect(controller.board.length, tubes + 1);
    expect(ads.rewarded, [RewardedPlacement.tube, RewardedPlacement.tube]);
    expect(state.save.coins, 70);
    expect(state.save.boosterCount(Booster.tube), 0);

    await tester.tap(find.text('Hint'));
    await _run(tester, 400);
    await tester.tap(find.bySemanticsLabel('Pay 30 coins'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await _run(tester, 100);
    expect(state.save.coins, 40);
    expect(controller.hint, isNotNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a win can be doubled, then an interstitial and the offer', (
    tester,
  ) async {
    final ads = FakeAds();
    final state = await start(
      tester,
      const SaveData(level: 6, coins: 0, sessions: 5, interstitials: 4),
      null,
      ads,
      FakeStore(),
    );
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    await win(tester);
    final coins = state.save.coins;
    await tester.tap(find.bySemanticsLabel('Double coins'));
    await _run(tester, 100);
    expect(state.save.coins, 2 * coins);
    expect(find.bySemanticsLabel('Double coins'), findsNothing);

    // Too soon after a video for an interstitial.
    await tester.tap(find.text('Next'));
    await _run(tester, 300);
    expect(ads.interstitials, 0);
    expect(find.text('Level 7'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    final later = await start(tester, state.save, null, ads, FakeStore());
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    await win(tester);
    await tester.tap(find.text('Next'));
    await _run(tester, 500);
    expect(ads.interstitials, 1);
    expect(find.text('Level 8'), findsOneWidget);
    expect(find.text('Play without ads'), findsOneWidget);

    final buy = find.bySemanticsLabel(RegExp('^No Ads, '));
    await tester.ensureVisible(buy);
    await _run(tester, 100);
    await tester.tap(buy);
    await _run(tester, 500);
    expect(later.isAdFree, isTrue);
    expect(find.text('Play without ads'), findsNothing);
    expect(find.byKey(const ValueKey('banner-game')), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the shop sells coins, and Aurora through the bundle', (
    tester,
  ) async {
    final state = await start(
      tester,
      const SaveData(coins: 0),
      null,
      FakeAds(),
      FakeStore(),
    );
    await tester.tap(find.text('Shop'));
    await _run(tester, 500);
    Future<void> scrollTo(Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(finder);
      await _run(tester, 200);
    }

    final pack = find.text(r'$0.99');
    await scrollTo(pack);
    await tester.tap(pack);
    await _run(tester, 300);
    expect(state.save.coins, 500);
    expect(find.text('Thank you! You got 500 coins.'), findsOneWidget);
    await tester.tap(find.text('Free'));
    await _run(tester, 300);
    expect(state.save.coins, 500 + Economy.coinsPerAd);

    // The message at the bottom would cover the button.
    await _run(tester, 5000);
    await scrollTo(find.text('In bundle'));
    await tester.tap(find.text('In bundle'));
    await _run(tester, 500);
    expect(find.text('Play without ads'), findsOneWidget);
    final bundle = find.bySemanticsLabel(RegExp('^No Ads bundle')).last;
    await tester.ensureVisible(bundle);
    await _run(tester, 100);
    await tester.tap(bundle);
    await _run(tester, 500);
    expect(state.isAdFree, isTrue);
    expect(state.save.coins, 1500 + Economy.coinsPerAd);
    expect(find.text('In bundle'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a reminder leads to the Daily Challenge and can be set there', (
    tester,
  ) async {
    final reminders = FakeReminders()
      ..tapped = true
      ..allowed = false;
    final state = await start(
      tester,
      const SaveData(level: 12),
      null,
      null,
      null,
      reminders,
    );
    await _run(tester, 300);
    final row = find.text('Daily reminder');
    await tester.tap(row);
    await _run(tester, 500);
    expect(state.save.reminder, isFalse);
    expect(find.textContaining('Allow notifications'), findsOneWidget);

    reminders.allowed = true;
    await tester.tap(row);
    await _run(tester, 500);
    expect(state.save.reminder, isTrue);

    await tester.tap(find.text('Play').last);
    await _run(tester, 500);
    // The puzzle of the day is made in the background.
    for (var i = 0; find.byType(BoardView).evaluate().isEmpty; i++) {
      expect(i, lessThan(100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    await win(tester, button: 'Home');
    await tester.tap(find.text('Home'));
    await _run(tester, 600);
    expect(find.text('Done for today. Come back tomorrow!'), findsWidgets);
    expect(reminders.planned.first.title, '1 day in a row');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('three restarts unlock Skip', (tester) async {
    final state = await start(tester, const SaveData(level: 12, coins: 150));
    await tester.tap(find.text('Play'));
    await _run(tester, 500);
    final move = (await levels.level(12)).board.usefulMoves.first;
    expect(find.text('Skip'), findsNothing);
    for (var i = 0; i < Economy.restartsBeforeSkip; i++) {
      await _tapTube(tester, move.from);
      await _tapTube(tester, move.to);
      await _run(tester, 1100);
      await tester.tap(find.text('Restart'));
      await _run(tester, 100);
    }
    await tester.tap(find.text('Skip'));
    await _run(tester, 300);
    expect(state.save.level, 13);
    expect(state.save.coins, 150 - Economy.prices[Booster.skip]!);
    expect(state.save.results, isEmpty);
    expect(find.text('Level 13'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the shop sells and equips a skin', (tester) async {
    final state = await start(tester, const SaveData(coins: 260));
    await tester.tap(find.text('Shop'));
    await _run(tester, 500);
    await tester.tap(find.text('250').first);
    await _run(tester, 300);
    expect(state.tubeStyle.id, 'tube_beaker');
    expect(state.save.coins, 10);
    await tester.tap(find.text('400').first);
    await _run(tester, 500);
    expect(find.text('Not enough coins'), findsOneWidget);
    expect(state.tubeStyle.id, 'tube_beaker');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an update is offered at home, and Later hides it', (
    tester,
  ) async {
    final backend = _UpdateSource();
    final updates = UpdateController(currentVersionCode: 1, backend: backend);
    await start(tester, null, updates);
    expect(find.text('New version!'), findsNothing);
    await updates.check();
    await _run(tester, 500);
    expect(find.text('Version 0.9.0 is ready'), findsOneWidget);
    expect(find.text('Shiny things'), findsOneWidget);

    await tester.tap(find.text('Later'));
    await _run(tester, 100);
    expect(find.text('New version!'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Update'));
    await _run(tester, 500);
    await tester.tap(find.text('Update'));
    await _run(tester, 500);
    expect(backend.installs, 1);
    expect(find.text('Install'), findsOneWidget);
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
      await start(
        tester,
        const SaveData(level: 505, coins: 123456, boosters: {}),
        null,
        FakeAds(),
        FakeStore(),
      );
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      await _run(tester, 200);
      expect(tester.takeException(), isNull, reason: 'home at $size');
      await tester.tap(find.text('Shop'));
      await _run(tester, 500);
      expect(tester.takeException(), isNull, reason: 'shop at $size');
      await tester.tap(find.bySemanticsLabel('Home'));
      await _run(tester, 500);
      await tester.tap(find.text('Daily Challenge'));
      await _run(tester, 500);
      expect(tester.takeException(), isNull, reason: 'daily at $size');
      await tester.tap(find.text('Close'));
      await _run(tester, 100);
      await tester.tap(find.text('Play'));
      await _run(tester, 500);
      expect(tester.takeException(), isNull, reason: 'game at $size');
      await tester.tap(find.text('Hint'));
      await _run(tester, 500);
      expect(tester.takeException(), isNull, reason: 'booster at $size');
      await tester.tap(find.text('Close'));
      await _run(tester, 100);
      await tester.tap(find.bySemanticsLabel('Home'));
      await _run(tester, 500);
      await tester.tap(find.bySemanticsLabel('No Ads'));
      await _run(tester, 500);
      expect(tester.takeException(), isNull, reason: 'offer at $size');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
