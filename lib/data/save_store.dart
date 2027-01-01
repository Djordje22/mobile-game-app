import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/saved_game.dart';
import 'save_data.dart';

abstract interface class SaveStore {
  Future<SaveData> load();
  Future<void> save(SaveData data);

  /// Levels in progress, by slot. They are stored apart from the save, which
  /// grows with every level and does not need to be written on every move.
  Future<Map<String, SavedGame>> loadGames();
  Future<void> saveGames(Map<String, SavedGame> games);
}

/// Stores the save as JSON. The previous save is kept as a backup, in case the
/// newest one cannot be read.
class PreferencesSaveStore implements SaveStore {
  PreferencesSaveStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _key = 'save';
  static const String _backupKey = 'save_backup';
  static const String _gamesKey = 'games';

  final SharedPreferencesAsync _preferences;
  String? _lastWritten;
  Future<void> _pending = Future.value();

  @override
  Future<SaveData> load() async {
    for (final key in [_key, _backupKey]) {
      final text = await _preferences.getString(key);
      final data = _parse(text);
      if (data != null) {
        _lastWritten = text;
        return data;
      }
    }
    return const SaveData();
  }

  /// Writes are chained so that a slow older write can never win.
  @override
  Future<void> save(SaveData data) {
    final text = jsonEncode(data.toJson());
    return _pending = _pending.then((_) async {
      final previous = _lastWritten;
      if (previous == text) return;
      if (previous != null) await _preferences.setString(_backupKey, previous);
      await _preferences.setString(_key, text);
      _lastWritten = text;
    });
  }

  @override
  Future<Map<String, SavedGame>> loadGames() async {
    final json = _decode(await _preferences.getString(_gamesKey));
    return {
      for (final MapEntry(:key, :value) in (json ?? const {}).entries)
        key: ?SavedGame.fromJson(value),
    };
  }

  @override
  Future<void> saveGames(Map<String, SavedGame> games) {
    final text = jsonEncode(games);
    return _pending = _pending.then(
      (_) => _preferences.setString(_gamesKey, text),
    );
  }

  static SaveData? _parse(String? text) {
    final json = _decode(text);
    return json == null ? null : SaveData.fromJson(json);
  }

  static Map<String, Object?>? _decode(String? text) {
    if (text == null) return null;
    try {
      final json = jsonDecode(text);
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null;
    }
  }
}

/// Keeps the save in memory. For tests.
class MemorySaveStore implements SaveStore {
  MemorySaveStore([this.data = const SaveData()]);

  SaveData data;
  Map<String, SavedGame> games = const {};

  @override
  Future<SaveData> load() async => data;

  @override
  Future<Map<String, SavedGame>> loadGames() async => games;

  @override
  Future<void> saveGames(Map<String, SavedGame> games) async =>
      this.games = games;

  @override
  Future<void> save(SaveData data) async => this.data = data;
}
