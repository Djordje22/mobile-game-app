/// Small deterministic random number generator (mulberry32).
///
/// `dart:math`'s `Random(seed)` does not promise the same sequence across Dart
/// versions or platforms. Level numbers must map to the same board forever, so
/// the game uses its own generator.
class SeededRng {
  SeededRng(int seed) : _state = seed & _mask;

  static const int _mask = 0xFFFFFFFF;

  int _state;

  /// Next value in the range 0 to 2^32 - 1.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _state;
    t = _mul32(t ^ (t >>> 15), t | 1);
    t ^= (t + _mul32(t ^ (t >>> 7), t | 61)) & _mask;
    return (t ^ (t >>> 14)) & _mask;
  }

  /// Uniform-enough value in the range 0 to [max] - 1.
  int nextInt(int max) => nextUint32() % max;

  void shuffle<T>(List<T> items) {
    for (var i = items.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = items[i];
      items[i] = items[j];
      items[j] = tmp;
    }
  }

  /// 32-bit multiplication that never exceeds 53 bits, so it is web-safe too.
  static int _mul32(int a, int b) {
    final low = a & 0xFFFF;
    final high = (a >>> 16) & 0xFFFF;
    return (low * b + (((high * b) & 0xFFFF) << 16)) & _mask;
  }
}

/// Mixes several integers into one 32-bit seed.
int mixSeed(int a, int b, [int c = 0]) {
  var h = 0x811C9DC5;
  for (final value in [a, b, c]) {
    for (var shift = 0; shift < 32; shift += 8) {
      h ^= (value >>> shift) & 0xFF;
      h = SeededRng._mul32(h, 0x01000193);
    }
  }
  return h;
}
