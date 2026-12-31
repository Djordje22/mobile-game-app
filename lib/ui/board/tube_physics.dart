import 'dart:math' as math;

/// Geometry of liquid in a tilted tube, treated as a [width] by [height]
/// rectangle. The liquid's surface always stays level in the world.
abstract final class TubePhysics {
  static const double maxTilt = 86 * math.pi / 180;

  /// Tilt at which liquid that stands [level] high just reaches the lip.
  static double pourAngle({
    required double level,
    required double width,
    required double height,
  }) {
    if (level <= 0) return maxTilt;
    final tangent = level >= height / 2
        ? 2 * (height - level) / width
        : height * height / (2 * width * level);
    return math.min(math.atan(tangent), maxTilt);
  }

  /// Height of the surface at the low (lip) wall and at the high wall, both
  /// measured from the bottom of the tube. The volume stays the same at every
  /// [angle]. The high-wall value is negative once the bottom is exposed.
  static ({double lipSide, double farSide}) surface({
    required double level,
    required double angle,
    required double width,
  }) {
    final tangent = math.tan(angle);
    final rise = width * tangent;
    if (level >= rise / 2) {
      return (lipSide: level + rise / 2, farSide: level - rise / 2);
    }
    final lipSide = math.sqrt(2 * width * level * tangent);
    return (lipSide: lipSide, farSide: lipSide - rise);
  }
}
