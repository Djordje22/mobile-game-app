import 'board.dart';
import 'move.dart';
import 'tube.dart';

enum SolveStatus {
  solved,

  /// The whole reachable state space was searched without finding a win.
  unsolvable,

  /// The node or time budget ran out first.
  unknown,
}

class SolveResult {
  const SolveResult({
    required this.status,
    required this.moves,
    required this.nodesExpanded,
    required this.deadEnds,
    required this.childrenGenerated,
  });

  final SolveStatus status;

  /// Winning move list. Empty unless [status] is [SolveStatus.solved], and also
  /// empty when the board was already won.
  final List<Move> moves;
  final int nodesExpanded;

  /// Expanded states that led to no new state.
  final int deadEnds;
  final int childrenGenerated;

  bool get isSolved => status == SolveStatus.solved;

  double get deadEndRatio => nodesExpanded == 0 ? 0 : deadEnds / nodesExpanded;

  double get branchingFactor =>
      nodesExpanded == 0 ? 0 : childrenGenerated / nodesExpanded;
}

/// Weighted A* over canonical board states.
///
/// Every tube is packed into one integer with four bits per unit and the top
/// unit in the lowest bits. A state is the sorted list of those integers, so
/// boards that differ only in tube order are visited once.
///
/// The heuristic counts color segments beyond one per color. A pour merges at
/// most one pair of segments, so it never overestimates. [weight] trades
/// shorter solutions for speed.
class Solver {
  const Solver({this.maxNodes = 60000, this.maxDuration, this.weight = 3});

  final int maxNodes;

  /// Optional wall-clock limit. Leave it null where results must be
  /// deterministic, such as level generation.
  final Duration? maxDuration;
  final int weight;

  static const int _maxCapacity = 8;

  SolveResult solve(Board board) {
    if (board.isWon) {
      return const SolveResult(
        status: SolveStatus.solved,
        moves: [],
        nodesExpanded: 0,
        deadEnds: 0,
        childrenGenerated: 0,
      );
    }
    final capacity = board.tubes.first.capacity;
    if (capacity > _maxCapacity ||
        board.tubes.any((tube) => tube.capacity != capacity)) {
      throw ArgumentError(
        'Solver needs one capacity of at most $_maxCapacity for all tubes',
      );
    }

    final colorCount = board.colors.length;
    final start = [for (final tube in board.tubes) _encode(tube)]..sort();
    final states = <List<int>>[start];
    final parents = <int>[-1];
    final depths = <int>[0];
    final sources = <int>[0];
    final targets = <int>[0];
    final visited = <String>{_key(start, capacity)};
    final open = _BucketQueue()
      ..add(weight * (_segments(start) - colorCount), 0);

    final stopwatch = maxDuration == null ? null : (Stopwatch()..start());
    var expanded = 0;
    var deadEnds = 0;
    var generated = 0;

    SolveResult finish(SolveStatus status, List<Move> moves) => SolveResult(
      status: status,
      moves: moves,
      nodesExpanded: expanded,
      deadEnds: deadEnds,
      childrenGenerated: generated,
    );

    while (open.isNotEmpty) {
      if (expanded >= maxNodes) return finish(SolveStatus.unknown, const []);
      if (stopwatch != null &&
          expanded % 256 == 0 &&
          stopwatch.elapsed > maxDuration!) {
        return finish(SolveStatus.unknown, const []);
      }
      final node = open.removeFirst();
      final state = states[node];
      expanded++;
      var fresh = 0;

      for (var i = 0; i < state.length; i++) {
        final source = state[i];
        if (source == 0 || (i > 0 && state[i - 1] == source)) continue;
        final color = source & 0xF;
        final sourceLength = _length(source);
        final run = _run(source);
        final uniform = run == sourceLength;
        if (uniform && sourceLength == capacity) continue;

        for (var j = 0; j < state.length; j++) {
          if (j == i) continue;
          final target = state[j];
          // Identical targets give identical states. The second copy of the
          // source tube itself is still a valid target once.
          if (j > 0 && state[j - 1] == target && j - 1 != i) continue;
          if (target == 0) {
            if (uniform) continue;
          } else if (target & 0xF != color) {
            continue;
          }
          final free = capacity - _length(target);
          if (free == 0) continue;
          final amount = run < free ? run : free;

          final next = List<int>.of(state);
          next[i] = source >>> (4 * amount);
          var filled = target;
          for (var k = 0; k < amount; k++) {
            filled = (filled << 4) | color;
          }
          next[j] = filled;
          next.sort();
          generated++;
          if (!visited.add(_key(next, capacity))) continue;
          fresh++;

          final id = states.length;
          states.add(next);
          parents.add(node);
          depths.add(depths[node] + 1);
          sources.add(source);
          targets.add(target);
          if (_isWon(next, capacity)) {
            return finish(
              SolveStatus.solved,
              _replay(board, id, parents, sources, targets),
            );
          }
          open.add(depths[id] + weight * (_segments(next) - colorCount), id);
        }
      }
      if (fresh == 0) deadEnds++;
    }
    return finish(SolveStatus.unsolvable, const []);
  }

  /// Turns the path of encoded tubes back into indices on the real board.
  static List<Move> _replay(
    Board board,
    int goal,
    List<int> parents,
    List<int> sources,
    List<int> targets,
  ) {
    final path = <int>[];
    for (var id = goal; parents[id] != -1; id = parents[id]) {
      path.add(id);
    }
    final moves = <Move>[];
    var current = board;
    for (final id in path.reversed) {
      final codes = [for (final tube in current.tubes) _encode(tube)];
      final from = codes.indexOf(sources[id]);
      var to = codes.indexOf(targets[id]);
      if (to == from) to = codes.indexOf(targets[id], from + 1);
      moves.add(Move(from, to));
      current = current.pour(from, to);
    }
    return moves;
  }

  static int _encode(Tube tube) {
    var code = 0;
    for (final color in tube.units) {
      assert(color > 0 && color < 16, 'Color $color is out of range');
      code = (code << 4) | color;
    }
    return code;
  }

  static int _length(int code) {
    var length = 0;
    for (var c = code; c != 0; c >>>= 4) {
      length++;
    }
    return length;
  }

  static int _run(int code) {
    final color = code & 0xF;
    var run = 0;
    for (var c = code; c != 0 && c & 0xF == color; c >>>= 4) {
      run++;
    }
    return run;
  }

  static int _segments(List<int> state) {
    var count = 0;
    for (final code in state) {
      var previous = 0;
      for (var c = code; c != 0; c >>>= 4) {
        if (c & 0xF != previous) count++;
        previous = c & 0xF;
      }
    }
    return count;
  }

  static bool _isWon(List<int> state, int capacity) {
    for (final code in state) {
      if (code == 0) continue;
      final length = _length(code);
      if (length != capacity || _run(code) != length) return false;
    }
    return true;
  }

  static String _key(List<int> state, int capacity) {
    if (capacity <= 4) return String.fromCharCodes(state);
    return String.fromCharCodes([
      for (final code in state) ...[code & 0xFFFF, (code >>> 16) & 0xFFFF],
    ]);
  }
}

/// Priority queue for small integer priorities. Ties are last in, first out.
class _BucketQueue {
  final List<List<int>> _buckets = [];
  int _lowest = 0;
  int _length = 0;

  bool get isNotEmpty => _length > 0;

  void add(int priority, int value) {
    while (_buckets.length <= priority) {
      _buckets.add([]);
    }
    _buckets[priority].add(value);
    if (priority < _lowest) _lowest = priority;
    _length++;
  }

  int removeFirst() {
    while (_buckets[_lowest].isEmpty) {
      _lowest++;
    }
    _length--;
    return _buckets[_lowest].removeLast();
  }
}
