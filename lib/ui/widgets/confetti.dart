import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// One burst of confetti that falls over the whole area.
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();
  late final List<_Piece> _pieces = _createPieces();

  static List<_Piece> _createPieces() {
    final random = math.Random();
    return [
      for (var i = 0; i < 90; i++)
        _Piece(
          x: random.nextDouble(),
          delay: random.nextDouble() * 0.3,
          speed: 0.75 + random.nextDouble() * 0.7,
          sway: random.nextDouble() * math.pi * 2,
          spin: (random.nextDouble() - 0.5) * 22,
          size: 7 + random.nextDouble() * 8,
          color: liquids[1 + random.nextInt(liquids.length - 1)].color,
        ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ConfettiPainter(_controller, _pieces),
    ),
  );
}

class _Piece {
  const _Piece({
    required this.x,
    required this.delay,
    required this.speed,
    required this.sway,
    required this.spin,
    required this.size,
    required this.color,
  });

  final double x;
  final double delay;
  final double speed;
  final double sway;
  final double spin;
  final double size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation, this.pieces) : super(repaint: animation);

  final Animation<double> animation;
  final List<_Piece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in pieces) {
      final t = (animation.value - piece.delay) / (1 - piece.delay);
      if (t <= 0 || t >= 1) continue;
      final y = -20 + (size.height + 60) * t * piece.speed;
      final x = piece.x * size.width + math.sin(t * 9 + piece.sway) * 22;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * t)
        ..scale(1, math.cos(t * 14 + piece.sway))
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size * 0.62,
            ),
            const Radius.circular(2),
          ),
          Paint()
            ..color = piece.color.withValues(
              alpha: ((1 - t) * 4).clamp(0.0, 1.0),
            ),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
