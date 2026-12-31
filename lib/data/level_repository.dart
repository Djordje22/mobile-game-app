import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';

import '../game/difficulty_curve.dart';
import '../game/generator.dart';
import '../game/level.dart';

/// Serves levels from the bundled pack, and generates them beyond its end.
class LevelRepository {
  LevelRepository._(this._pack);

  static const String _asset = 'assets/levels/levels.json';

  final List<String> _pack;

  static Future<LevelRepository> load([AssetBundle? bundle]) async {
    final text = await (bundle ?? rootBundle).loadString(_asset, cache: false);
    final json = jsonDecode(text) as Map<String, Object?>;
    return LevelRepository._((json['levels']! as List<Object?>).cast());
  }

  int get packSize => _pack.length;

  Future<Level> level(int number) async {
    if (number <= _pack.length) {
      return Level.decode(
        _pack[number - 1],
        number: number,
        kind: DifficultyCurve.kindFor(number),
      );
    }
    return Isolate.run(() => const LevelGenerator().forLevelNumber(number));
  }

  Future<Level> daily(DateTime date) =>
      Isolate.run(() => const LevelGenerator().forDate(date));
}
