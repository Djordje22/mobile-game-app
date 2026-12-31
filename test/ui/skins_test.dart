import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/ui/theme/palette.dart';
import 'package:gluggle/ui/theme/skins.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // The gray liquid was once nearly invisible on the dark backdrops.
  test('every liquid stands out from empty glass in every skin', () {
    for (final backdrop in Backdrop.all) {
      for (final skin in TubeStyle.all) {
        final style = skin.on(backdrop);
        for (final height in [0.15, 0.5, 0.85]) {
          final behind = Color.lerp(backdrop.top, backdrop.bottom, height)!;
          final glass = Color.alphaBlend(style.glass, behind);
          for (var i = 0; i < liquids.length; i++) {
            expect(
              _difference(glass, liquids[i].color),
              greaterThan(25),
              reason: 'liquid $i in ${style.name} on ${backdrop.name}',
            );
          }
        }
      }
    }
  });

  test('a dark backdrop changes only the glass', () {
    final night = Backdrop.byId('bg_night');
    for (final skin in TubeStyle.all) {
      final style = skin.on(night);
      expect(style.id, skin.id);
      expect(style.edge, skin.edge);
      expect(style.cornerFactor, skin.cornerFactor);
      expect(style.hasTicks, skin.hasTicks);
      expect(style.glass, skin.glassOnDark);
    }
  });
}

/// CIE76 color difference. About 2 is just noticeable side by side.
double _difference(Color a, Color b) {
  final (l1, a1, b1) = _lab(a);
  final (l2, a2, b2) = _lab(b);
  return math.sqrt(
    math.pow(l1 - l2, 2) + math.pow(a1 - a2, 2) + math.pow(b1 - b2, 2),
  );
}

(double, double, double) _lab(Color color) {
  double linear(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double curve(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
  final r = linear(color.r);
  final g = linear(color.g);
  final b = linear(color.b);
  final x = curve((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047);
  final y = curve(0.2126 * r + 0.7152 * g + 0.0722 * b);
  final z = curve((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883);
  return (116 * y - 16, 500 * (x - y), 200 * (y - z));
}
