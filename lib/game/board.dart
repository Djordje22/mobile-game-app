import 'dart:math' as math;

import 'move.dart';
import 'tube.dart';

/// Immutable board state together with the pour rules.
class Board {
  Board(Iterable<Tube> tubes) : tubes = List.unmodifiable(tubes);

  /// Convenience constructor from raw unit lists, bottom to top.
  factory Board.of(
    List<List<int>> tubes, {
    int capacity = Tube.defaultCapacity,
  }) => Board([for (final units in tubes) Tube(units, capacity: capacity)]);

  final List<Tube> tubes;

  int get length => tubes.length;
  Tube operator [](int index) => tubes[index];

  /// Distinct colors on the board.
  Set<int> get colors => {for (final tube in tubes) ...tube.units};

  /// Number of units a pour would move. Zero means the pour is illegal.
  int pourAmount(int from, int to) {
    if (from == to || !_inRange(from) || !_inRange(to)) return 0;
    final source = tubes[from];
    final target = tubes[to];
    if (source.isEmpty || target.isFull) return 0;
    if (target.isNotEmpty && target.top != source.top) return 0;
    return math.min(source.topRun, target.freeSpace);
  }

  bool canPour(int from, int to) => pourAmount(from, to) > 0;

  /// Applies a pour. Throws [ArgumentError] when it is illegal.
  Board pour(int from, int to) {
    final amount = pourAmount(from, to);
    if (amount == 0) throw ArgumentError('Illegal pour $from -> $to');
    final color = tubes[from].top!;
    final next = [...tubes];
    next[from] = tubes[from].pop(amount);
    next[to] = tubes[to].push(color, amount);
    return Board(next);
  }

  /// True for legal pours that cannot make progress: moving a finished tube,
  /// or moving a single-color tube into an empty one.
  bool isPointless(int from, int to) {
    final source = tubes[from];
    return source.isComplete || (source.isUniform && tubes[to].isEmpty);
  }

  Iterable<Move> get legalMoves sync* {
    for (var from = 0; from < tubes.length; from++) {
      for (var to = 0; to < tubes.length; to++) {
        if (canPour(from, to)) yield Move(from, to);
      }
    }
  }

  /// Legal moves without the pointless ones.
  Iterable<Move> get usefulMoves =>
      legalMoves.where((move) => !isPointless(move.from, move.to));

  /// Every tube is empty, or full with one color.
  bool get isWon => tubes.every((tube) => tube.isEmpty || tube.isComplete);

  Board copyWith({Iterable<Tube>? tubes}) => Board(tubes ?? this.tubes);

  /// Adds one empty tube, as the "+1 Tube" booster does.
  Board withExtraTube() =>
      Board([...tubes, Tube.empty(capacity: tubes.first.capacity)]);

  /// Key that is equal for boards that differ only in tube order.
  String get canonicalKey {
    final keys = [
      for (final tube in tubes)
        '${tube.capacity}:${tube.units.map((c) => c.toRadixString(16)).join()}',
    ]..sort();
    return keys.join('|');
  }

  /// Hash that does not depend on tube order.
  int get canonicalHash => canonicalKey.hashCode;

  bool _inRange(int index) => index >= 0 && index < tubes.length;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Board || other.tubes.length != tubes.length) return false;
    for (var i = 0; i < tubes.length; i++) {
      if (other.tubes[i] != tubes[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(tubes);

  @override
  String toString() => 'Board(${tubes.map((t) => t.units).join(', ')})';
}
