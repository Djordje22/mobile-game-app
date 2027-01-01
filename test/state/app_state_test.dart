import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/config/economy.dart';
import 'package:gluggle/data/level_repository.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/game/board.dart';
import 'package:gluggle/game/level.dart';
import 'package:gluggle/state/app_state.dart';
import 'package:gluggle/ui/theme/skins.dart';

import '../support/fakes.dart';

Level _level(int number, [LevelKind kind = LevelKind.normal]) => Level(
  number: number,
  par: 10,
  kind: kind,
  board: Board.of([
    [1, 2, 1, 2],
    [2, 1, 2, 1],
    [],
  ]),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LevelRepository levels;
  late DateTime now;

  setUpAll(() async => levels = await LevelRepository.load(rootBundle));
  setUp(() => now = DateTime.utc(2027, 3, 10, 12));

  AppState create([
    SaveData save = const SaveData(coins: 0, boosters: {}),
    FakeAds? ads,
    FakeStore? billing,
  ]) => AppState(
    levels: levels,
    store: MemorySaveStore(),
    save: save,
    ads: ads,
    billing: billing,
    clock: () => now,
  );

  group('level rewards', () {
    test('the first win of each day pays a bonus', () {
      final app = create();
      expect(app.completeLevel(_level(1), moves: 9).firstWinBonus, 20);
      expect(app.completeLevel(_level(2), moves: 9).firstWinBonus, 0);
      now = now.add(const Duration(days: 1));
      expect(app.completeLevel(_level(3), moves: 9).firstWinBonus, 20);
      expect(app.save.coins, 3 * Economy.coinsPerLevel + 40);
      expect(app.save.level, 4);
    });

    test('hard levels pay more', () {
      final reward = create().completeLevel(
        _level(5, LevelKind.hard),
        moves: 9,
      );
      expect(reward.coins, Economy.coinsPerHardLevel);
    });

    test('only a better result replaces the old one', () {
      final app = create()
        ..completeLevel(_level(1), moves: 9)
        ..completeLevel(_level(1), moves: 30);
      expect(app.save.results[1]!.moves, 9);
      app.completeLevel(_level(1), moves: 8);
      expect(app.save.results[1]!.moves, 8);
      expect(app.save.level, 2);
    });
  });

  group('daily streak', () {
    final daily = _level(20270310, LevelKind.daily);

    test('pays the whole week and starts over', () {
      final app = create();
      var coins = 0;
      for (var day = 0; day < 8; day++) {
        expect(app.isDailyDone, isFalse);
        expect(app.dailyRewardIndex, day % 7);
        final reward = app.completeLevel(daily, moves: 9);
        coins += Economy.dailyRewards[day % 7].coins;
        expect(reward.coins, Economy.dailyRewards[day % 7].coins);
        expect(app.dailyStreak, day + 1);
        expect(app.dailyRewardIndex, day % 7);
        now = now.add(const Duration(days: 1));
      }
      expect(app.save.coins, coins);
      expect(app.save.boosterCount(Booster.hint), 3);
      expect(app.save.boosterCount(Booster.tube), 2);
    });

    test('a missed day resets it', () {
      final app = create()..completeLevel(daily, moves: 9);
      now = now.add(const Duration(days: 1));
      expect(app.dailyStreak, 1);
      now = now.add(const Duration(days: 1));
      expect(app.dailyStreak, 0);
      expect(app.dailyRewardIndex, 0);
      app.completeLevel(daily, moves: 9);
      expect(app.dailyStreak, 1);
    });

    test('pays only once a day and does not move the level', () {
      final app = create()..completeLevel(daily, moves: 9);
      final coins = app.save.coins;
      expect(app.completeLevel(daily, moves: 9).total, 0);
      expect(app.save.coins, coins);
      expect(app.save.level, 1);
    });
  });

  group('boosters', () {
    test('owned ones go first, then coins, then nothing', () {
      final app = create(
        const SaveData(coins: 35, boosters: {Booster.hint: 1}),
      );
      expect(app.pay(Booster.hint), isTrue);
      expect(app.save.coins, 35);
      expect(app.pay(Booster.hint), isTrue);
      expect(app.save.coins, 5);
      expect(app.pay(Booster.hint), isFalse);
      expect(app.save.coins, 5);
    });

    test('skip needs three restarts of the same level', () {
      final app = create();
      final level = _level(1);
      app
        ..noteRestart(level)
        ..noteRestart(level);
      expect(app.canSkip(level), isFalse);
      // Playing on must not reset the count.
      app.saveGame(level, steps: '10', undosLeft: 5);
      expect(app.canSkip(level), isFalse);
      app.noteRestart(level);
      expect(app.canSkip(level), isTrue);
      app.skipLevel(level);
      expect(app.save.level, 2);
      expect(app.canSkip(level), isFalse);
    });
  });

  group('levels in progress', () {
    final daily = _level(20270310, LevelKind.daily);

    test('a level and the Daily Challenge are kept side by side', () {
      final app = create()
        ..saveGame(_level(4), steps: '10', undosLeft: 2)
        ..saveGame(daily, steps: '1001', undosLeft: 5);
      expect(app.gameOn(_level(4))!.steps, '10');
      expect(app.gameOn(_level(4))!.undosLeft, 2);
      expect(app.gameOn(daily)!.steps, '1001');

      app.completeLevel(daily, moves: 3);
      expect(app.gameOn(daily), isNull);
      expect(app.gameOn(_level(4)), isNotNull);
      app.completeLevel(_level(4), moves: 3);
      expect(app.gameOn(_level(4)), isNull);
    });

    test('a game does not carry over to another level or board', () {
      final app = create()
        ..saveGame(_level(4), steps: '10', undosLeft: 2)
        ..saveGame(daily, steps: '10', undosLeft: 2);
      expect(app.gameOn(_level(5)), isNull);
      expect(app.gameOn(_level(20270311, LevelKind.daily)), isNull);
      final changed = Level(
        number: 4,
        par: 10,
        board: Board.of([
          [2, 1, 1, 2],
          [2, 1, 2, 1],
          [],
        ]),
      );
      expect(app.gameOn(changed), isNull);
    });
  });

  group('shop', () {
    test('buying takes coins once', () {
      final app = create(const SaveData(coins: 300));
      final skin = TubeStyle.byId('tube_beaker');
      expect(app.owns(skin), isFalse);
      expect(app.useSkin(skin), isTrue);
      expect(app.save.coins, 300 - skin.price);
      expect(app.isSelected(skin), isTrue);
      app.useSkin(TubeStyle.all.first);
      expect(app.useSkin(skin), isTrue);
      expect(app.save.coins, 300 - skin.price);
    });

    test('refuses what the player cannot afford', () {
      final app = create();
      expect(app.useSkin(Backdrop.byId('bg_night')), isFalse);
      expect(app.backdrop.id, 'bg_sky');
    });

    test('ids are unique and each kind has one free default', () {
      final skins = <Skin>[...TubeStyle.all, ...Backdrop.all];
      expect({for (final skin in skins) skin.id}, hasLength(skins.length));
      bool isFree(Skin skin) => skin.price == 0 && skin.product == null;
      expect(TubeStyle.all.where(isFree), [TubeStyle.all.first]);
      expect(Backdrop.all.where(isFree), [Backdrop.all.first]);
    });
  });

  group('ads', () {
    const veteran = SaveData(level: 20, coins: 0, boosters: {}, sessions: 9);

    test('a watched video adds the booster, a skipped one does not', () async {
      final ads = FakeAds();
      final app = create(veteran, ads);
      expect(await app.watchForBooster(Booster.tube), isTrue);
      expect(app.save.boosterCount(Booster.tube), 1);
      ads.isWatched = false;
      expect(await app.watchForBooster(Booster.tube), isFalse);
      expect(app.save.boosterCount(Booster.tube), 1);
    });

    test('free coins run out after five videos and return next day', () async {
      final app = create(veteran, FakeAds());
      for (var i = 0; i < Economy.coinAdsPerDay; i++) {
        expect(await app.watchForCoins(), isTrue);
      }
      expect(app.canWatchForCoins, isFalse);
      expect(await app.watchForCoins(), isFalse);
      expect(app.save.coins, 5 * Economy.coinsPerAd);
      now = now.add(const Duration(days: 1));
      expect(app.coinAdsLeft, 5);
      expect(await app.watchForCoins(), isTrue);
      expect(app.coinAdsLeft, 4);
    });

    test('doubling pays the whole reward again', () async {
      final app = create(veteran, FakeAds());
      final reward = app.completeLevel(_level(20), moves: 9);
      await app.watchToDouble(reward);
      expect(app.save.coins, 2 * reward.total);
    });

    test('interstitials follow the rules, then No Ads is offered', () async {
      final ads = FakeAds();
      final app = create(veteran, ads, FakeStore());
      await app.store.start();
      expect(await app.showInterstitialAfterWin(_level(3)), isFalse);
      for (var i = 0; i < 5; i++) {
        expect(app.takeNoAdsOffer(), isFalse);
        expect(await app.showInterstitialAfterWin(_level(20)), isTrue);
        expect(await app.showInterstitialAfterWin(_level(21)), isFalse);
        now = now.add(const Duration(minutes: 1));
      }
      expect(ads.interstitials, 5);
      expect(app.takeNoAdsOffer(), isTrue);
      expect(app.takeNoAdsOffer(), isFalse);
      now = now.add(const Duration(days: 1));
      expect(app.takeNoAdsOffer(), isTrue);
    });

    test('No Ads stops interstitials and banners, not videos', () async {
      final app = create(
        veteran.copyWith(entitlements: {'remove_ads'}),
        FakeAds(),
        FakeStore(),
      );
      expect(app.showsGameBanner, isFalse);
      expect(await app.showInterstitialAfterWin(_level(20)), isFalse);
      expect(app.takeNoAdsOffer(), isFalse);
      expect(await app.watchForCoins(), isTrue);
    });
  });

  test('asks for a review once, after a good win only', () {
    final app = create()
      ..maybeAskForReview(level: _level(14), stars: 3)
      ..maybeAskForReview(level: _level(15), stars: 1);
    expect(app.save.reviewAsked, isFalse);
    app.maybeAskForReview(level: _level(16), stars: 3);
    expect(app.save.reviewAsked, isTrue);
  });
}
