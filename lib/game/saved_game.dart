import 'game_session.dart';
import 'level.dart';

/// A level in progress: everything needed to continue it later.
class SavedGame {
  const SavedGame({
    required this.number,
    required this.start,
    this.steps = '',
    this.undosLeft = 0,
    this.restarts = 0,
  });

  final int number;

  /// [Level.encode] of the level. An app update may change a level, and the
  /// old steps would make no sense on the new board.
  final String start;

  /// [GameSession.steps].
  final String steps;
  final int undosLeft;

  /// How often the player started over. Skip Level unlocks from it.
  final int restarts;

  bool isFor(Level level) => number == level.number && start == level.encode();

  Map<String, Object?> toJson() => {
    'number': number,
    'start': start,
    'steps': steps,
    'undosLeft': undosLeft,
    'restarts': restarts,
  };

  static SavedGame? fromJson(Object? json) => switch (json) {
    {
      'number': final int number,
      'start': final String start,
      'steps': final String steps,
      'undosLeft': final int undosLeft,
      'restarts': final int restarts,
    } =>
      SavedGame(
        number: number,
        start: start,
        steps: steps,
        undosLeft: undosLeft < 0 ? 0 : undosLeft,
        restarts: restarts < 0 ? 0 : restarts,
      ),
    _ => null,
  };
}
