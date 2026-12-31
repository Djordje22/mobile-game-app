import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/game/difficulty_curve.dart';
import 'package:gluggle/game/generator.dart';
import 'package:gluggle/game/level.dart';
import 'package:gluggle/game/rng.dart';

void main() {
  const generator = LevelGenerator();

  test('the random sequence never changes', () {
    // These values pin level numbers to boards. Do not update them casually.
    final rng = SeededRng(1);
    expect(
      [for (var i = 0; i < 3; i++) rng.nextUint32()],
      [2693262067, 11749833, 2265367787],
    );
  });

  test('the same level number always gives the same board', () {
    for (final number in [1, 5, 23, 80, 1600]) {
      final a = generator.forLevelNumber(number);
      final b = const LevelGenerator().forLevelNumber(number);
      expect(a.board, b.board);
      expect(a.par, b.par);
    }
  });

  test('neighboring levels differ', () {
    expect(
      generator.forLevelNumber(41).board,
      isNot(generator.forLevelNumber(42).board),
    );
  });

  test('daily board depends only on the UTC date', () {
    final morning = generator.forDate(DateTime.utc(2027, 1, 5, 1));
    final evening = generator.forDate(DateTime.utc(2027, 1, 5, 23));
    final next = generator.forDate(DateTime.utc(2027, 1, 6));
    expect(morning.board, evening.board);
    expect(morning.board, isNot(next.board));
    expect(morning.kind, LevelKind.daily);
  });

  test('levels encode and decode without loss', () {
    for (final number in [1, 20, 29, 501]) {
      final level = generator.forLevelNumber(number);
      final copy = Level.decode(level.encode(), number: number);
      expect(copy.board, level.board);
      expect(copy.par, level.par);
      expect(copy.hasHiddenLayers, level.hasHiddenLayers);
    }
  });

  group('difficulty curve', () {
    test('starts with 2 to 3 colors', () {
      expect(DifficultyCurve.specFor(1).colors, 2);
      expect(DifficultyCurve.specFor(3).colors, 3);
      expect(DifficultyCurve.specFor(3).kind, LevelKind.tutorial);
    });

    test('marks hard and breather levels', () {
      expect(DifficultyCurve.kindFor(10), LevelKind.hard);
      expect(DifficultyCurve.kindFor(16), LevelKind.breather);
      expect(DifficultyCurve.kindFor(40), LevelKind.hard);
      expect(
        DifficultyCurve.specFor(16).colors,
        lessThan(DifficultyCurve.specFor(17).colors),
      );
    });

    test('never exceeds the palette', () {
      for (var level = 1; level < 3000; level++) {
        expect(
          DifficultyCurve.specFor(level).colors,
          inInclusiveRange(2, DifficultyCurve.maxColors),
        );
      }
    });
  });
}
