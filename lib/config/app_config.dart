/// Values passed at build time with `--dart-define`.
abstract final class AppConfig {
  /// Opens the game at this level, for QA builds:
  /// `flutter run --dart-define=START_LEVEL=505`. Zero means "use the save".
  static const int startLevel = int.fromEnvironment('START_LEVEL');

  /// Coins to start a QA build with. Zero means "use the save".
  static const int startCoins = int.fromEnvironment('START_COINS');

  /// Describes the newest version for copies installed from GitHub. Every
  /// installed copy depends on this address, so never move the file.
  static const String updateManifest = String.fromEnvironment(
    'UPDATE_MANIFEST',
    defaultValue:
        'https://raw.githubusercontent.com/Djordje22/mobile-game-app/main/'
        'release/latest.json',
  );

  /// The developer website. Google Play and AdMob look for `app-ads.txt` there.
  static const String website = 'https://djordje22.github.io';
  static const String privacyPolicy = '$website/gluggle/privacy.html';
}
