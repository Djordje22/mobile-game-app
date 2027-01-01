// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get play => 'Jouer';

  @override
  String level(int number) {
    return 'Niveau $number';
  }

  @override
  String get hard => 'Difficile';

  @override
  String get shop => 'Boutique';

  @override
  String get dailyChallenge => 'Défi du jour';

  @override
  String get dailyReady => 'Un nouveau puzzle t’attend';

  @override
  String get dailyDone => 'Fini pour aujourd’hui. Reviens demain !';

  @override
  String get dailyReminder => 'Rappel quotidien';

  @override
  String get dailyReminderHint =>
      'Le soir, si le puzzle du jour t’attend encore';

  @override
  String get keepStreak => 'Résous le puzzle du jour pour garder ta série';

  @override
  String get allowNotifications =>
      'Autorise les notifications de Gluggle dans les réglages du téléphone';

  @override
  String get dailyIntro =>
      'Un nouveau puzzle par jour. Reviens chaque jour pour gagner plus.';

  @override
  String day(int number) {
    return 'Jour $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jours d’affilée',
      one: '$countString jour d’affilée',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get restart => 'Rejouer';

  @override
  String get addTube => 'Tube';

  @override
  String get hint => 'Indice';

  @override
  String get skip => 'Passer';

  @override
  String get levelComplete => 'Niveau réussi !';

  @override
  String get dailyComplete => 'Défi réussi !';

  @override
  String get firstWin => '1re victoire du jour';

  @override
  String get next => 'Suivant';

  @override
  String get home => 'Accueil';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString coups',
      one: '$countString coup',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'Impasse !';

  @override
  String get stuckBody =>
      'Cette position est sans solution. Ajoute un tube ou reviens en arrière.';

  @override
  String get extraTube => 'Tube en plus';

  @override
  String get undoMove => 'Annuler le coup';

  @override
  String get restartLevel => 'Recommencer';

  @override
  String get skipLevel => 'Passer le niveau';

  @override
  String get noHint => 'Pas de solution d’ici. Annule un coup.';

  @override
  String get notEnoughTitle => 'Pas assez de pièces';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Il te faut $priceString pièces. Gagne des niveaux et joue le défi du jour pour en avoir plus.';
  }

  @override
  String get getCoins => 'Plus de pièces';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Fermer';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString annulations';
  }

  @override
  String get undoBody => 'Reviens sur tes derniers coups dans ce niveau.';

  @override
  String get tubeBody => 'Un tube vide de plus pour ce niveau.';

  @override
  String get hintBody => 'Découvre le meilleur prochain coup.';

  @override
  String get skipBody => 'Va directement au niveau suivant.';

  @override
  String get free => 'Gratuit';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Payer $priceString pièces';
  }

  @override
  String get doubleCoins => 'Doubler les pièces';

  @override
  String get noAdsTitle => 'Jouer sans pub';

  @override
  String get noAdsBody =>
      'Plus de bannières ni de pubs entre les niveaux, pour toujours. Les vidéos avec récompense que tu choisis restent.';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get bestValue => 'Meilleure offre';

  @override
  String get offerNoAds => 'Ni bannières ni pubs plein écran';

  @override
  String get offerTheme => 'Tubes et fond Aurora';

  @override
  String get noAds => 'Sans pub';

  @override
  String get noAdsBundle => 'Pack sans pub';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pièces',
      one: '$countString pièce',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Pièces';

  @override
  String get watchForCoins => 'Regarder une vidéo pour des pièces';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Encore $countString aujourd’hui';
  }

  @override
  String get inBundle => 'Dans le pack';

  @override
  String get thanksNoAds => 'Merci ! Les pubs ont disparu.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Merci ! Les pubs ont disparu, et tu as reçu $coinsString pièces et Aurora.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Merci ! Tu as reçu $coinsString pièces.';
  }

  @override
  String get purchasePending =>
      'Ton paiement est en attente. Tu recevras ton achat dès qu’il sera validé.';

  @override
  String get purchaseFailed => 'L’achat n’a pas abouti. Réessaie plus tard.';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get restoreDone => 'Tes achats sont à jour';

  @override
  String get restoreFailed =>
      'Google Play ne répond pas. Vérifie ta connexion et réessaie.';

  @override
  String get privacyChoices => 'Choix de confidentialité';

  @override
  String get privacyPolicy => 'Règles de confidentialité';

  @override
  String get previewStore => 'Version d’aperçu : achats simulés et gratuits.';

  @override
  String get tubes => 'Tubes';

  @override
  String get backgrounds => 'Fonds';

  @override
  String get inUse => 'Utilisé';

  @override
  String get use => 'Utiliser';

  @override
  String get settings => 'Réglages';

  @override
  String get sound => 'Son';

  @override
  String get haptics => 'Vibrations';

  @override
  String get colorblind => 'Symboles de couleur';

  @override
  String get colorblindHint =>
      'Affiche un symbole différent sur chaque couleur';

  @override
  String get language => 'Langue';

  @override
  String get automatic => 'Automatique';

  @override
  String version(String name) {
    return 'Version $name';
  }

  @override
  String get tutorialPick => 'Touche un tube pour le prendre';

  @override
  String get tutorialPour => 'Touche le tube où verser';

  @override
  String get tutorialGoal => 'Une seule couleur par tube';

  @override
  String get tipUndo => 'Une erreur ? Annule ton coup';

  @override
  String get tipHint => 'Besoin d’aide ? L’indice montre le prochain coup';

  @override
  String get tipHard => 'Niveau difficile : plus de couleurs, plus de pièces !';

  @override
  String get tipTube => 'Plus de place ? Ajoute un tube';

  @override
  String get tipHidden => 'Verse le dessus pour voir ce qui se cache sous ?';

  @override
  String get updateTitle => 'Nouvelle version !';

  @override
  String updateVersion(String name) {
    return 'La version $name est prête';
  }

  @override
  String get updateBodyPlain => 'Une nouvelle version du jeu est prête.';

  @override
  String get updateNow => 'Mettre à jour';

  @override
  String get updateLater => 'Plus tard';

  @override
  String get updateDownloading => 'Téléchargement…';

  @override
  String get updateInstall => 'Installer';

  @override
  String get updateInstallHint =>
      'Android te demandera de confirmer. Rouvre ensuite le jeu. Ta progression est conservée.';

  @override
  String get updatePermission => 'Ouvrir les réglages';

  @override
  String get updatePermissionHint =>
      'Autorise Gluggle à installer les mises à jour, puis reviens ici. C’est à faire une seule fois.';

  @override
  String get updateFailed =>
      'Le téléchargement a échoué. Vérifie ta connexion et réessaie.';

  @override
  String get updateRetry => 'Réessayer';

  @override
  String get updateRequired =>
      'Cette version est trop ancienne. Mets le jeu à jour pour continuer.';

  @override
  String get checkUpdates => 'Rechercher une mise à jour';

  @override
  String get checking => 'Vérification…';

  @override
  String get upToDate => 'Tu as la dernière version';

  @override
  String get skinClassic => 'Classique';

  @override
  String get skinLab => 'Labo';

  @override
  String get skinCandy => 'Bonbon';

  @override
  String get skinRoyal => 'Royal';

  @override
  String get skinSky => 'Ciel';

  @override
  String get skinPeach => 'Pêche';

  @override
  String get skinMint => 'Menthe';

  @override
  String get skinLavender => 'Lavande';

  @override
  String get skinSea => 'Abysses';

  @override
  String get skinNight => 'Nuit';
}
