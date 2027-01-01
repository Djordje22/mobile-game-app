import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/config/economy.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/game/saved_game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  const sample = SaveData(
    level: 42,
    coins: 310,
    results: {1: LevelResult(moves: 4, stars: 3)},
    sound: false,
    boosters: {Booster.hint: 2},
    colorblind: true,
    reminder: true,
    lastDaily: '2027-01-02',
    dailyStreak: 4,
    lastWin: '2027-01-02',
    owned: {'tube_gold', 'bg_night'},
    tubeStyle: 'tube_gold',
    backdrop: 'bg_night',
    seenTips: {'hint'},
    reviewAsked: true,
    sessions: 7,
    interstitials: 6,
    lastNoAdsOffer: '2027-01-02',
    lastCoinAd: '2027-01-02',
    coinAds: 2,
    entitlements: {'remove_ads'},
    purchases: ['a', 'b'],
  );

  test('starts fresh without a save', () async {
    final data = await PreferencesSaveStore().load();
    expect(data.level, 1);
    expect(data.coins, Economy.startCoins);
    expect(data.boosters, Economy.startBoosters);
  });

  test('a save from v0.1.0 loads, and gets the starting boosters', () {
    final data = SaveData.fromJson(
      jsonDecode(
        '{"version":1,"level":12,"coins":140,"results":{"1":[3,3]},'
        '"sound":true,"haptics":false,"colorblind":true,'
        '"lastDaily":"2026-12-31"}',
      ) as Map<String, Object?>,
    );
    expect(data.level, 12);
    expect(data.coins, 140);
    expect(data.haptics, isFalse);
    expect(data.lastDaily, '2026-12-31');
    expect(data.boosters, Economy.startBoosters);
    expect(data.tubeStyle, '');
  });

  test('a save survives a restart', () async {
    await PreferencesSaveStore().save(sample);
    final data = await PreferencesSaveStore().load();
    expect(data.toJson(), sample.toJson());
  });

  test('falls back to the backup when the save is damaged', () async {
    final store = PreferencesSaveStore();
    await store.save(sample);
    await store.save(sample.copyWith(level: 43));
    await SharedPreferencesAsync().setString('save', '{"level": 4');
    final data = await PreferencesSaveStore().load();
    expect(data.level, 42);
  });

  test('the newest of several quick saves wins', () async {
    final store = PreferencesSaveStore();
    await Future.wait([
      for (var i = 1; i <= 20; i++) store.save(sample.copyWith(level: i)),
    ]);
    expect((await PreferencesSaveStore().load()).level, 20);
  });

  test(
    'levels in progress survive a restart, broken ones are dropped',
    () async {
      expect(await PreferencesSaveStore().loadGames(), isEmpty);
      await PreferencesSaveStore().saveGames(const {
        'level': SavedGame(
          number: 12,
          start: '9.4.2.0.1234',
          steps: '02<+31',
          undosLeft: 3,
          restarts: 2,
        ),
      });
      final game = (await PreferencesSaveStore().loadGames())['level']!;
      expect(
        (game.number, game.start, game.steps, game.undosLeft, game.restarts),
        (12, '9.4.2.0.1234', '02<+31', 3, 2),
      );

      final preferences = SharedPreferencesAsync();
      await preferences.setString('games', '{"level": {"number": 3}, "x": 1}');
      expect(await PreferencesSaveStore().loadGames(), isEmpty);
      await preferences.setString('games', '{"level": ');
      expect(await PreferencesSaveStore().loadGames(), isEmpty);
    },
  );

  test('bad or missing fields fall back to defaults', () {
    final data = SaveData.fromJson(
      jsonDecode(
        '{"level": "x", "coins": -5, "results": {"a": [1, 2], "3": [7], '
        '"4": [9, 2]}, "fromTheFuture": 1}',
      ) as Map<String, Object?>,
    );
    expect(data.level, 1);
    expect(data.coins, 0);
    expect(data.results.keys, [4]);
    expect(data.sound, isTrue);
  });
}
