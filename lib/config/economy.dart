/// Helpers the player can pay for.
enum Booster { undo, tube, hint, skip }

/// What one day of the Daily Challenge pays.
class DailyReward {
  const DailyReward(this.coins, [this.boosters = const {}]);

  final int coins;
  final Map<Booster, int> boosters;
}

/// Every number of the coin economy. Remote Config will override these in
/// Phase 6.
abstract final class Economy {
  static const int startCoins = 100;
  static const Map<Booster, int> startBoosters = {
    Booster.hint: 3,
    Booster.tube: 1,
  };

  static const int coinsPerLevel = 10;
  static const int coinsPerHardLevel = 25;
  static const int firstWinOfDayBonus = 20;

  static const int undosPerLevel = 5;
  static const int extraTubesPerLevel = 1;
  static const int restartsBeforeSkip = 3;

  static const Map<Booster, int> prices = {
    Booster.undo: 20,
    Booster.tube: 60,
    Booster.hint: 30,
    Booster.skip: 100,
  };

  /// Rewards for day 1 to 7 of a streak. Day 8 starts over at day 1.
  static const List<DailyReward> dailyRewards = [
    DailyReward(50),
    DailyReward(60),
    DailyReward(75, {Booster.hint: 1}),
    DailyReward(90),
    DailyReward(110, {Booster.tube: 1}),
    DailyReward(130),
    DailyReward(200, {Booster.hint: 2, Booster.tube: 1}),
  ];

  static const int reviewAfterLevel = 15;

  /// Coins for watching an ad in the shop.
  static const int coinsPerAd = 25;
  static const int coinAdsPerDay = 5;
}
