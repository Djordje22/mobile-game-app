// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get play => 'Igraj';

  @override
  String level(int number) {
    return 'Nivo $number';
  }

  @override
  String get hard => 'Teško';

  @override
  String get shop => 'Prodavnica';

  @override
  String get dailyChallenge => 'Dnevni izazov';

  @override
  String get dailyReady => 'Nova zagonetka je spremna';

  @override
  String get dailyDone => 'Gotovo za danas. Vrati se sutra!';

  @override
  String get dailyReminder => 'Dnevni podsetnik';

  @override
  String get dailyReminderHint => 'Uveče, ako te dnevna zagonetka još čeka';

  @override
  String get keepStreak => 'Reši današnju zagonetku i nastavi niz';

  @override
  String get allowNotifications =>
      'Dozvoli obaveštenja za Gluggle u podešavanjima telefona';

  @override
  String get dailyIntro =>
      'Svakog dana nova zagonetka. Dolazi svaki dan za veće nagrade.';

  @override
  String day(int number) {
    return 'Dan $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dana zaredom',
      few: '$countString dana zaredom',
      one: '$countString dan zaredom',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Vrati';

  @override
  String get restart => 'Ponovo';

  @override
  String get addTube => 'Epruveta';

  @override
  String get hint => 'Pomoć';

  @override
  String get skip => 'Preskoči';

  @override
  String get levelComplete => 'Nivo pređen!';

  @override
  String get dailyComplete => 'Izazov rešen!';

  @override
  String get firstWin => 'Prva pobeda danas';

  @override
  String get next => 'Dalje';

  @override
  String get home => 'Početna';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString poteza',
      few: '$countString poteza',
      one: '$countString potez',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'Nema izlaza!';

  @override
  String get stuckBody =>
      'Ova pozicija nema rešenje. Uzmi još jednu epruvetu ili vrati potez.';

  @override
  String get extraTube => 'Dodatna epruveta';

  @override
  String get undoMove => 'Vrati potez';

  @override
  String get restartLevel => 'Kreni ponovo';

  @override
  String get skipLevel => 'Preskoči nivo';

  @override
  String get noHint => 'Odavde nema rešenja. Vrati potez.';

  @override
  String get notEnoughTitle => 'Nemaš dovoljno novčića';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Treba ti $priceString novčića. Prelazi nivoe i igraj dnevni izazov da zaradiš još.';
  }

  @override
  String get getCoins => 'Uzmi novčiće';

  @override
  String get ok => 'U redu';

  @override
  String get close => 'Zatvori';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Još $countString vraćanja';
  }

  @override
  String get undoBody => 'Vrati poslednje poteze u ovom nivou.';

  @override
  String get tubeBody => 'Još jedna prazna epruveta za ovaj nivo.';

  @override
  String get hintBody => 'Pogledaj najbolji sledeći potez.';

  @override
  String get skipBody => 'Idi pravo na sledeći nivo.';

  @override
  String get free => 'Besplatno';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Plati $priceString novčića';
  }

  @override
  String get doubleCoins => 'Dupliraj novčiće';

  @override
  String get noAdsTitle => 'Igraj bez reklama';

  @override
  String get noAdsBody =>
      'Bez banera i reklama između nivoa, zauvek. Ostaju samo snimci koje biraš za nagradu.';

  @override
  String get notNow => 'Ne sada';

  @override
  String get bestValue => 'Najbolja ponuda';

  @override
  String get offerNoAds => 'Bez banera i iskačućih reklama';

  @override
  String get offerTheme => 'Aurora epruvete i pozadina';

  @override
  String get noAds => 'Bez reklama';

  @override
  String get noAdsBundle => 'Paket bez reklama';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString novčića',
      few: '$countString novčića',
      one: '$countString novčić',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Novčići';

  @override
  String get watchForCoins => 'Pogledaj video za besplatne novčiće';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Još $countString danas';
  }

  @override
  String get inBundle => 'U paketu';

  @override
  String get thanksNoAds => 'Hvala! Reklama više nema.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Hvala! Reklama više nema, a stiglo ti je i $coinsString novčića i Aurora izgled.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Hvala! Stiglo ti je $coinsString novčića.';
  }

  @override
  String get purchasePending =>
      'Plaćanje je još u toku. Kupovina stiže čim plaćanje prođe.';

  @override
  String get purchaseFailed => 'Kupovina nije uspela. Pokušaj ponovo kasnije.';

  @override
  String get restorePurchases => 'Vrati kupovine';

  @override
  String get restoreDone => 'Tvoje kupovine su ažurne';

  @override
  String get restoreFailed =>
      'Google Play se ne javlja. Proveri internet i pokušaj ponovo.';

  @override
  String get privacyChoices => 'Izbor privatnosti';

  @override
  String get privacyPolicy => 'Politika privatnosti';

  @override
  String get previewStore =>
      'Probna verzija: kupovine su simulirane i besplatne.';

  @override
  String get tubes => 'Epruvete';

  @override
  String get backgrounds => 'Pozadine';

  @override
  String get inUse => 'U upotrebi';

  @override
  String get use => 'Koristi';

  @override
  String get settings => 'Podešavanja';

  @override
  String get sound => 'Zvuk';

  @override
  String get haptics => 'Vibracija';

  @override
  String get colorblind => 'Simboli boja';

  @override
  String get colorblindHint => 'Prikazuje poseban simbol na svakoj boji';

  @override
  String get language => 'Jezik';

  @override
  String get automatic => 'Automatski';

  @override
  String version(String name) {
    return 'Verzija $name';
  }

  @override
  String get tutorialPick => 'Dodirni epruvetu da je podigneš';

  @override
  String get tutorialPour => 'Sada dodirni epruvetu u koju sipaš';

  @override
  String get tutorialGoal => 'Napuni svaku epruvetu jednom bojom';

  @override
  String get tipUndo => 'Greška? Vrati potez';

  @override
  String get tipHint => 'Zapelo je? Pomoć pokazuje sledeći potez';

  @override
  String get tipHard => 'Težak nivo: više boja, više novčića!';

  @override
  String get tipTube => 'Nemaš mesta? Dodaj epruvetu';

  @override
  String get tipHidden => 'Odlij gornju boju da vidiš šta je ispod ?';

  @override
  String get updateTitle => 'Nova verzija!';

  @override
  String updateVersion(String name) {
    return 'Verzija $name je spremna';
  }

  @override
  String get updateBodyPlain => 'Nova verzija igre je spremna.';

  @override
  String get updateNow => 'Ažuriraj';

  @override
  String get updateLater => 'Kasnije';

  @override
  String get updateDownloading => 'Preuzimanje…';

  @override
  String get updateInstall => 'Instaliraj';

  @override
  String get updateInstallHint =>
      'Android će tražiti potvrdu. Zatim ponovo otvori igru. Tvoj napredak je sačuvan.';

  @override
  String get updatePermission => 'Otvori podešavanja';

  @override
  String get updatePermissionHint =>
      'Dozvoli da Gluggle instalira nove verzije, pa se vrati ovde. To radiš samo jednom.';

  @override
  String get updateFailed =>
      'Preuzimanje nije uspelo. Proveri internet i pokušaj ponovo.';

  @override
  String get updateRetry => 'Pokušaj ponovo';

  @override
  String get updateRequired =>
      'Ova verzija je prestara. Ažuriraj igru da nastaviš.';

  @override
  String get checkUpdates => 'Proveri ima li nove verzije';

  @override
  String get checking => 'Proveravam…';

  @override
  String get upToDate => 'Imaš najnoviju verziju';

  @override
  String get skinClassic => 'Klasik';

  @override
  String get skinLab => 'Laboratorija';

  @override
  String get skinCandy => 'Bombona';

  @override
  String get skinRoyal => 'Kraljevski';

  @override
  String get skinSky => 'Nebo';

  @override
  String get skinPeach => 'Breskva';

  @override
  String get skinMint => 'Menta';

  @override
  String get skinLavender => 'Lavanda';

  @override
  String get skinSea => 'Morska dubina';

  @override
  String get skinNight => 'Noć';
}

/// The translations for Serbian, using the Latin script (`sr_Latn`).
class AppLocalizationsSrLatn extends AppLocalizationsSr {
  AppLocalizationsSrLatn() : super('sr_Latn');
}
