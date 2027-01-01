import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('pt'),
    Locale('sr'),
    Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'),
    Locale('tr'),
  ];

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String level(int number);

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @dailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily Challenge'**
  String get dailyChallenge;

  /// No description provided for @dailyReady.
  ///
  /// In en, this message translates to:
  /// **'A new puzzle is ready'**
  String get dailyReady;

  /// No description provided for @dailyDone.
  ///
  /// In en, this message translates to:
  /// **'Done for today. Come back tomorrow!'**
  String get dailyDone;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @dailyReminderHint.
  ///
  /// In en, this message translates to:
  /// **'In the evening, if today’s puzzle is still waiting'**
  String get dailyReminderHint;

  /// No description provided for @keepStreak.
  ///
  /// In en, this message translates to:
  /// **'Solve today’s puzzle to keep your streak'**
  String get keepStreak;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Gluggle in your phone’s settings'**
  String get allowNotifications;

  /// No description provided for @dailyIntro.
  ///
  /// In en, this message translates to:
  /// **'One new puzzle a day. Come back every day for bigger rewards.'**
  String get dailyIntro;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day {number}'**
  String day(int number);

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day in a row} other{{count} days in a row}}'**
  String streak(int count);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @addTube.
  ///
  /// In en, this message translates to:
  /// **'Tube'**
  String get addTube;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @levelComplete.
  ///
  /// In en, this message translates to:
  /// **'Level complete!'**
  String get levelComplete;

  /// No description provided for @dailyComplete.
  ///
  /// In en, this message translates to:
  /// **'Daily done!'**
  String get dailyComplete;

  /// No description provided for @firstWin.
  ///
  /// In en, this message translates to:
  /// **'First win today'**
  String get firstWin;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @moves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} move} other{{count} moves}}'**
  String moves(int count);

  /// No description provided for @stuckTitle.
  ///
  /// In en, this message translates to:
  /// **'No way out!'**
  String get stuckTitle;

  /// No description provided for @stuckBody.
  ///
  /// In en, this message translates to:
  /// **'This position cannot be solved. Get an extra tube or step back.'**
  String get stuckBody;

  /// No description provided for @extraTube.
  ///
  /// In en, this message translates to:
  /// **'Extra tube'**
  String get extraTube;

  /// No description provided for @undoMove.
  ///
  /// In en, this message translates to:
  /// **'Undo last move'**
  String get undoMove;

  /// No description provided for @restartLevel.
  ///
  /// In en, this message translates to:
  /// **'Restart level'**
  String get restartLevel;

  /// No description provided for @skipLevel.
  ///
  /// In en, this message translates to:
  /// **'Skip level'**
  String get skipLevel;

  /// No description provided for @noHint.
  ///
  /// In en, this message translates to:
  /// **'No solution from here. Try undo.'**
  String get noHint;

  /// No description provided for @notEnoughTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get notEnoughTitle;

  /// No description provided for @notEnoughBody.
  ///
  /// In en, this message translates to:
  /// **'You need {price} coins. Win levels and play the Daily Challenge to earn more.'**
  String notEnoughBody(int price);

  /// No description provided for @getCoins.
  ///
  /// In en, this message translates to:
  /// **'Get coins'**
  String get getCoins;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @moreUndos.
  ///
  /// In en, this message translates to:
  /// **'{count} more undos'**
  String moreUndos(int count);

  /// No description provided for @undoBody.
  ///
  /// In en, this message translates to:
  /// **'Take back your last moves in this level.'**
  String get undoBody;

  /// No description provided for @tubeBody.
  ///
  /// In en, this message translates to:
  /// **'One more empty tube for this level.'**
  String get tubeBody;

  /// No description provided for @hintBody.
  ///
  /// In en, this message translates to:
  /// **'See the best next move.'**
  String get hintBody;

  /// No description provided for @skipBody.
  ///
  /// In en, this message translates to:
  /// **'Go straight to the next level.'**
  String get skipBody;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @payCoins.
  ///
  /// In en, this message translates to:
  /// **'Pay {price} coins'**
  String payCoins(int price);

  /// No description provided for @doubleCoins.
  ///
  /// In en, this message translates to:
  /// **'Double coins'**
  String get doubleCoins;

  /// No description provided for @noAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Play without ads'**
  String get noAdsTitle;

  /// No description provided for @noAdsBody.
  ///
  /// In en, this message translates to:
  /// **'No banners and no ads between levels, forever. Videos you choose to watch for a reward stay.'**
  String get noAdsBody;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @offerNoAds.
  ///
  /// In en, this message translates to:
  /// **'No banners or pop-up ads'**
  String get offerNoAds;

  /// No description provided for @offerTheme.
  ///
  /// In en, this message translates to:
  /// **'Aurora tubes and background'**
  String get offerTheme;

  /// No description provided for @noAds.
  ///
  /// In en, this message translates to:
  /// **'No Ads'**
  String get noAds;

  /// No description provided for @noAdsBundle.
  ///
  /// In en, this message translates to:
  /// **'No Ads bundle'**
  String get noAdsBundle;

  /// No description provided for @coinCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} coin} other{{count} coins}}'**
  String coinCount(int count);

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get coins;

  /// No description provided for @watchForCoins.
  ///
  /// In en, this message translates to:
  /// **'Watch a video for free coins'**
  String get watchForCoins;

  /// No description provided for @leftToday.
  ///
  /// In en, this message translates to:
  /// **'{count} left today'**
  String leftToday(int count);

  /// No description provided for @inBundle.
  ///
  /// In en, this message translates to:
  /// **'In bundle'**
  String get inBundle;

  /// No description provided for @thanksNoAds.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Ads are gone.'**
  String get thanksNoAds;

  /// No description provided for @thanksBundle.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Ads are gone, and you got {coins} coins and Aurora.'**
  String thanksBundle(int coins);

  /// No description provided for @thanksCoins.
  ///
  /// In en, this message translates to:
  /// **'Thank you! You got {coins} coins.'**
  String thanksCoins(int coins);

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is still pending. You get your purchase as soon as it goes through.'**
  String get purchasePending;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Please try again later.'**
  String get purchaseFailed;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Your purchases are up to date'**
  String get restoreDone;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Google Play did not answer. Check your connection and try again.'**
  String get restoreFailed;

  /// No description provided for @privacyChoices.
  ///
  /// In en, this message translates to:
  /// **'Privacy choices'**
  String get privacyChoices;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @previewStore.
  ///
  /// In en, this message translates to:
  /// **'Preview version: purchases are simulated and free.'**
  String get previewStore;

  /// No description provided for @tubes.
  ///
  /// In en, this message translates to:
  /// **'Tubes'**
  String get tubes;

  /// No description provided for @backgrounds.
  ///
  /// In en, this message translates to:
  /// **'Backgrounds'**
  String get backgrounds;

  /// No description provided for @inUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get inUse;

  /// No description provided for @use.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get use;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get haptics;

  /// No description provided for @colorblind.
  ///
  /// In en, this message translates to:
  /// **'Color symbols'**
  String get colorblind;

  /// No description provided for @colorblindHint.
  ///
  /// In en, this message translates to:
  /// **'Shows a different symbol on each color'**
  String get colorblindHint;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {name}'**
  String version(String name);

  /// No description provided for @tutorialPick.
  ///
  /// In en, this message translates to:
  /// **'Tap a tube to pick it up'**
  String get tutorialPick;

  /// No description provided for @tutorialPour.
  ///
  /// In en, this message translates to:
  /// **'Now tap the tube to pour into'**
  String get tutorialPour;

  /// No description provided for @tutorialGoal.
  ///
  /// In en, this message translates to:
  /// **'Fill each tube with one color'**
  String get tutorialGoal;

  /// No description provided for @tipUndo.
  ///
  /// In en, this message translates to:
  /// **'Made a mistake? Undo takes it back'**
  String get tipUndo;

  /// No description provided for @tipHint.
  ///
  /// In en, this message translates to:
  /// **'Need help? Hint shows the next move'**
  String get tipHint;

  /// No description provided for @tipHard.
  ///
  /// In en, this message translates to:
  /// **'Hard level: more colors, more coins!'**
  String get tipHard;

  /// No description provided for @tipTube.
  ///
  /// In en, this message translates to:
  /// **'Out of space? Add an extra tube'**
  String get tipTube;

  /// No description provided for @tipHidden.
  ///
  /// In en, this message translates to:
  /// **'Pour off the top to see what is under ?'**
  String get tipHidden;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'New version!'**
  String get updateTitle;

  /// No description provided for @updateVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {name} is ready'**
  String updateVersion(String name);

  /// No description provided for @updateBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'A new version of the game is ready.'**
  String get updateBodyPlain;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get updateDownloading;

  /// No description provided for @updateInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updateInstall;

  /// No description provided for @updateInstallHint.
  ///
  /// In en, this message translates to:
  /// **'Android will ask you to confirm. Then open the game again. Your progress is safe.'**
  String get updateInstallHint;

  /// No description provided for @updatePermission.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get updatePermission;

  /// No description provided for @updatePermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Allow Gluggle to install updates, then come back here. You only do this once.'**
  String get updatePermissionHint;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'The download did not work. Check your connection and try again.'**
  String get updateFailed;

  /// No description provided for @updateRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get updateRetry;

  /// No description provided for @updateRequired.
  ///
  /// In en, this message translates to:
  /// **'This version is too old. Please update to keep playing.'**
  String get updateRequired;

  /// No description provided for @checkUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdates;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'You have the newest version'**
  String get upToDate;

  /// No description provided for @skinClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get skinClassic;

  /// No description provided for @skinLab.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get skinLab;

  /// No description provided for @skinCandy.
  ///
  /// In en, this message translates to:
  /// **'Candy'**
  String get skinCandy;

  /// No description provided for @skinRoyal.
  ///
  /// In en, this message translates to:
  /// **'Royal'**
  String get skinRoyal;

  /// No description provided for @skinSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get skinSky;

  /// No description provided for @skinPeach.
  ///
  /// In en, this message translates to:
  /// **'Peach'**
  String get skinPeach;

  /// No description provided for @skinMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get skinMint;

  /// No description provided for @skinLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get skinLavender;

  /// No description provided for @skinSea.
  ///
  /// In en, this message translates to:
  /// **'Deep sea'**
  String get skinSea;

  /// No description provided for @skinNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get skinNight;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'pt',
    'sr',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'sr':
      {
        switch (locale.scriptCode) {
          case 'Latn':
            return AppLocalizationsSrLatn();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
    case 'sr':
      return AppLocalizationsSr();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
