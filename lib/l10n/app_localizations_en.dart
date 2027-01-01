// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get play => 'Play';

  @override
  String level(int number) {
    return 'Level $number';
  }

  @override
  String get hard => 'Hard';

  @override
  String get shop => 'Shop';

  @override
  String get dailyChallenge => 'Daily Challenge';

  @override
  String get dailyReady => 'A new puzzle is ready';

  @override
  String get dailyDone => 'Done for today. Come back tomorrow!';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get dailyReminderHint =>
      'In the evening, if today’s puzzle is still waiting';

  @override
  String get keepStreak => 'Solve today’s puzzle to keep your streak';

  @override
  String get allowNotifications =>
      'Allow notifications for Gluggle in your phone’s settings';

  @override
  String get dailyIntro =>
      'One new puzzle a day. Come back every day for bigger rewards.';

  @override
  String day(int number) {
    return 'Day $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days in a row',
      one: '$countString day in a row',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Undo';

  @override
  String get restart => 'Restart';

  @override
  String get addTube => 'Tube';

  @override
  String get hint => 'Hint';

  @override
  String get skip => 'Skip';

  @override
  String get levelComplete => 'Level complete!';

  @override
  String get dailyComplete => 'Daily done!';

  @override
  String get firstWin => 'First win today';

  @override
  String get next => 'Next';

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
      other: '$countString moves',
      one: '$countString move',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'No way out!';

  @override
  String get stuckBody =>
      'This position cannot be solved. Get an extra tube or step back.';

  @override
  String get extraTube => 'Extra tube';

  @override
  String get undoMove => 'Undo last move';

  @override
  String get restartLevel => 'Restart level';

  @override
  String get skipLevel => 'Skip level';

  @override
  String get noHint => 'No solution from here. Try undo.';

  @override
  String get notEnoughTitle => 'Not enough coins';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'You need $priceString coins. Win levels and play the Daily Challenge to earn more.';
  }

  @override
  String get getCoins => 'Get coins';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Close';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString more undos';
  }

  @override
  String get undoBody => 'Take back your last moves in this level.';

  @override
  String get tubeBody => 'One more empty tube for this level.';

  @override
  String get hintBody => 'See the best next move.';

  @override
  String get skipBody => 'Go straight to the next level.';

  @override
  String get free => 'Free';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Pay $priceString coins';
  }

  @override
  String get doubleCoins => 'Double coins';

  @override
  String get noAdsTitle => 'Play without ads';

  @override
  String get noAdsBody =>
      'No banners and no ads between levels, forever. Videos you choose to watch for a reward stay.';

  @override
  String get notNow => 'Not now';

  @override
  String get bestValue => 'Best value';

  @override
  String get offerNoAds => 'No banners or pop-up ads';

  @override
  String get offerTheme => 'Aurora tubes and background';

  @override
  String get noAds => 'No Ads';

  @override
  String get noAdsBundle => 'No Ads bundle';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString coins',
      one: '$countString coin',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Coins';

  @override
  String get watchForCoins => 'Watch a video for free coins';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString left today';
  }

  @override
  String get inBundle => 'In bundle';

  @override
  String get thanksNoAds => 'Thank you! Ads are gone.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Thank you! Ads are gone, and you got $coinsString coins and Aurora.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Thank you! You got $coinsString coins.';
  }

  @override
  String get purchasePending =>
      'Your payment is still pending. You get your purchase as soon as it goes through.';

  @override
  String get purchaseFailed =>
      'The purchase did not go through. Please try again later.';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get restoreDone => 'Your purchases are up to date';

  @override
  String get restoreFailed =>
      'Google Play did not answer. Check your connection and try again.';

  @override
  String get privacyChoices => 'Privacy choices';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get previewStore =>
      'Preview version: purchases are simulated and free.';

  @override
  String get tubes => 'Tubes';

  @override
  String get backgrounds => 'Backgrounds';

  @override
  String get inUse => 'In use';

  @override
  String get use => 'Use';

  @override
  String get settings => 'Settings';

  @override
  String get sound => 'Sound';

  @override
  String get haptics => 'Vibration';

  @override
  String get colorblind => 'Color symbols';

  @override
  String get colorblindHint => 'Shows a different symbol on each color';

  @override
  String get language => 'Language';

  @override
  String get automatic => 'Automatic';

  @override
  String version(String name) {
    return 'Version $name';
  }

  @override
  String get tutorialPick => 'Tap a tube to pick it up';

  @override
  String get tutorialPour => 'Now tap the tube to pour into';

  @override
  String get tutorialGoal => 'Fill each tube with one color';

  @override
  String get tipUndo => 'Made a mistake? Undo takes it back';

  @override
  String get tipHint => 'Need help? Hint shows the next move';

  @override
  String get tipHard => 'Hard level: more colors, more coins!';

  @override
  String get tipTube => 'Out of space? Add an extra tube';

  @override
  String get tipHidden => 'Pour off the top to see what is under ?';

  @override
  String get updateTitle => 'New version!';

  @override
  String updateVersion(String name) {
    return 'Version $name is ready';
  }

  @override
  String get updateBodyPlain => 'A new version of the game is ready.';

  @override
  String get updateNow => 'Update';

  @override
  String get updateLater => 'Later';

  @override
  String get updateDownloading => 'Downloading…';

  @override
  String get updateInstall => 'Install';

  @override
  String get updateInstallHint =>
      'Android will ask you to confirm. Then open the game again. Your progress is safe.';

  @override
  String get updatePermission => 'Open settings';

  @override
  String get updatePermissionHint =>
      'Allow Gluggle to install updates, then come back here. You only do this once.';

  @override
  String get updateFailed =>
      'The download did not work. Check your connection and try again.';

  @override
  String get updateRetry => 'Try again';

  @override
  String get updateRequired =>
      'This version is too old. Please update to keep playing.';

  @override
  String get checkUpdates => 'Check for updates';

  @override
  String get checking => 'Checking…';

  @override
  String get upToDate => 'You have the newest version';

  @override
  String get skinClassic => 'Classic';

  @override
  String get skinLab => 'Lab';

  @override
  String get skinCandy => 'Candy';

  @override
  String get skinRoyal => 'Royal';

  @override
  String get skinSky => 'Sky';

  @override
  String get skinPeach => 'Peach';

  @override
  String get skinMint => 'Mint';

  @override
  String get skinLavender => 'Lavender';

  @override
  String get skinSea => 'Deep sea';

  @override
  String get skinNight => 'Night';
}
