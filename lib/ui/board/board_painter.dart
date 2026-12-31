import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../theme/skins.dart';
import 'board_layout.dart';
import 'board_scene.dart';
import 'tube_physics.dart';

/// A stretch of one color inside a tube, in units.
typedef _Layer = ({int color, double amount});

class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.scene,
    required this.layout,
    required this.showSymbols,
    required this.style,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final BoardScene scene;
  final BoardLayout layout;
  final bool showSymbols;
  final TubeStyle style;

  double get _w => layout.tubeWidth;
  double get _h => layout.tubeHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final flying = {for (final pour in scene.active) pour.move.from: pour};
    final receiving = {
      for (final pour in scene.active)
        if (!pour.landed) pour.move.to: pour,
    };
    for (var i = 0; i < scene.tubes.length; i++) {
      if (!flying.containsKey(i)) _paintStanding(canvas, i, receiving[i]);
    }
    for (final pour in scene.active) {
      _paintFlying(canvas, pour);
    }
    _paintDroplets(canvas);
    _paintPointer(canvas);
  }

  void _paintStanding(Canvas canvas, int index, Pour? incoming) {
    final tube = scene.tubes[index];
    final lift = Curves.easeOutBack.transform(tube.lift);
    final shake = tube.shake <= 0
        ? 0.0
        : math.sin(tube.shake * 48) *
              _w *
              0.09 *
              (tube.shake / BoardScene.shakeSeconds);
    final origin =
        layout.homes[index] + Offset(shake, -_w * BoardScene.liftFactor * lift);

    _paintShadow(canvas, layout.homes[index], tube.lift);
    if (tube.glow case final glow?) _paintGlow(canvas, origin, glow);

    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    final layers = _layersOf(tube);
    if (incoming != null && incoming.filled > 0) {
      layers.add((color: incoming.event.color, amount: incoming.filled));
    }
    _paintGlassBack(canvas);
    _paintLiquid(canvas, layers, angle: 0, direction: 1);
    if (showSymbols || tube.hidden > 0) _paintSymbols(canvas, tube, 1);
    canvas.restore();

    if (incoming != null) _paintStream(canvas, incoming);

    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    _paintGlassFront(canvas);
    if (tube.cork > 0) _paintCork(canvas, tube.cork);
    canvas.restore();
  }

  void _paintFlying(Canvas canvas, Pour pour) {
    final tube = scene.tubes[pour.move.from];
    final pose = scene.poseOf(pour, layout);
    final layers = _layersOf(tube);
    if (!pour.landed) {
      var drained = pour.drained;
      while (drained > 0 && layers.isNotEmpty) {
        final top = layers.removeLast();
        if (top.amount > drained) {
          layers.add((color: top.color, amount: top.amount - drained));
          break;
        }
        drained -= top.amount;
      }
    }

    canvas.save();
    canvas.translate(pose.pivot.dx, pose.pivot.dy);
    canvas.rotate(pose.angle * pour.direction);
    canvas.translate(pour.direction > 0 ? -_w : 0, 0);
    _paintGlassBack(canvas);
    _paintLiquid(canvas, layers, angle: pose.angle, direction: pour.direction);
    if (showSymbols || tube.hidden > 0) {
      final fade = (1 - pose.angle / 0.35).clamp(0.0, 1.0);
      if (fade > 0) _paintSymbols(canvas, tube, fade);
    }
    _paintGlassFront(canvas);
    canvas.restore();
  }

  /// Merges neighboring units of the same visible color.
  List<_Layer> _layersOf(VisualTube tube) {
    final layers = <_Layer>[];
    for (var i = 0; i < tube.units.length; i++) {
      final color = tube.colorAt(i);
      if (layers.isNotEmpty && layers.last.color == color) {
        layers.last = (color: color, amount: layers.last.amount + 1);
      } else {
        layers.add((color: color, amount: 1));
      }
    }
    return layers;
  }

  /// Draws layers from the top down, each one filling everything below its
  /// surface, so lower layers simply cover the ones above.
  void _paintLiquid(
    Canvas canvas,
    List<_Layer> layers, {
    required double angle,
    required int direction,
  }) {
    if (layers.isEmpty) return;
    canvas.save();
    canvas.clipPath(_interior);
    var level = layers.fold(0.0, (sum, layer) => sum + layer.amount);
    final flatness = (1 - angle / 0.25).clamp(0.0, 1.0);
    for (var i = layers.length - 1; i >= 0; i--) {
      final color = liquids[layers[i].color].color;
      final surface = TubePhysics.surface(
        level: level * layout.unitHeight,
        angle: angle,
        width: _w,
      );
      final right = direction > 0 ? surface.lipSide : surface.farSide;
      final left = direction > 0 ? surface.farSide : surface.lipSide;
      canvas.drawPath(
        Path()
          ..moveTo(-1, _h - left)
          ..lineTo(_w + 1, _h - right)
          ..lineTo(_w + 1, _h + 1)
          ..lineTo(-1, _h + 1)
          ..close(),
        Paint()..color = color,
      );
      final isTop = i == layers.length - 1;
      if (flatness > 0) {
        // The surface seen slightly from above.
        final tint = Color.lerp(color, Colors.white, isTop ? 0.42 : 0.16)!;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(_w / 2, _h - level * layout.unitHeight),
            width: _w * 0.94,
            height: _w * (isTop ? 0.2 : 0.14),
          ),
          Paint()..color = tint.withValues(alpha: flatness),
        );
      }
      level -= layers[i].amount;
    }
    // Shared shading gives every liquid a round, glossy body.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, _w, _h),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x14000000),
            Color(0x40FFFFFF),
            Color(0x00FFFFFF),
            Color(0x26000000),
          ],
          stops: [0, 0.24, 0.52, 1],
        ).createShader(Rect.fromLTWH(0, 0, _w, _h)),
    );
    canvas.restore();
  }

  Path get _interior => Path()
    ..addRRect(
      RRect.fromLTRBAndCorners(
        0,
        0,
        _w,
        _h,
        bottomLeft: Radius.circular(_w * style.cornerFactor),
        bottomRight: Radius.circular(_w * style.cornerFactor),
      ),
    );

  void _paintGlassBack(Canvas canvas) {
    canvas.drawPath(_interior, Paint()..color = style.glass);
  }

  void _paintGlassFront(Canvas canvas) {
    final stroke = math.max(1.6, _w * 0.055);
    canvas.drawPath(
      _interior,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = style.edge,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(_w * 0.15, _w * 0.36, _w * 0.1, _h - _w * 1.05),
        Radius.circular(_w * 0.05),
      ),
      Paint()..color = const Color(0x8CFFFFFF),
    );
    if (style.hasTicks) {
      final tick = Paint()
        ..color = style.edge.withValues(alpha: 0.75)
        ..strokeWidth = stroke * 0.7
        ..strokeCap = StrokeCap.round;
      for (var unit = 1; unit <= layout.capacity; unit++) {
        final y = _h - unit * layout.unitHeight;
        canvas.drawLine(Offset(_w * 0.72, y), Offset(_w * 0.94, y), tick);
      }
    }
    final rim = RRect.fromRectAndRadius(
      Rect.fromLTWH(-_w * 0.09, -_w * 0.07, _w * 1.18, _w * 0.18),
      Radius.circular(_w * 0.09),
    );
    canvas.drawRRect(rim, Paint()..color = style.rim);
    canvas.drawRRect(
      rim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = style.edge,
    );
  }

  void _paintShadow(Canvas canvas, Offset home, double lift) {
    canvas.drawOval(
      Rect.fromCenter(
        center: home + Offset(_w / 2, _h + _w * 0.1),
        width: _w * (0.95 - 0.2 * lift),
        height: _w * 0.2,
      ),
      Paint()..color = AppColors.ink.withValues(alpha: 0.1 - 0.04 * lift),
    );
  }

  void _paintGlow(Canvas canvas, Offset origin, double age) {
    final t = age / BoardScene.glowSeconds;
    final spread = _w * 0.35 * Curves.easeOut.transform(t);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          origin.dx - spread,
          origin.dy - spread,
          _w + spread * 2,
          _h + spread * 2,
        ),
        Radius.circular(_w * 0.5 + spread),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.85 * (1 - t)),
    );
  }

  void _paintCork(Canvas canvas, double progress) {
    final drop = Curves.bounceOut.transform(progress);
    canvas.save();
    canvas.translate(0, -_w * 0.9 * (1 - drop));
    final alpha = (progress * 4).clamp(0.0, 1.0);
    final body = RRect.fromRectAndCorners(
      Rect.fromLTWH(_w * 0.08, -_w * 0.3, _w * 0.84, _w * 0.5),
      topLeft: Radius.circular(_w * 0.14),
      topRight: Radius.circular(_w * 0.14),
      bottomLeft: Radius.circular(_w * 0.08),
      bottomRight: Radius.circular(_w * 0.08),
    );
    canvas.drawRRect(
      body,
      Paint()..color = style.cork.withValues(alpha: alpha),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(_w * 0.17, -_w * 0.24, _w * 0.5, _w * 0.1),
        Radius.circular(_w * 0.05),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.4 * alpha),
    );
    canvas.restore();
  }

  void _paintStream(Canvas canvas, Pour pour) {
    if (pour.pouring <= 0 || pour.landed) return;
    final p = pour.pouring;
    final pose = scene.poseOf(pour, layout);
    final target = scene.tubes[pour.move.to];
    final top = pose.pivot + Offset(pour.direction * _w * 0.05, 0);
    final surface =
        layout.homes[pour.move.to].dy +
        _h -
        (target.units.length + pour.filled) * layout.unitHeight;
    final head = Curves.easeIn.transform((p / 0.14).clamp(0.0, 1.0));
    final tail = Curves.easeIn.transform(((p - 0.88) / 0.12).clamp(0.0, 1.0));
    final from = top.dy + (surface - top.dy) * tail;
    final to = top.dy + (surface - top.dy) * head;
    if (to - from < 0.5) return;

    final color = liquids[pour.event.color].color;
    final swell = 1 + 0.12 * math.sin(scene.clock * 38);
    final width = _w * 0.21 * swell;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(top.dx - width / 2, from, top.dx + width / 2, to),
        Radius.circular(width / 2),
      ),
      Paint()..color = color,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          top.dx - width * 0.28,
          from + width * 0.4,
          top.dx - width * 0.06,
          math.max(from + width * 0.4, to - width * 0.4),
        ),
        Radius.circular(width * 0.1),
      ),
      Paint()..color = const Color(0x66FFFFFF),
    );
    if (head >= 1 && tail < 1) {
      final ripple = 0.4 + 0.12 * math.sin(scene.clock * 30);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(top.dx, surface),
          width: _w * ripple,
          height: _w * 0.11,
        ),
        Paint()..color = Color.lerp(color, Colors.white, 0.65)!,
      );
    }
  }

  void _paintSymbols(Canvas canvas, VisualTube tube, double opacity) {
    for (var i = 0; i < tube.units.length; i++) {
      final color = tube.colorAt(i);
      if (!showSymbols && color != hiddenColor) continue;
      final glyph = _glyph(liquids[color].symbol, _w * 0.44, opacity);
      glyph.paint(
        canvas,
        Offset(
          (_w - glyph.width) / 2,
          _h - (i + 0.5) * layout.unitHeight - glyph.height / 2,
        ),
      );
    }
  }

  static final Map<(IconData, int, int), TextPainter> _glyphs = {};

  static TextPainter _glyph(IconData icon, double size, double opacity) {
    final key = (icon, size.round(), (opacity * 10).round());
    return _glyphs.putIfAbsent(key, () {
      final alpha = 0.92 * key.$3 / 10;
      return TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: key.$2.toDouble(),
            color: Colors.white.withValues(alpha: alpha),
            shadows: [
              Shadow(
                color: AppColors.ink.withValues(alpha: 0.55 * key.$3 / 10),
                blurRadius: 2.5,
              ),
            ],
          ),
        ),
      )..layout();
    });
  }

  void _paintDroplets(Canvas canvas) {
    for (final drop in scene.droplets) {
      final life = 1 - drop.age / Droplet.lifetime;
      canvas.drawCircle(
        drop.position,
        drop.radius * (0.4 + 0.6 * life),
        Paint()..color = liquids[drop.color].color.withValues(alpha: life),
      );
    }
  }

  void _paintPointer(Canvas canvas) {
    final index = scene.controller.pointedTube;
    if (index == null || index >= layout.homes.length) return;
    final bounce = math.sin(scene.clock * 6).abs() * _w * 0.16;
    final lift = scene.tubes[index].lift * _w * BoardScene.liftFactor;
    final tip = layout.homes[index] + Offset(_w / 2, -_w * 0.2 - bounce - lift);
    final size = _w * 0.26;
    final arrow = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - size, tip.dy - size)
      ..lineTo(tip.dx - size * 0.42, tip.dy - size)
      ..lineTo(tip.dx - size * 0.42, tip.dy - size * 1.9)
      ..lineTo(tip.dx + size * 0.42, tip.dy - size * 1.9)
      ..lineTo(tip.dx + size * 0.42, tip.dy - size)
      ..lineTo(tip.dx + size, tip.dy - size)
      ..close();
    canvas
      ..drawPath(
        arrow,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = _w * 0.14
          ..color = Colors.white,
      )
      ..drawPath(arrow, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(BoardPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.showSymbols != showSymbols ||
      oldDelegate.style != style ||
      oldDelegate.scene != scene;
}
