import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../ads/ad_policy.dart';
import '../ads/ad_service.dart';
import '../ads/admob_ad_service.dart';
import '../config/ad_config.dart';
import '../config/app_config.dart';
import '../config/economy.dart';
import '../config/monetization_config.dart';
import '../data/level_repository.dart';
import '../data/save_data.dart';
import '../data/save_store.dart';
import '../game/level.dart';
import '../game/saved_game.dart';
import '../services/analytics.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';
import '../services/reminder_service.dart';
import '../services/review_service.dart';
import '../store/billing_backend.dart';
import '../store/play_billing.dart';
import '../store/preview_billing.dart';
import '../store/products.dart';
import '../store/store_controller.dart';
import '../ui/l10n.dart';
import '../ui/theme/skins.dart';
import '../update/update_backend.dart';
import '../update/update_controller.dart';

/// What a win paid.
class WinReward {
  const WinReward({
    required this.coins,
    this.firstWinBonus = 0,
    this.boosters = const {},
  });

  final int coins;

  /// Extra coins for the first win of the day, not included in [coins].
  final int firstWinBonus;
  final Map<Booster, int> boosters;

  int get total => coins + firstWinBonus;

  WinReward get doubled => WinReward(
    coins: coins * 2,
    firstWinBonus: firstWinBonus * 2,
    boosters: boosters,
  );
}

/// Progress, settings and services shared by all screens.
class AppState extends ChangeNotifier implements PurchaseLedger {
  AppState({
    required this.levels,
    required this._store,
    required this._save,
    this._games = const {},
    this.versionName = '',
    AudioService? audio,
    HapticsService? haptics,
    UpdateController? updates,
    AdService? ads,
    BillingBackend? billing,
    this._reminders,
    this.analytics = const Analytics(),
    this.review = const ReviewService(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       ads = ads ?? NoAdService(),
       _adPolicy = AdPolicy(isFirstSession: _save.sessions <= 1, clock: clock),
       audio = audio ?? AudioService(),
       haptics = haptics ?? HapticsService(),
       updates = updates ?? UpdateController(currentVersionCode: 0) {
    store = StoreController(
      backend: billing,
      ledger: this,
      analytics: analytics,
    );
    // Ads and prices come and go, and most screens show them.
    this.ads.addListener(notifyListeners);
    store.addListener(notifyListeners);
    _applySettings();
  }

  static Future<AppState> load() async {
    final store = PreferencesSaveStore();
    final (levels, save, games, package) = await (
      LevelRepository.load(),
      store.load(),
      store.loadGames(),
      PackageInfo.fromPlatform(),
    ).wait;
    final state = AppState(
      levels: levels,
      store: store,
      save: save.copyWith(
        level: AppConfig.startLevel > 0 ? AppConfig.startLevel : null,
        coins: AppConfig.startCoins > 0 ? AppConfig.startCoins : null,
        sessions: save.sessions + 1,
      ),
      games: games,
      versionName: package.version,
      updates: UpdateController(
        currentVersionCode: int.tryParse(package.buildNumber) ?? 0,
        backend: UpdateBackend.forThisBuild(),
      ),
      ads: Platform.isAndroid && AdConfig.isEnabled ? AdMobAdService() : null,
      billing: _billingForThisBuild(),
      reminders: ReminderBackend.forThisDevice(),
    );
    unawaited(store.save(state.save));
    return state;
  }

  static BillingBackend? _billingForThisBuild() {
    if (!Platform.isAndroid) return null;
    return kReleaseMode || appFlavor == 'play'
        ? PlayBilling()
        : PreviewBilling();
  }

  /// Starts everything that must not delay the first screen.
  void startServices() {
    unawaited(audio.load());
    unawaited(updates.check());
    unawaited(store.start());
    unawaited(ads.start());
    unawaited(_refreshReminder());
  }

  /// Call when the player comes back to the game.
  void onResume() {
    unawaited(updates.onResume());
    unawaited(store.onResume());
    unawaited(_refreshReminder());
    if (!isAdFree && _adPolicy.allowsAppOpen && ads.isAppOpenReady) {
      unawaited(ads.showAppOpen());
    }
  }

  final LevelRepository levels;
  final AudioService audio;
  final HapticsService haptics;
  final ReviewService review;
  final AdService ads;
  final Analytics analytics;
  late final StoreController store;
  final UpdateController updates;
  final String versionName;
  final SaveStore _store;
  final ReminderBackend? _reminders;
  final DateTime Function() _clock;
  final AdPolicy _adPolicy;
  SaveData _save;

  /// Levels in progress: at most one normal level and one Daily Challenge.
  Map<String, SavedGame> _games;

  SaveData get save => _save;

  /// A premium look goes back to the default when its purchase is refunded.
  TubeStyle get tubeStyle {
    final style = TubeStyle.byId(_save.tubeStyle);
    return (owns(style) ? style : TubeStyle.all.first).on(backdrop);
  }

  Backdrop get backdrop {
    final backdrop = Backdrop.byId(_save.backdrop);
    return owns(backdrop) ? backdrop : Backdrop.all.first;
  }

  DateTime get today => _clock().toUtc();
  static String _dayKey(DateTime day) => day.toIso8601String().substring(0, 10);

  // Daily Challenge

  bool get isDailyDone => _save.lastDaily == _dayKey(today);

  /// Days in a row, or 0 when yesterday was missed.
  int get dailyStreak {
    final yesterday = _dayKey(today.subtract(const Duration(days: 1)));
    return isDailyDone || _save.lastDaily == yesterday ? _save.dailyStreak : 0;
  }

  /// Index into [Economy.dailyRewards] of today's reward.
  int get dailyRewardIndex {
    final completed = isDailyDone ? dailyStreak - 1 : dailyStreak;
    return completed % Economy.dailyRewards.length;
  }

  // Daily reminder

  bool get hasReminders => _reminders != null;

  /// Turns the reminder on or off. Returns false when the player does not
  /// allow notifications, and then it stays off.
  Future<bool> setReminder(bool value) async {
    final reminders = _reminders;
    if (reminders == null) return false;
    final isAllowed = !value || await reminders.requestPermission();
    if (isAllowed) {
      analytics.log('daily_reminder', {'on': '$value'});
      unawaited(_update(_save.copyWith(reminder: value)));
      await _planReminder();
    }
    return isAllowed;
  }

  /// True once after the player opened the game from a reminder.
  Future<bool> takeReminderTap() async => await _reminders?.takeTap() ?? false;

  /// The switch must not claim something that the phone no longer allows, for
  /// example after the save moved to a new phone.
  Future<void> _refreshReminder() async {
    final reminders = _reminders;
    if (reminders == null || !_save.reminder) return;
    if (!await reminders.isAllowed()) {
      await _update(_save.copyWith(reminder: false));
    }
    await _planReminder();
  }

  Future<void> _planReminder() async {
    final texts = lookupAppLocalizations(_locale);
    final times = ReminderPlan.times(
      _clock(),
      isDone: (at) => _dayKey(at.toUtc()) == _save.lastDaily,
    );
    await _reminders?.plan(texts.dailyReminder, [
      if (_save.reminder)
        for (final at in times)
          _keepsStreak(at)
              ? Reminder(
                  at: at,
                  title: texts.streak(_save.dailyStreak),
                  body: texts.keepStreak,
                )
              : Reminder(
                  at: at,
                  title: texts.dailyChallenge,
                  body: texts.dailyReady,
                ),
    ]);
  }

  bool _keepsStreak(DateTime at) =>
      _save.lastDaily == _dayKey(at.toUtc().subtract(const Duration(days: 1)));

  Locale get _locale =>
      GameLanguage.byCode(_save.language)?.locale ??
      basicLocaleListResolution(
        PlatformDispatcher.instance.locales,
        GameLanguage.locales,
      );

  // Levels

  static String _slot(Level level) =>
      level.kind == LevelKind.daily ? 'daily' : 'level';

  /// The unfinished attempt at [level], or null.
  SavedGame? gameOn(Level level) {
    final game = _games[_slot(level)];
    return game != null && game.isFor(level) ? game : null;
  }

  /// Remembers where the player is, so that leaving the level costs nothing.
  void saveGame(Level level, {required String steps, required int undosLeft}) =>
      _putGame(
        level,
        SavedGame(
          number: level.number,
          start: level.encode(),
          steps: steps,
          undosLeft: undosLeft,
          restarts: gameOn(level)?.restarts ?? 0,
        ),
      );

  void _putGame(Level level, SavedGame? game) {
    _games = {..._games}..remove(_slot(level));
    if (game != null) _games[_slot(level)] = game;
    unawaited(_store.saveGames(_games));
  }

  /// Records a win and pays for it.
  WinReward completeLevel(Level level, {required int moves}) {
    _putGame(level, null);
    if (level.kind == LevelKind.daily) return _completeDaily();
    final day = _dayKey(today);
    final reward = WinReward(
      coins: level.kind == LevelKind.hard
          ? Economy.coinsPerHardLevel
          : Economy.coinsPerLevel,
      firstWinBonus: _save.lastWin == day ? 0 : Economy.firstWinOfDayBonus,
    );
    final previous = _save.results[level.number];
    final isBest = previous == null || moves < previous.moves;
    _update(
      _save.copyWith(
        coins: _save.coins + reward.total,
        level: level.number >= _save.level ? level.number + 1 : null,
        lastWin: day,
        results: isBest
            ? {
                ..._save.results,
                level.number: LevelResult(
                  moves: moves,
                  stars: level.starsFor(moves),
                ),
              }
            : null,
      ),
    );
    return reward;
  }

  WinReward _completeDaily() {
    if (isDailyDone) return const WinReward(coins: 0);
    final streak = dailyStreak + 1;
    final reward = Economy.dailyRewards[dailyRewardIndex];
    final boosters = {..._save.boosters};
    reward.boosters.forEach(
      (booster, count) => boosters[booster] = (boosters[booster] ?? 0) + count,
    );
    _update(
      _save.copyWith(
        coins: _save.coins + reward.coins,
        boosters: boosters,
        lastDaily: _dayKey(today),
        dailyStreak: streak,
      ),
    );
    if (_save.reminder) unawaited(_planReminder());
    return WinReward(coins: reward.coins, boosters: reward.boosters);
  }

  /// Call when the player starts [level] over.
  void noteRestart(Level level) {
    _putGame(
      level,
      SavedGame(
        number: level.number,
        start: level.encode(),
        undosLeft: Economy.undosPerLevel,
        restarts: (gameOn(level)?.restarts ?? 0) + 1,
      ),
    );
    notifyListeners();
  }

  bool canSkip(Level level) =>
      level.kind != LevelKind.daily &&
      (gameOn(level)?.restarts ?? 0) >= Economy.restartsBeforeSkip;

  /// Moves past [level] without a result. Pay for it first.
  void skipLevel(Level level) {
    _putGame(level, null);
    if (level.number < _save.level) return;
    _update(_save.copyWith(level: level.number + 1));
  }

  // Boosters

  bool canPay(Booster booster) =>
      _save.boosterCount(booster) > 0 ||
      _save.coins >= Economy.prices[booster]!;

  /// Takes an owned booster, or else its price in coins. Returns false, and
  /// takes nothing, when the player has neither.
  bool pay(Booster booster) {
    if (!canPay(booster)) return false;
    final owned = _save.boosterCount(booster);
    _update(
      owned > 0
          ? _save.copyWith(boosters: {..._save.boosters, booster: owned - 1})
          : _save.copyWith(coins: _save.coins - Economy.prices[booster]!),
    );
    return true;
  }

  /// Shows an ad and adds one [booster] if it was watched to the end.
  Future<bool> watchForBooster(Booster booster) async {
    final isEarned = await _watch(switch (booster) {
      Booster.undo => RewardedPlacement.undo,
      Booster.tube => RewardedPlacement.tube,
      Booster.hint => RewardedPlacement.hint,
      Booster.skip => RewardedPlacement.skip,
    });
    if (isEarned) {
      final count = _save.boosterCount(booster) + 1;
      await _update(
        _save.copyWith(boosters: {..._save.boosters, booster: count}),
      );
    }
    return isEarned;
  }

  // Ads

  bool get isAdFree => _save.entitlements.isNotEmpty;

  bool get showsGameBanner =>
      ads.hasBanners &&
      !isAdFree &&
      _save.level >= MonetizationConfig.bannerFromLevel;

  Future<bool> _watch(RewardedPlacement placement) async {
    if (!ads.isRewardedReady) return false;
    final isEarned = await ads.showRewarded(placement);
    _adPolicy.noteRewarded();
    if (isEarned) {
      analytics.log('ad_reward_earned', {'placement': placement.name});
    }
    return isEarned;
  }

  /// Shows an ad and pays [reward] a second time.
  Future<bool> watchToDouble(WinReward reward) async {
    final isEarned = await _watch(RewardedPlacement.doubleCoins);
    if (isEarned) {
      await _update(_save.copyWith(coins: _save.coins + reward.total));
    }
    return isEarned;
  }

  int get coinAdsLeft => _save.lastCoinAd == _dayKey(today)
      ? math.max(0, Economy.coinAdsPerDay - _save.coinAds)
      : Economy.coinAdsPerDay;

  bool get canWatchForCoins => ads.isRewardedReady && coinAdsLeft > 0;

  Future<bool> watchForCoins() async {
    if (!canWatchForCoins) return false;
    final isEarned = await _watch(RewardedPlacement.freeCoins);
    if (isEarned) {
      await _update(
        _save.copyWith(
          coins: _save.coins + Economy.coinsPerAd,
          coinAds: Economy.coinAdsPerDay - coinAdsLeft + 1,
          lastCoinAd: _dayKey(today),
        ),
      );
    }
    return isEarned;
  }

  /// Shows an interstitial after a win when the rules allow one. Completes
  /// when it closes, with false when there was none.
  Future<bool> showInterstitialAfterWin(Level level) async {
    final wonLevel = level.kind == LevelKind.daily
        ? _save.level - 1
        : level.number;
    if (isAdFree ||
        !_adPolicy.allowsInterstitial(wonLevel: wonLevel) ||
        !ads.isInterstitialReady) {
      return false;
    }
    if (!await ads.showInterstitial('level_win')) return false;
    _adPolicy.noteInterstitial();
    await _update(_save.copyWith(interstitials: _save.interstitials + 1));
    return true;
  }

  // Real-money purchases

  bool get sellsNoAds => !isAdFree && store.priceOf(StoreProduct.noAds) != null;

  /// True when the No Ads offer should appear on its own. Counts as shown.
  bool takeNoAdsOffer() {
    final day = _dayKey(today);
    if (!sellsNoAds ||
        _save.interstitials < MonetizationConfig.noAdsOfferAfter ||
        _save.lastNoAdsOffer == day) {
      return false;
    }
    _update(_save.copyWith(lastNoAdsOffer: day));
    return true;
  }

  @override
  bool isGranted(String token) => _save.purchases.contains(token);

  @override
  Future<void> grant(
    StoreProduct product,
    String token, {
    required bool withCoins,
  }) {
    final purchases = [..._save.purchases, token];
    return _update(
      _save.copyWith(
        coins: withCoins ? _save.coins + product.coins : null,
        entitlements: product.isConsumable
            ? null
            : {..._save.entitlements, product.id},
        purchases: purchases.sublist(math.max(0, purchases.length - 30)),
      ),
    );
  }

  @override
  Set<StoreProduct> get entitlements => {
    for (final id in _save.entitlements) ?StoreProduct.byId(id),
  };

  @override
  Future<void> setEntitlements(Set<StoreProduct> products) => _update(
    _save.copyWith(entitlements: {for (final product in products) product.id}),
  );

  // Shop

  bool owns(Skin skin) => switch (skin.product) {
    null => skin.price == 0 || _save.owned.contains(skin.id),
    final product => _save.entitlements.contains(product.id),
  };

  bool isSelected(Skin skin) => switch (skin) {
    TubeStyle() => tubeStyle.id == skin.id,
    Backdrop() => backdrop.id == skin.id,
  };

  /// Buys [skin] if needed and puts it on. Returns false when the player
  /// cannot afford it.
  bool useSkin(Skin skin) {
    var next = _save;
    if (!owns(skin)) {
      if (skin.product != null || next.coins < skin.price) return false;
      next = next.copyWith(
        coins: next.coins - skin.price,
        owned: {...next.owned, skin.id},
      );
    }
    _update(switch (skin) {
      TubeStyle() => next.copyWith(tubeStyle: skin.id),
      Backdrop() => next.copyWith(backdrop: skin.id),
    });
    return true;
  }

  // Tips and settings

  void markTipSeen(String tip) {
    if (_save.seenTips.contains(tip)) return;
    _update(_save.copyWith(seenTips: {..._save.seenTips, tip}));
  }

  /// Asks for a rating once, right after a good moment.
  void maybeAskForReview({required Level level, required int stars}) {
    if (_save.reviewAsked ||
        level.kind == LevelKind.daily ||
        level.number < Economy.reviewAfterLevel ||
        stars < 2) {
      return;
    }
    _update(_save.copyWith(reviewAsked: true));
    unawaited(review.request());
  }

  void setSound(bool value) => _update(_save.copyWith(sound: value));
  void setHaptics(bool value) => _update(_save.copyWith(haptics: value));
  void setColorblind(bool value) => _update(_save.copyWith(colorblind: value));

  /// An empty [code] follows the language of the phone.
  void setLanguage(String code) {
    _update(_save.copyWith(language: code));
    if (_save.reminder) unawaited(_planReminder());
  }

  /// Completes when the change is stored on the device.
  Future<void> _update(SaveData next) {
    _save = next;
    _applySettings();
    notifyListeners();
    return _store.save(next);
  }

  void _applySettings() {
    ads.allowsForcedAds = !isAdFree;
    audio.enabled = _save.sound;
    haptics.enabled = _save.haptics;
  }
}

/// Gives widgets access to [AppState] and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({required AppState state, required super.child, super.key})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Access without subscribing to changes.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
