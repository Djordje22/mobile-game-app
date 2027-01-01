// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get play => 'Spielen';

  @override
  String level(int number) {
    return 'Level $number';
  }

  @override
  String get hard => 'Schwer';

  @override
  String get shop => 'Shop';

  @override
  String get dailyChallenge => 'Tagesrätsel';

  @override
  String get dailyReady => 'Ein neues Rätsel ist da';

  @override
  String get dailyDone => 'Für heute geschafft. Bis morgen!';

  @override
  String get dailyReminder => 'Tägliche Erinnerung';

  @override
  String get dailyReminderHint =>
      'Abends, wenn das Rätsel des Tages noch wartet';

  @override
  String get keepStreak => 'Löse das heutige Rätsel, um deine Serie zu halten';

  @override
  String get allowNotifications =>
      'Erlaube Mitteilungen für Gluggle in den Einstellungen deines Handys';

  @override
  String get dailyIntro =>
      'Jeden Tag ein neues Rätsel. Komm täglich wieder für größere Belohnungen.';

  @override
  String day(int number) {
    return 'Tag $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Tage in Folge',
      one: '$countString Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Zurück';

  @override
  String get restart => 'Neustart';

  @override
  String get addTube => 'Röhrchen';

  @override
  String get hint => 'Tipp';

  @override
  String get skip => 'Weiter';

  @override
  String get levelComplete => 'Level geschafft!';

  @override
  String get dailyComplete => 'Tagesrätsel gelöst!';

  @override
  String get firstWin => 'Erster Sieg heute';

  @override
  String get next => 'Weiter';

  @override
  String get home => 'Startseite';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Züge',
      one: '$countString Zug',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'Sackgasse!';

  @override
  String get stuckBody =>
      'So geht es nicht weiter. Nimm ein weiteres Röhrchen oder geh zurück.';

  @override
  String get extraTube => 'Extra-Röhrchen';

  @override
  String get undoMove => 'Zug zurücknehmen';

  @override
  String get restartLevel => 'Level neu starten';

  @override
  String get skipLevel => 'Level überspringen';

  @override
  String get noHint => 'Von hier gibt es keine Lösung. Nimm Züge zurück.';

  @override
  String get notEnoughTitle => 'Zu wenig Münzen';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Du brauchst $priceString Münzen. Gewinne Level und löse das Tagesrätsel, um mehr zu verdienen.';
  }

  @override
  String get getCoins => 'Münzen holen';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Schließen';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString-mal zurück';
  }

  @override
  String get undoBody => 'Nimm deine letzten Züge in diesem Level zurück.';

  @override
  String get tubeBody => 'Ein leeres Röhrchen mehr für dieses Level.';

  @override
  String get hintBody => 'Sieh den besten nächsten Zug.';

  @override
  String get skipBody => 'Direkt zum nächsten Level.';

  @override
  String get free => 'Gratis';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$priceString Münzen zahlen';
  }

  @override
  String get doubleCoins => 'Münzen verdoppeln';

  @override
  String get noAdsTitle => 'Ohne Werbung spielen';

  @override
  String get noAdsBody =>
      'Keine Banner und keine Werbung zwischen Leveln, für immer. Freiwillige Videos mit Belohnung bleiben.';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get bestValue => 'Bestes Angebot';

  @override
  String get offerNoAds => 'Keine Banner oder Pop-up-Werbung';

  @override
  String get offerTheme => 'Aurora-Röhrchen und Hintergrund';

  @override
  String get noAds => 'Keine Werbung';

  @override
  String get noAdsBundle => 'Paket ohne Werbung';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Münzen',
      one: '$countString Münze',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Münzen';

  @override
  String get watchForCoins => 'Video ansehen und Münzen erhalten';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Heute noch $countString';
  }

  @override
  String get inBundle => 'Im Paket';

  @override
  String get thanksNoAds => 'Danke! Die Werbung ist weg.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Danke! Die Werbung ist weg, und du hast $coinsString Münzen und Aurora erhalten.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Danke! Du hast $coinsString Münzen erhalten.';
  }

  @override
  String get purchasePending =>
      'Deine Zahlung steht noch aus. Du erhältst deinen Kauf, sobald sie durch ist.';

  @override
  String get purchaseFailed =>
      'Der Kauf hat nicht geklappt. Versuch es später noch einmal.';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get restoreDone => 'Deine Käufe sind aktuell';

  @override
  String get restoreFailed =>
      'Google Play antwortet nicht. Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get privacyChoices => 'Datenschutz-Optionen';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get previewStore => 'Vorschau: Käufe sind simuliert und kostenlos.';

  @override
  String get tubes => 'Röhrchen';

  @override
  String get backgrounds => 'Hintergründe';

  @override
  String get inUse => 'Aktiv';

  @override
  String get use => 'Nutzen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get sound => 'Ton';

  @override
  String get haptics => 'Vibration';

  @override
  String get colorblind => 'Farbsymbole';

  @override
  String get colorblindHint => 'Zeigt auf jeder Farbe ein anderes Symbol';

  @override
  String get language => 'Sprache';

  @override
  String get automatic => 'Automatisch';

  @override
  String version(String name) {
    return 'Version $name';
  }

  @override
  String get tutorialPick => 'Tippe auf ein Röhrchen';

  @override
  String get tutorialPour => 'Tippe jetzt auf das Ziel';

  @override
  String get tutorialGoal => 'Fülle jedes Röhrchen mit einer Farbe';

  @override
  String get tipUndo => 'Vertan? „Zurück“ macht es rückgängig';

  @override
  String get tipHint => 'Hilfe nötig? „Tipp“ zeigt den nächsten Zug';

  @override
  String get tipHard => 'Schweres Level: mehr Farben, mehr Münzen!';

  @override
  String get tipTube => 'Kein Platz? Nimm ein Extra-Röhrchen';

  @override
  String get tipHidden =>
      'Gieß die obere Farbe ab, um zu sehen, was unter ? steckt';

  @override
  String get updateTitle => 'Neue Version!';

  @override
  String updateVersion(String name) {
    return 'Version $name ist da';
  }

  @override
  String get updateBodyPlain => 'Eine neue Version des Spiels ist da.';

  @override
  String get updateNow => 'Aktualisieren';

  @override
  String get updateLater => 'Später';

  @override
  String get updateDownloading => 'Wird geladen…';

  @override
  String get updateInstall => 'Installieren';

  @override
  String get updateInstallHint =>
      'Android fragt noch einmal nach. Öffne danach das Spiel wieder. Dein Fortschritt bleibt erhalten.';

  @override
  String get updatePermission => 'Einstellungen öffnen';

  @override
  String get updatePermissionHint =>
      'Erlaube Gluggle, Updates zu installieren, und komm dann zurück. Das ist nur einmal nötig.';

  @override
  String get updateFailed =>
      'Der Download hat nicht geklappt. Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get updateRetry => 'Noch einmal';

  @override
  String get updateRequired =>
      'Diese Version ist zu alt. Bitte aktualisiere, um weiterzuspielen.';

  @override
  String get checkUpdates => 'Nach Updates suchen';

  @override
  String get checking => 'Wird geprüft…';

  @override
  String get upToDate => 'Du hast die neueste Version';

  @override
  String get skinClassic => 'Klassisch';

  @override
  String get skinLab => 'Labor';

  @override
  String get skinCandy => 'Bonbon';

  @override
  String get skinRoyal => 'Königlich';

  @override
  String get skinSky => 'Himmel';

  @override
  String get skinPeach => 'Pfirsich';

  @override
  String get skinMint => 'Minze';

  @override
  String get skinLavender => 'Lavendel';

  @override
  String get skinSea => 'Tiefsee';

  @override
  String get skinNight => 'Nacht';
}
