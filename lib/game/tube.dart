/// A tube holding color units, ordered from bottom to top.
///
/// Colors are integers from 1 to 15. Zero is reserved for "empty" by the
/// solver encoding.
class Tube {
  Tube(Iterable<int> units, {this.capacity = defaultCapacity})
    : units = List.unmodifiable(units) {
    if (this.units.length > capacity) {
      throw ArgumentError('Tube holds ${this.units.length} of $capacity units');
    }
  }

  const Tube.empty({this.capacity = defaultCapacity}) : units = const [];

  static const int defaultCapacity = 4;

  final int capacity;
  final List<int> units;

  int get length => units.length;
  bool get isEmpty => units.isEmpty;
  bool get isNotEmpty => units.isNotEmpty;
  bool get isFull => units.length == capacity;
  int get freeSpace => capacity - units.length;

  /// Color of the top unit, or null when empty.
  int? get top => units.isEmpty ? null : units.last;

  /// Number of units in the contiguous top segment of one color.
  int get topRun {
    if (units.isEmpty) return 0;
    var count = 1;
    while (count < units.length &&
        units[units.length - 1 - count] == units.last) {
      count++;
    }
    return count;
  }

  /// True when the tube is not empty and holds a single color.
  bool get isUniform => units.isNotEmpty && topRun == units.length;

  /// True when the tube is full with a single color.
  bool get isComplete => isFull && isUniform;

  Tube push(int color, int count) => Tube([
    ...units,
    for (var i = 0; i < count; i++) color,
  ], capacity: capacity);

  Tube pop(int count) =>
      Tube(units.take(units.length - count), capacity: capacity);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Tube ||
        other.capacity != capacity ||
        other.units.length != units.length) {
      return false;
    }
    for (var i = 0; i < units.length; i++) {
      if (other.units[i] != units[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(capacity, Object.hashAll(units));

  @override
  String toString() => 'Tube($units/$capacity)';
}
