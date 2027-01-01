// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get play => 'Gioca';

  @override
  String level(int number) {
    return 'Livello $number';
  }

  @override
  String get hard => 'Difficile';

  @override
  String get shop => 'Negozio';

  @override
  String get dailyChallenge => 'Sfida del giorno';

  @override
  String get dailyReady => 'C’è un nuovo puzzle';

  @override
  String get dailyDone => 'Per oggi hai finito. Torna domani!';

  @override
  String get dailyReminder => 'Promemoria giornaliero';

  @override
  String get dailyReminderHint =>
      'La sera, se il puzzle del giorno ti aspetta ancora';

  @override
  String get keepStreak => 'Risolvi il puzzle di oggi per non perdere la serie';

  @override
  String get allowNotifications =>
      'Consenti le notifiche di Gluggle nelle impostazioni del telefono';

  @override
  String get dailyIntro =>
      'Un nuovo puzzle al giorno. Torna ogni giorno per premi più grandi.';

  @override
  String day(int number) {
    return 'Giorno $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString giorni di fila',
      one: '$countString giorno di fila',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Annulla';

  @override
  String get restart => 'Riavvia';

  @override
  String get addTube => 'Provetta';

  @override
  String get hint => 'Aiuto';

  @override
  String get skip => 'Salta';

  @override
  String get levelComplete => 'Livello superato!';

  @override
  String get dailyComplete => 'Sfida superata!';

  @override
  String get firstWin => 'Prima vittoria di oggi';

  @override
  String get next => 'Avanti';

  @override
  String get home => 'Home';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString mosse',
      one: '$countString mossa',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'Vicolo cieco!';

  @override
  String get stuckBody =>
      'Questa posizione non ha soluzione. Aggiungi una provetta o torna indietro.';

  @override
  String get extraTube => 'Provetta extra';

  @override
  String get undoMove => 'Annulla la mossa';

  @override
  String get restartLevel => 'Ricomincia';

  @override
  String get skipLevel => 'Salta il livello';

  @override
  String get noHint => 'Da qui non c’è soluzione. Annulla una mossa.';

  @override
  String get notEnoughTitle => 'Monete insufficienti';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Ti servono $priceString monete. Supera livelli e gioca la sfida del giorno per averne altre.';
  }

  @override
  String get getCoins => 'Ottieni monete';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Chiudi';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Altri $countString annulla';
  }

  @override
  String get undoBody => 'Annulla le tue ultime mosse in questo livello.';

  @override
  String get tubeBody => 'Una provetta vuota in più per questo livello.';

  @override
  String get hintBody => 'Scopri la prossima mossa migliore.';

  @override
  String get skipBody => 'Vai subito al livello successivo.';

  @override
  String get free => 'Gratis';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Paga $priceString monete';
  }

  @override
  String get doubleCoins => 'Raddoppia le monete';

  @override
  String get noAdsTitle => 'Gioca senza pubblicità';

  @override
  String get noAdsBody =>
      'Niente banner né pubblicità tra i livelli, per sempre. Restano i video con premio che scegli tu.';

  @override
  String get notNow => 'Non ora';

  @override
  String get bestValue => 'Miglior offerta';

  @override
  String get offerNoAds => 'Niente banner né pop-up';

  @override
  String get offerTheme => 'Provette e sfondo Aurora';

  @override
  String get noAds => 'Senza pubblicità';

  @override
  String get noAdsBundle => 'Pacchetto senza pubblicità';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString monete',
      one: '$countString moneta',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Monete';

  @override
  String get watchForCoins => 'Guarda un video per avere monete';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Oggi ancora $countString';
  }

  @override
  String get inBundle => 'Nel pacchetto';

  @override
  String get thanksNoAds => 'Grazie! La pubblicità è sparita.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Grazie! La pubblicità è sparita e hai ricevuto $coinsString monete e Aurora.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Grazie! Hai ricevuto $coinsString monete.';
  }

  @override
  String get purchasePending =>
      'Il pagamento è in sospeso. Riceverai l’acquisto appena va a buon fine.';

  @override
  String get purchaseFailed => 'L’acquisto non è riuscito. Riprova più tardi.';

  @override
  String get restorePurchases => 'Ripristina acquisti';

  @override
  String get restoreDone => 'I tuoi acquisti sono aggiornati';

  @override
  String get restoreFailed =>
      'Google Play non risponde. Controlla la connessione e riprova.';

  @override
  String get privacyChoices => 'Scelte sulla privacy';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get previewStore => 'Versione di prova: acquisti simulati e gratuiti.';

  @override
  String get tubes => 'Provette';

  @override
  String get backgrounds => 'Sfondi';

  @override
  String get inUse => 'In uso';

  @override
  String get use => 'Usa';

  @override
  String get settings => 'Impostazioni';

  @override
  String get sound => 'Suoni';

  @override
  String get haptics => 'Vibrazione';

  @override
  String get colorblind => 'Simboli dei colori';

  @override
  String get colorblindHint => 'Mostra un simbolo diverso su ogni colore';

  @override
  String get language => 'Lingua';

  @override
  String get automatic => 'Automatica';

  @override
  String version(String name) {
    return 'Versione $name';
  }

  @override
  String get tutorialPick => 'Tocca una provetta per prenderla';

  @override
  String get tutorialPour => 'Ora tocca dove versare';

  @override
  String get tutorialGoal => 'Riempi ogni provetta di un solo colore';

  @override
  String get tipUndo => 'Hai sbagliato? Annulla la mossa';

  @override
  String get tipHint => 'Serve aiuto? Ti mostra la prossima mossa';

  @override
  String get tipHard => 'Livello difficile: più colori, più monete!';

  @override
  String get tipTube => 'Poco spazio? Aggiungi una provetta';

  @override
  String get tipHidden =>
      'Versa lo strato in alto per scoprire cosa c’è sotto ?';

  @override
  String get updateTitle => 'Nuova versione!';

  @override
  String updateVersion(String name) {
    return 'La versione $name è pronta';
  }

  @override
  String get updateBodyPlain => 'È pronta una nuova versione del gioco.';

  @override
  String get updateNow => 'Aggiorna';

  @override
  String get updateLater => 'Più tardi';

  @override
  String get updateDownloading => 'Download in corso…';

  @override
  String get updateInstall => 'Installa';

  @override
  String get updateInstallHint =>
      'Android ti chiederà conferma. Poi riapri il gioco. I tuoi progressi sono al sicuro.';

  @override
  String get updatePermission => 'Apri impostazioni';

  @override
  String get updatePermissionHint =>
      'Consenti a Gluggle di installare gli aggiornamenti, poi torna qui. Serve solo una volta.';

  @override
  String get updateFailed =>
      'Il download non è riuscito. Controlla la connessione e riprova.';

  @override
  String get updateRetry => 'Riprova';

  @override
  String get updateRequired =>
      'Questa versione è troppo vecchia. Aggiorna per continuare a giocare.';

  @override
  String get checkUpdates => 'Cerca aggiornamenti';

  @override
  String get checking => 'Controllo…';

  @override
  String get upToDate => 'Hai la versione più recente';

  @override
  String get skinClassic => 'Classico';

  @override
  String get skinLab => 'Laboratorio';

  @override
  String get skinCandy => 'Caramella';

  @override
  String get skinRoyal => 'Reale';

  @override
  String get skinSky => 'Cielo';

  @override
  String get skinPeach => 'Pesca';

  @override
  String get skinMint => 'Menta';

  @override
  String get skinLavender => 'Lavanda';

  @override
  String get skinSea => 'Abissi';

  @override
  String get skinNight => 'Notte';
}
