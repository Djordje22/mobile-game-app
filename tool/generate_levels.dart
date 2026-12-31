// Pre-generates and verifies the bundled level pack.
//
// Usage: dart run tool/generate_levels.dart [count]
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:gluggle/game/generator.dart';

Future<void> main(List<String> args) async {
  final count = args.isEmpty ? 1500 : int.parse(args.first);
  final workers = math.max(1, Platform.numberOfProcessors - 2);
  final stopwatch = Stopwatch()..start();

  // Interleave levels so every worker gets a mix of easy and hard ones.
  final parts = await Future.wait([
    for (var w = 0; w < workers; w++)
      Isolate.run(() => _generate(w + 1, count, workers)),
  ]);
  final levels = List<String>.filled(count, '');
  for (final part in parts) {
    part.forEach((number, text) => levels[number - 1] = text);
  }

  final file = File('assets/levels/levels.json');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(
    '${const JsonEncoder.withIndent(' ').convert({'version': 1, 'levels': levels})}\n',
  );
  stdout.writeln(
    'Wrote $count levels (${file.lengthSync() ~/ 1024} KB) '
    'in ${stopwatch.elapsed.inSeconds} s',
  );
}

Map<int, String> _generate(int first, int count, int step) {
  const generator = LevelGenerator();
  return {
    for (var number = first; number <= count; number += step)
      number: generator.forLevelNumber(number).encode(),
  };
}
