/// Values passed at build time with `--dart-define`.
abstract final class AppConfig {
  /// Opens the game at this level, for QA builds:
  /// `flutter run --dart-define=START_LEVEL=505`. Zero means "use the save".
  static const int startLevel = int.fromEnvironment('START_LEVEL');
}
