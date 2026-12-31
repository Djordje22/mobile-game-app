import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'save_data.dart';

abstract interface class SaveStore {
  Future<SaveData> load();
  Future<void> save(SaveData data);
}

/// Stores the save as JSON. The previous save is kept as a backup, in case the
/// newest one cannot be read.
class PreferencesSaveStore implements SaveStore {
  PreferencesSaveStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _key = 'save';
  static const String _backupKey = 'save_backup';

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

  static SaveData? _parse(String? text) {
    if (text == null) return null;
    try {
      final json = jsonDecode(text);
      return json is Map<String, Object?> ? SaveData.fromJson(json) : null;
    } on FormatException {
      return null;
    }
  }
}

/// Keeps the save in memory. For tests.
class MemorySaveStore implements SaveStore {
  MemorySaveStore([this.data = const SaveData()]);

  SaveData data;

  @override
  Future<SaveData> load() async => data;

  @override
  Future<void> save(SaveData data) async => this.data = data;
}
