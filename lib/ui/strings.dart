/// User-visible text. Moves to ARB files in Phase 7.
abstract final class Strings {
  static const String play = 'Play';
  static String level(int number) => 'Level $number';
  static const String hard = 'Hard';
  static const String dailyChallenge = 'Daily Challenge';
  static const String dailyReady = 'A new puzzle is ready';
  static const String dailyDone = 'Done for today. Come back tomorrow!';

  static const String undo = 'Undo';
  static const String restart = 'Restart';
  static const String addTube = 'Tube';
  static const String hint = 'Hint';

  static const String levelComplete = 'Level complete!';
  static const String dailyComplete = 'Daily done!';
  static const String next = 'Next';
  static const String home = 'Home';
  static String moves(int count) => count == 1 ? '1 move' : '$count moves';

  static const String stuckTitle = 'No way out!';
  static const String stuckBody =
      'This position cannot be solved. Get an extra tube or step back.';
  static const String getTube = 'Get an extra tube';
  static const String undoMove = 'Undo last move';
  static const String restartLevel = 'Restart level';
  static const String noHint = 'No solution from here. Try undo.';
  static const String thinking = 'Thinking…';

  static const String settings = 'Settings';
  static const String sound = 'Sound';
  static const String haptics = 'Vibration';
  static const String colorblind = 'Color symbols';
  static const String colorblindHint = 'Shows a different symbol on each color';
  static const String version = 'Version';

  static const String tutorialPick = 'Tap a tube to pick it up';
  static const String tutorialPour = 'Now tap the tube to pour into';
  static const String tutorialGoal = 'Fill each tube with one color';
}
