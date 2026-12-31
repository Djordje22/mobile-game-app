/// Best result on one level.
class LevelResult {
  const LevelResult({required this.moves, required this.stars});

  final int moves;
  final int stars;

  List<int> toJson() => [moves, stars];

  static LevelResult? fromJson(Object? json) => switch (json) {
    [final int moves, final int stars] => LevelResult(
      moves: moves,
      stars: stars,
    ),
    _ => null,
  };
}

/// Everything the game remembers. Missing or malformed fields fall back to
/// their defaults, so an app update can never reject an older save.
class SaveData {
  const SaveData({
    this.level = 1,
    this.coins = 0,
    this.results = const {},
    this.sound = true,
    this.haptics = true,
    this.colorblind = false,
    this.lastDaily = '',
  });

  static const int version = 1;

  /// The level the Play button opens.
  final int level;
  final int coins;
  final Map<int, LevelResult> results;
  final bool sound;
  final bool haptics;
  final bool colorblind;

  /// UTC date of the last completed Daily Challenge, as `yyyy-mm-dd`.
  final String lastDaily;

  int get totalStars => results.values.fold(0, (sum, r) => sum + r.stars);

  SaveData copyWith({
    int? level,
    int? coins,
    Map<int, LevelResult>? results,
    bool? sound,
    bool? haptics,
    bool? colorblind,
    String? lastDaily,
  }) => SaveData(
    level: level ?? this.level,
    coins: coins ?? this.coins,
    results: results ?? this.results,
    sound: sound ?? this.sound,
    haptics: haptics ?? this.haptics,
    colorblind: colorblind ?? this.colorblind,
    lastDaily: lastDaily ?? this.lastDaily,
  );

  Map<String, Object?> toJson() => {
    'version': version,
    'level': level,
    'coins': coins,
    'results': {
      for (final entry in results.entries) '${entry.key}': entry.value.toJson(),
    },
    'sound': sound,
    'haptics': haptics,
    'colorblind': colorblind,
    'lastDaily': lastDaily,
  };

  static SaveData fromJson(Map<String, Object?> json) {
    const defaults = SaveData();
    T read<T>(String key, T fallback) {
      final value = json[key];
      return value is T ? value : fallback;
    }

    final results = <int, LevelResult>{};
    if (json['results'] case final Map<String, Object?> raw) {
      raw.forEach((key, value) {
        final number = int.tryParse(key);
        final result = LevelResult.fromJson(value);
        if (number != null && result != null) results[number] = result;
      });
    }
    final level = read('level', defaults.level);
    final coins = read('coins', defaults.coins);
    return SaveData(
      level: level < 1 ? 1 : level,
      coins: coins < 0 ? 0 : coins,
      results: results,
      sound: read('sound', defaults.sound),
      haptics: read('haptics', defaults.haptics),
      colorblind: read('colorblind', defaults.colorblind),
      lastDaily: read('lastDaily', defaults.lastDaily),
    );
  }
}
