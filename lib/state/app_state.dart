import 'dart:async';

import 'package:flutter/widgets.dart';

import '../config/app_config.dart';
import '../config/feature_flags.dart';
import '../data/level_repository.dart';
import '../data/save_data.dart';
import '../data/save_store.dart';
import '../game/level.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';

/// Progress, settings and services shared by all screens.
class AppState extends ChangeNotifier {
  AppState({
    required this.levels,
    required this._store,
    required this._save,
    AudioService? audio,
    HapticsService? haptics,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       audio = audio ?? AudioService(),
       haptics = haptics ?? HapticsService() {
    _applySettings();
  }

  static Future<AppState> load() async {
    final store = PreferencesSaveStore();
    final (levels, save) = await (LevelRepository.load(), store.load()).wait;
    final state = AppState(
      levels: levels,
      store: store,
      save: AppConfig.startLevel > 0
          ? save.copyWith(level: AppConfig.startLevel)
          : save,
    );
    // Sounds may finish loading after the first screen is up.
    unawaited(state.audio.load());
    return state;
  }

  final LevelRepository levels;
  final AudioService audio;
  final HapticsService haptics;
  final SaveStore _store;
  final DateTime Function() _clock;
  SaveData _save;

  SaveData get save => _save;

  DateTime get today => _clock().toUtc();
  String get _todayKey => today.toIso8601String().substring(0, 10);
  bool get isDailyDone => _save.lastDaily == _todayKey;

  /// Coins a win on [level] pays.
  int rewardFor(Level level) => switch (level.kind) {
    LevelKind.daily => isDailyDone ? 0 : GameRules.coinsPerDaily,
    LevelKind.hard => GameRules.coinsPerHardLevel,
    _ => GameRules.coinsPerLevel,
  };

  /// Records a win and returns the coins earned.
  int completeLevel(Level level, {required int moves}) {
    final reward = rewardFor(level);
    if (level.kind == LevelKind.daily) {
      _update(
        _save.copyWith(coins: _save.coins + reward, lastDaily: _todayKey),
      );
      return reward;
    }
    final stars = level.starsFor(moves);
    final previous = _save.results[level.number];
    final isBest = previous == null || moves < previous.moves;
    _update(
      _save.copyWith(
        coins: _save.coins + reward,
        level: level.number >= _save.level ? level.number + 1 : null,
        results: isBest
            ? {
                ..._save.results,
                level.number: LevelResult(moves: moves, stars: stars),
              }
            : null,
      ),
    );
    return reward;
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
