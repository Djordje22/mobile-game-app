import 'dart:math' as math;
import 'dart:ui';

/// Where every tube sits, for a given board size and tube count.
class BoardLayout {
  const BoardLayout._({
    required this.tubeWidth,
    required this.capacity,
    required this.homes,
    required this._pitch,
    required this._rowHeight,
  });

  factory BoardLayout.compute({
    required Size size,
    required int tubeCount,
    required int capacity,
    double maxTubeWidth = 74,
  }) {
    final heightFactor = capacity * unitFactor + headroomFactor;
    var best = 0.0;
    var rows = 1;
    for (var r = 1; r <= 3 && r <= tubeCount; r++) {
      final perRow = (tubeCount / r).ceil();
      final byWidth = size.width / (perRow * _pitchFactor + _sideFactor);
      final byHeight = size.height / (r * (heightFactor + _rowGapFactor));
      final width = math.min(byWidth, byHeight);
      if (width > best) {
        best = width;
        rows = r;
      }
    }
    final width = math.min(best, maxTubeWidth);
    final pitch = width * _pitchFactor;
    final tubeHeight = width * heightFactor;
    final rowHeight = width * (heightFactor + _rowGapFactor);
    final top =
        (size.height - rows * rowHeight) / 2 + width * _rowGapFactor * 0.75;

    // Longer rows come first when the count does not divide evenly.
    final homes = <Offset>[];
    var left = tubeCount;
    for (var row = 0; row < rows; row++) {
      final count = (left / (rows - row)).ceil();
      left -= count;
      final startX = (size.width - count * pitch) / 2 + (pitch - width) / 2;
      for (var i = 0; i < count; i++) {
        homes.add(Offset(startX + i * pitch, top + row * rowHeight));
      }
    }
    assert(homes.length == tubeCount, 'Every tube needs a place');
    assert(tubeHeight <= rowHeight, 'Rows must not overlap');
    return BoardLayout._(
      tubeWidth: width,
      capacity: capacity,
      homes: homes,
      pitch: pitch,
      rowHeight: rowHeight,
    );
  }

  /// Height of one color unit, relative to the tube width.
  static const double unitFactor = 0.82;

  /// Empty space between a full tube's liquid and its lip.
  static const double headroomFactor = 0.42;
  static const double _pitchFactor = 1.4;
  static const double _sideFactor = 0.25;
  static const double _rowGapFactor = 0.95;

  final double tubeWidth;
  final int capacity;

  /// Top-left corner of each tube at rest.
  final List<Offset> homes;
  final double _pitch;
  final double _rowHeight;

  double get unitHeight => tubeWidth * unitFactor;
  double get tubeHeight => tubeWidth * (capacity * unitFactor + headroomFactor);

  /// Index of the tube whose cell contains [point], or null.
  int? hitTest(Offset point) {
    final padX = (_pitch - tubeWidth) / 2;
    final padY = (_rowHeight - tubeHeight) / 2;
    for (var i = 0; i < homes.length; i++) {
      final cell = Rect.fromLTRB(
        homes[i].dx - padX,
        homes[i].dy - padY * 1.5,
        homes[i].dx + tubeWidth + padX,
        homes[i].dy + tubeHeight + padY * 0.5,
      );
      if (cell.contains(point)) return i;
    }
    return null;
  }
}
