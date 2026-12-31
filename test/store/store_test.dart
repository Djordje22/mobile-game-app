import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/data/level_repository.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/state/app_state.dart';
import 'package:gluggle/store/billing_backend.dart';
import 'package:gluggle/store/products.dart';
import 'package:gluggle/store/store_controller.dart';
import 'package:gluggle/ui/theme/skins.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LevelRepository levels;
  late MemorySaveStore disk;
  late FakeStore play;
  late FakeAds ads;

  setUpAll(() async => levels = await LevelRepository.load(rootBundle));
  setUp(() {
    disk = MemorySaveStore(const SaveData(coins: 0));
    play = FakeStore();
    ads = FakeAds();
  });

  /// Starts the game from what is on [disk], as after a restart.
  Future<AppState> launch() async {
    final app = AppState(
      levels: levels,
      store: disk,
      save: disk.data,
      ads: ads,
      billing: play,
    );
    await app.store.start();
    return app;
  }

  test('the product list is consistent', () {
    expect(
      {for (final product in StoreProduct.values) product.id},
      {
        'remove_ads',
        'no_ads_bundle',
        'coins_small',
        'coins_medium',
        'coins_large',
        'coins_huge',
        'coins_mega',
      },
    );
    double dollars(StoreProduct product) =>
        double.parse(product.suggestedPrice.substring(1));
    // "+40%" must be true when compared to buying small packs.
    const small = StoreProduct.coinsSmall;
    for (final pack in StoreProduct.coinPacks) {
      final packs = (dollars(pack) / dollars(small)).round();
      expect(
        pack.coins,
        packs * small.coins * (100 + pack.bonus) / 100,
        reason: pack.id,
      );
    }
  });

  test('a coin pack pays once and can be bought again', () async {
    final app = await launch();
    expect(
      await app.store.buy(StoreProduct.coinsSmall),
      PurchaseOutcome.completed,
    );
    expect(app.save.coins, 500);
    expect(play.account, isEmpty);
    expect(
      await app.store.buy(StoreProduct.coinsSmall),
      PurchaseOutcome.completed,
    );
    expect(app.save.coins, 1000);
    expect(app.isAdFree, isFalse);
    expect((await launch()).save.coins, 1000);
  });

  test('No Ads turns forced ads off and survives a restart', () async {
    final app = await launch();
    expect(app.sellsNoAds, isTrue);
    expect(app.showsGameBanner, isFalse, reason: 'level 1');
    expect(await app.store.buy(StoreProduct.noAds), PurchaseOutcome.completed);
    expect(app.isAdFree, isTrue);
    expect(app.sellsNoAds, isFalse);
    expect(ads.allowsForcedAds, isFalse);
    expect(ads.isRewardedReady, isTrue);
    final again = await launch();
    expect(again.isAdFree, isTrue);
    expect(play.account.values.single.isAcknowledged, isTrue);
  });

  test('the bundle adds coins and the Aurora look', () async {
    final app = await launch();
    final tube = TubeStyle.byId('tube_aurora');
    expect(app.useSkin(tube), isFalse);
    await app.store.buy(StoreProduct.noAdsBundle);
    expect(app.isAdFree, isTrue);
    expect(app.save.coins, 1000);
    expect(app.useSkin(tube), isTrue);
    expect(app.useSkin(Backdrop.byId('bg_aurora')), isTrue);
    expect(app.tubeStyle.id, 'tube_aurora');

    // Refunded: everything lasting goes away.
    play.account.clear();
    await app.store.restore();
    expect(app.isAdFree, isFalse);
    expect(ads.allowsForcedAds, isTrue);
    expect(app.tubeStyle.id, TubeStyle.all.first.id);
    expect(app.backdrop.id, Backdrop.all.first.id);
  });

  test('a reinstall restores No Ads but does not pay coins again', () async {
    play.addToAccount(StoreProduct.noAdsBundle, isAcknowledged: true);
    final app = await launch();
    expect(app.isAdFree, isTrue);
    expect(app.save.coins, 0);
  });

  test('coins paid for before a crash arrive on the next start', () async {
    // Google took the money, but the game never heard about it.
    play.addToAccount(StoreProduct.coinsLarge);
    final app = await launch();
    expect(app.save.coins, 3500);
    expect(play.account, isEmpty);
  });

  test('coins are not paid twice when the store cannot be told', () async {
    play.finishFails = true;
    final app = await launch();
    expect(
      await app.store.buy(StoreProduct.coinsSmall),
      PurchaseOutcome.completed,
    );
    expect(app.save.coins, 500);
    expect(play.account, hasLength(1));
    await app.store.restore();
    expect(app.save.coins, 500);

    play.finishFails = false;
    final again = await launch();
    expect(again.save.coins, 500);
    expect(play.account, isEmpty);
  });

  test('the same purchase reported twice at once pays once', () async {
    final app = await launch();
    final purchase = play.addToAccount(StoreProduct.coinsSmall);
    play
      ..deliver(purchase)
      ..deliver(purchase);
    await app.store.restore();
    expect(app.save.coins, 500);
  });

  test('a purchase during a restore is not revoked', () async {
    final app = await launch();
    final restoring = app.store.restore();
    final buying = app.store.buy(StoreProduct.noAds);
    await Future.wait([restoring, buying]);
    expect(app.isAdFree, isTrue);
  });

  test('pending payments are granted when they go through', () async {
    final app = await launch();
    play.nextState = PurchaseState.pending;
    expect(
      await app.store.buy(StoreProduct.coinsSmall),
      PurchaseOutcome.pending,
    );
    expect(app.save.coins, 0);
    play.deliver(play.addToAccount(StoreProduct.coinsSmall));
    await app.store.restore();
    expect(app.save.coins, 500);
  });

  test('canceled and failed purchases change nothing', () async {
    final app = await launch();
    for (final (state, outcome) in [
      (PurchaseState.canceled, PurchaseOutcome.canceled),
      (PurchaseState.failed, PurchaseOutcome.failed),
    ]) {
      play.nextState = state;
      expect(await app.store.buy(StoreProduct.noAds), outcome);
      expect(app.store.isBuying, isFalse);
    }
    expect(app.isAdFree, isFalse);
    expect(app.save.coins, 0);
  });

  test('offline keeps what was bought, and the shop comes back', () async {
    final app = await launch();
    await app.store.buy(StoreProduct.noAds);
    play.isOnline = false;
    final offline = await launch();
    expect(offline.isAdFree, isTrue);
    expect(offline.store.isOpen, isFalse);
    expect(await offline.store.restore(), isFalse);
    play.isOnline = true;
    await offline.store.refresh();
    expect(offline.store.isOpen, isTrue);
  });

  test(
    'a purchase that fails verification is neither granted nor finished',
    () async {
      final app = await launch();
      final strict = StoreController(
        backend: play,
        ledger: app,
        verify: (_) async => false,
      );
      app.store.dispose();
      await strict.start();
      expect(await strict.buy(StoreProduct.coinsMega), PurchaseOutcome.failed);
      expect(app.save.coins, 0);
      expect(play.account, hasLength(1));
    },
  );
}
