import 'board.dart';
import 'tube.dart';

enum LevelKind { tutorial, normal, hard, breather, daily }

/// A playable level: the start board plus how it is presented.
class Level {
  const Level({
    required this.number,
    required this.board,
    required this.par,
    this.kind = LevelKind.normal,
    this.hasHiddenLayers = false,
  });

  final int number;
  final Board board;

  /// Solver solution length. Used for the star rating.
  final int par;
  final LevelKind kind;

  /// Units below the top segment start as "?".
  final bool hasHiddenLayers;

  /// One to three stars for finishing in [moves] moves.
  int starsFor(int moves) {
    if (moves <= (par * 1.2).ceil()) return 3;
    if (moves <= (par * 1.7).ceil()) return 2;
    return 1;
  }

  /// Compact text form: `par.capacity.empties.hidden.units`, where units are
  /// hex digits and tubes are full except the trailing empty ones.
  String encode() {
    final filled = board.tubes.where((tube) => tube.isNotEmpty).toList();
    final capacity = board.tubes.first.capacity;
    assert(filled.every((tube) => tube.isFull), 'Start tubes must be full');
    final units = [
      for (final tube in filled)
        for (final color in tube.units) color.toRadixString(16),
    ].join();
    final empties = board.length - filled.length;
    return '$par.$capacity.$empties.${hasHiddenLayers ? 1 : 0}.$units';
  }

  static Level decode(
    String text, {
    required int number,
    LevelKind kind = LevelKind.normal,
  }) {
    final parts = text.split('.');
    if (parts.length != 5) throw FormatException('Bad level', text);
    final capacity = int.parse(parts[1]);
    final digits = parts[4];
    if (digits.length % capacity != 0) throw FormatException('Bad level', text);
    return Level(
      number: number,
      par: int.parse(parts[0]),
      kind: kind,
      hasHiddenLayers: parts[3] == '1',
      board: Board([
        for (var i = 0; i < digits.length; i += capacity)
          Tube([
            for (var j = i; j < i + capacity; j++)
              int.parse(digits[j], radix: 16),
          ], capacity: capacity),
        for (var i = 0; i < int.parse(parts[2]); i++)
          Tube.empty(capacity: capacity),
      ]),
    );
  }
}
