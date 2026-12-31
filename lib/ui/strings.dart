import '../config/economy.dart';

/// User-visible text. Moves to ARB files in Phase 7.
abstract final class Strings {
  static const String play = 'Play';
  static String level(int number) => 'Level $number';
  static const String hard = 'Hard';
  static const String shop = 'Shop';

  static const String dailyChallenge = 'Daily Challenge';
  static const String dailyReady = 'A new puzzle is ready';
  static const String dailyDone = 'Done for today. Come back tomorrow!';
  static const String dailyIntro =
      'One new puzzle a day. Come back every day for bigger rewards.';
  static String day(int number) => 'Day $number';
  static String streak(int days) =>
      days == 1 ? '1 day in a row' : '$days days in a row';

  static const String undo = 'Undo';
  static const String restart = 'Restart';
  static const String addTube = 'Tube';
  static const String hint = 'Hint';
  static const String skip = 'Skip';
  static String booster(Booster booster) => switch (booster) {
    Booster.undo => undo,
    Booster.tube => addTube,
    Booster.hint => hint,
    Booster.skip => skip,
  };

  static const String levelComplete = 'Level complete!';
  static const String dailyComplete = 'Daily done!';
  static const String firstWin = 'First win today';
  static const String next = 'Next';
  static const String home = 'Home';
  static String moves(int count) => count == 1 ? '1 move' : '$count moves';

  static const String stuckTitle = 'No way out!';
  static const String stuckBody =
      'This position cannot be solved. Get an extra tube or step back.';
  static const String getTube = 'Extra tube';
  static const String undoMove = 'Undo last move';
  static const String restartLevel = 'Restart level';
  static const String skipLevel = 'Skip level';
  static const String noHint = 'No solution from here. Try undo.';

  static const String notEnoughTitle = 'Not enough coins';
  static String notEnoughBody(int price) =>
      'You need $price coins. Win levels and play the Daily Challenge to '
      'earn more.';
  static const String ok = 'OK';
  static const String close = 'Close';

  static const String tubes = 'Tubes';
  static const String backgrounds = 'Backgrounds';
  static const String inUse = 'In use';
  static const String use = 'Use';

  static const String settings = 'Settings';
  static const String sound = 'Sound';
  static const String haptics = 'Vibration';
  static const String colorblind = 'Color symbols';
  static const String colorblindHint = 'Shows a different symbol on each color';
  static const String version = 'Version';

  static const String tutorialPick = 'Tap a tube to pick it up';
  static const String tutorialPour = 'Now tap the tube to pour into';
  static const String tutorialGoal = 'Fill each tube with one color';
  static const String tipUndo = 'Made a mistake? Undo takes it back';
  static const String tipHint = 'Need help? Hint shows the next move';
  static const String tipHard = 'Hard level: more colors, more coins!';
  static const String tipTube = 'Out of space? Add an extra tube';
  static const String tipHidden = 'Pour off the top to see what is under ?';

  static const String updateTitle = 'New version!';
  static String updateVersion(String name) => 'Version $name is ready';
  static const String updateBodyPlain = 'A new version of the game is ready.';
  static const String updateNow = 'Update';
  static const String updateLater = 'Later';
  static const String updateDownloading = 'Downloading…';
  static const String updateInstall = 'Install';
  static const String updateInstallHint =
      'Android will ask you to confirm. Then tap Open to play on. Your '
      'progress is safe.';
  static const String updatePermission = 'Open settings';
  static const String updatePermissionHint =
      'Allow Gluggle to install updates, then come back here. You only do '
      'this once.';
  static const String updateFailed =
      'The download did not work. Check your connection and try again.';
  static const String updateRetry = 'Try again';
  static const String updateRequired =
      'This version is too old. Please update to keep playing.';
  static const String checkUpdates = 'Check for updates';
  static const String checking = 'Checking…';
  static const String upToDate = 'You have the newest version';
}
