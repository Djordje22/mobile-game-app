import '../config/economy.dart';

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
///
/// Dates are UTC days, written as `yyyy-mm-dd`.
class SaveData {
  const SaveData({
    this.level = 1,
    this.coins = Economy.startCoins,
    this.results = const {},
    this.boosters = Economy.startBoosters,
    this.sound = true,
    this.haptics = true,
    this.colorblind = false,
    this.language = '',
    this.reminder = false,
    this.lastDaily = '',
    this.dailyStreak = 0,
    this.lastWin = '',
    this.owned = const {},
    this.tubeStyle = '',
    this.backdrop = '',
    this.seenTips = const {},
    this.reviewAsked = false,
    this.sessions = 0,
    this.interstitials = 0,
    this.lastNoAdsOffer = '',
    this.lastCoinAd = '',
    this.coinAds = 0,
    this.entitlements = const {},
    this.purchases = const [],
  });

  static const int version = 3;

  /// The level the Play button opens.
  final int level;
  final int coins;
  final Map<int, LevelResult> results;

  /// Boosters the player owns, used before coins.
  final Map<Booster, int> boosters;
  final bool sound;
  final bool haptics;
  final bool colorblind;

  /// Code of the chosen language. Empty means the language of the phone.
  final String language;

  /// Whether the player wants the daily reminder.
  final bool reminder;

  /// Day of the last completed Daily Challenge.
  final String lastDaily;

  /// Days in a row up to [lastDaily].
  final int dailyStreak;

  /// Day of the last level win, for the first-win bonus.
  final String lastWin;

  /// Ids of bought tube styles and backgrounds.
  final Set<String> owned;

  /// Selected look. Empty means the free default.
  final String tubeStyle;
  final String backdrop;

  /// Contextual tips that were already shown.
  final Set<String> seenTips;
  final bool reviewAsked;

  /// How often the game was started.
  final int sessions;

  /// Interstitials shown so far.
  final int interstitials;

  /// Day the No Ads offer last appeared on its own.
  final String lastNoAdsOffer;

  /// Day of the last ad watched for coins, and how many that day.
  final String lastCoinAd;
  final int coinAds;

  /// Ids of store products the player owns forever.
  final Set<String> entitlements;

  /// Tokens of the latest purchases that were paid out, oldest first.
  final List<String> purchases;

  int boosterCount(Booster booster) => boosters[booster] ?? 0;

  SaveData copyWith({
    int? level,
    int? coins,
    Map<int, LevelResult>? results,
    Map<Booster, int>? boosters,
    bool? sound,
    bool? haptics,
    bool? colorblind,
    String? language,
    bool? reminder,
    String? lastDaily,
    int? dailyStreak,
    String? lastWin,
    Set<String>? owned,
    String? tubeStyle,
    String? backdrop,
    Set<String>? seenTips,
    bool? reviewAsked,
    int? sessions,
    int? interstitials,
    String? lastNoAdsOffer,
    String? lastCoinAd,
    int? coinAds,
    Set<String>? entitlements,
    List<String>? purchases,
  }) => SaveData(
    level: level ?? this.level,
    coins: coins ?? this.coins,
    results: results ?? this.results,
    boosters: boosters ?? this.boosters,
    sound: sound ?? this.sound,
    haptics: haptics ?? this.haptics,
    colorblind: colorblind ?? this.colorblind,
    language: language ?? this.language,
    reminder: reminder ?? this.reminder,
    lastDaily: lastDaily ?? this.lastDaily,
    dailyStreak: dailyStreak ?? this.dailyStreak,
    lastWin: lastWin ?? this.lastWin,
    owned: owned ?? this.owned,
    tubeStyle: tubeStyle ?? this.tubeStyle,
    backdrop: backdrop ?? this.backdrop,
    seenTips: seenTips ?? this.seenTips,
    reviewAsked: reviewAsked ?? this.reviewAsked,
    sessions: sessions ?? this.sessions,
    interstitials: interstitials ?? this.interstitials,
    lastNoAdsOffer: lastNoAdsOffer ?? this.lastNoAdsOffer,
    lastCoinAd: lastCoinAd ?? this.lastCoinAd,
    coinAds: coinAds ?? this.coinAds,
    entitlements: entitlements ?? this.entitlements,
    purchases: purchases ?? this.purchases,
  );

  Map<String, Object?> toJson() => {
    'version': version,
    'level': level,
    'coins': coins,
    'results': {
      for (final entry in results.entries) '${entry.key}': entry.value.toJson(),
    },
    'boosters': {
      for (final entry in boosters.entries) entry.key.name: entry.value,
    },
    'sound': sound,
    'haptics': haptics,
    'colorblind': colorblind,
    'language': language,
    'reminder': reminder,
    'lastDaily': lastDaily,
    'dailyStreak': dailyStreak,
    'lastWin': lastWin,
    'owned': owned.toList(),
    'tubeStyle': tubeStyle,
    'backdrop': backdrop,
    'seenTips': seenTips.toList(),
    'reviewAsked': reviewAsked,
    'sessions': sessions,
    'interstitials': interstitials,
    'lastNoAdsOffer': lastNoAdsOffer,
    'lastCoinAd': lastCoinAd,
    'coinAds': coinAds,
    'entitlements': entitlements.toList(),
    'purchases': purchases,
  };

  static SaveData fromJson(Map<String, Object?> json) {
    const defaults = SaveData();
    T read<T>(String key, T fallback) {
      final value = json[key];
      return value is T ? value : fallback;
    }

    int count(String key, int fallback, {int min = 0}) {
      final value = read(key, fallback);
      return value < min ? min : value;
    }

    Set<String> strings(String key) => switch (json[key]) {
      final List<Object?> items => items.whereType<String>().toSet(),
      _ => const {},
    };

    final results = <int, LevelResult>{};
    if (json['results'] case final Map<String, Object?> raw) {
      raw.forEach((key, value) {
        final number = int.tryParse(key);
        final result = LevelResult.fromJson(value);
        if (number != null && result != null) results[number] = result;
      });
    }
    var boosters = defaults.boosters;
    if (json['boosters'] case final Map<String, Object?> raw) {
      boosters = {
        for (final booster in Booster.values)
          if (raw[booster.name] case final int owned when owned > 0)
            booster: owned,
      };
    }
    return SaveData(
      level: count('level', defaults.level, min: 1),
      coins: count('coins', defaults.coins),
      results: results,
      boosters: boosters,
      sound: read('sound', defaults.sound),
      haptics: read('haptics', defaults.haptics),
      colorblind: read('colorblind', defaults.colorblind),
      language: read('language', defaults.language),
      reminder: read('reminder', defaults.reminder),
      lastDaily: read('lastDaily', defaults.lastDaily),
      dailyStreak: count('dailyStreak', defaults.dailyStreak),
      lastWin: read('lastWin', defaults.lastWin),
      owned: strings('owned'),
      tubeStyle: read('tubeStyle', defaults.tubeStyle),
      backdrop: read('backdrop', defaults.backdrop),
      seenTips: strings('seenTips'),
      reviewAsked: read('reviewAsked', defaults.reviewAsked),
      sessions: count('sessions', defaults.sessions),
      interstitials: count('interstitials', defaults.interstitials),
      lastNoAdsOffer: read('lastNoAdsOffer', defaults.lastNoAdsOffer),
      lastCoinAd: read('lastCoinAd', defaults.lastCoinAd),
      coinAds: count('coinAds', defaults.coinAds),
      entitlements: strings('entitlements'),
      purchases: strings('purchases').toList(),
    );
  }
}
