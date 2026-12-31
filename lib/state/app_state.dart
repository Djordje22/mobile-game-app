import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';
import '../config/economy.dart';
import '../data/level_repository.dart';
import '../data/save_data.dart';
import '../data/save_store.dart';
import '../game/level.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';
import '../services/review_service.dart';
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
}

/// Progress, settings and services shared by all screens.
class AppState extends ChangeNotifier {
  AppState({
    required this.levels,
    required this._store,
    required this._save,
    this.versionName = '',
    AudioService? audio,
    HapticsService? haptics,
    UpdateController? updates,
    this.review = const ReviewService(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       audio = audio ?? AudioService(),
       haptics = haptics ?? HapticsService(),
       updates = updates ?? UpdateController(currentVersionCode: 0) {
    _applySettings();
  }

  static Future<AppState> load() async {
    final store = PreferencesSaveStore();
    final (levels, save, package) = await (
      LevelRepository.load(),
      store.load(),
      PackageInfo.fromPlatform(),
    ).wait;
    final state = AppState(
      levels: levels,
      store: store,
      save: save.copyWith(
        level: AppConfig.startLevel > 0 ? AppConfig.startLevel : null,
        coins: AppConfig.startCoins > 0 ? AppConfig.startCoins : null,
      ),
      versionName: package.version,
      updates: UpdateController(
        currentVersionCode: int.tryParse(package.buildNumber) ?? 0,
        backend: UpdateBackend.forThisBuild(),
      ),
    );
    // Neither of these may delay the first screen.
    unawaited(state.audio.load());
    unawaited(state.updates.check());
    return state;
  }

  final LevelRepository levels;
  final AudioService audio;
  final HapticsService haptics;
  final ReviewService review;
  final UpdateController updates;
  final String versionName;
  final SaveStore _store;
  final DateTime Function() _clock;
  SaveData _save;

  /// Restarts per level since the app started. Skip Level unlocks from it.
  final Map<int, int> _restarts = {};

  SaveData get save => _save;
  TubeStyle get tubeStyle => TubeStyle.byId(_save.tubeStyle).on(backdrop);
  Backdrop get backdrop => Backdrop.byId(_save.backdrop);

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

  // Levels

  /// Records a win and pays for it.
  WinReward completeLevel(Level level, {required int moves}) {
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
    _restarts.remove(level.number);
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
    return WinReward(coins: reward.coins, boosters: reward.boosters);
  }

  void noteRestart(Level level) {
    _restarts[level.number] = (_restarts[level.number] ?? 0) + 1;
    notifyListeners();
  }

  bool canSkip(Level level) =>
      level.kind != LevelKind.daily &&
      (_restarts[level.number] ?? 0) >= Economy.restartsBeforeSkip;

  /// Moves past [level] without a result. Pay for it first.
  void skipLevel(Level level) {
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

  // Shop

  bool owns(Skin skin) => skin.price == 0 || _save.owned.contains(skin.id);

  bool isSelected(Skin skin) => switch (skin) {
    TubeStyle() => tubeStyle.id == skin.id,
    Backdrop() => backdrop.id == skin.id,
  };

  /// Buys [skin] if needed and puts it on. Returns false when the player
  /// cannot afford it.
  bool useSkin(Skin skin) {
    var next = _save;
    if (!owns(skin)) {
      if (next.coins < skin.price) return false;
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

  void _update(SaveData next) {
    _save = next;
    _applySettings();
    notifyListeners();
    unawaited(_store.save(next));
  }

  void _applySettings() {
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
