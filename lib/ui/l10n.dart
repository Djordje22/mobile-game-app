import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../config/economy.dart';
import '../l10n/app_localizations.dart';
import '../store/products.dart';
import 'theme/skins.dart';

export '../l10n/app_localizations.dart';

extension LocalizedContext on BuildContext {
  /// All text of the game, in the player's language. Edit `lib/l10n/*.arb`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Languages the player can pick.
enum GameLanguage {
  english('en', 'English'),
  german('de', 'Deutsch'),
  spanish('es', 'Español'),
  french('fr', 'Français'),
  indonesian('id', 'Bahasa Indonesia'),
  italian('it', 'Italiano'),
  portuguese('pt', 'Português'),
  // Flutter's own Serbian texts are Cyrillic without the script code.
  serbian('sr', 'Srpski', script: 'Latn'),
  turkish('tr', 'Türkçe');

  const GameLanguage(this.code, this.nativeName, {this.script});

  /// Stored in the save. Never change.
  final String code;
  final String nativeName;
  final String? script;

  Locale get locale =>
      Locale.fromSubtags(languageCode: code, scriptCode: script);

  /// English comes first: it is used when no language of the phone matches.
  static final List<Locale> locales = [
    for (final language in values) language.locale,
  ];

  /// Null means "use the language of the phone".
  static GameLanguage? byCode(String code) =>
      values.where((language) => language.code == code).firstOrNull;
}

/// Text that depends on a game object.
extension GameTexts on AppLocalizations {
  /// 18000 as "18,000", "18.000" or "18 000".
  String number(int value) =>
      NumberFormat.decimalPattern(localeName).format(value);

  String booster(Booster booster) => switch (booster) {
    Booster.undo => undo,
    Booster.tube => addTube,
    Booster.hint => hint,
    Booster.skip => skip,
  };

  String boosterTitle(Booster booster) => switch (booster) {
    Booster.undo => moreUndos(Economy.undosPerLevel),
    Booster.tube => extraTube,
    Booster.hint => hint,
    Booster.skip => skipLevel,
  };

  String boosterBody(Booster booster) => switch (booster) {
    Booster.undo => undoBody,
    Booster.tube => tubeBody,
    Booster.hint => hintBody,
    Booster.skip => skipBody,
  };

  String product(StoreProduct product) => switch (product) {
    StoreProduct.noAds => noAds,
    StoreProduct.noAdsBundle => noAdsBundle,
    _ => coinCount(product.coins),
  };

  String purchaseDone(StoreProduct product) => switch (product) {
    StoreProduct.noAds => thanksNoAds,
    StoreProduct.noAdsBundle => thanksBundle(product.coins),
    _ => thanksCoins(product.coins),
  };

  /// Names like "Neon" are the same everywhere and stay as they are.
  String skin(Skin skin) => switch (skin.id) {
    'tube_classic' => skinClassic,
    'tube_beaker' => skinLab,
    'tube_candy' => skinCandy,
    'tube_gold' => skinRoyal,
    'bg_sky' => skinSky,
    'bg_peach' => skinPeach,
    'bg_mint' => skinMint,
    'bg_lavender' => skinLavender,
    'bg_ocean' => skinSea,
    'bg_night' => skinNight,
    _ => skin.name,
  };
}
