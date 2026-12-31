import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Sky gradient with a few large, still bubbles.
class SkyBackground extends StatelessWidget {
  const SkyBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.skyTop, AppColors.skyBottom],
      ),
    ),
    child: CustomPaint(painter: const _BubblePainter(), child: child),
  );
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter();

  /// Center (relative to the size) and radius (relative to the width).
  static const List<(double, double, double)> _bubbles = [
    (0.08, 0.16, 0.16),
    (0.93, 0.3, 0.22),
    (0.18, 0.62, 0.1),
    (0.85, 0.78, 0.13),
    (0.3, 0.95, 0.24),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x4DFFFFFF);
    for (final (x, y, radius) in _bubbles) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * y),
        size.width * radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BubblePainter oldDelegate) => false;
}

class CoinIcon extends StatelessWidget {
  const CoinIcon({this.size = 22, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.gold,
      border: Border.all(color: AppColors.goldDark, width: size * 0.1),
    ),
    child: Icon(
      Icons.water_drop_rounded,
      size: size * 0.55,
      color: Colors.white,
    ),
  );
}

/// White pill with the coin balance.
class CoinChip extends StatelessWidget {
  const CoinChip({required this.coins, super.key});

  final int coins;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
    decoration: BoxDecoration(
      color: AppColors.panel,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CoinIcon(),
        const SizedBox(width: 7),
        TweenAnimationBuilder<double>(
          tween: Tween(end: coins.toDouble()),
          duration: const Duration(milliseconds: 600),
          builder: (context, value, _) => Text(
            '${value.round()}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

/// Dimmed backdrop with a card that pops in.
class OverlayPanel extends StatelessWidget {
  const OverlayPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 320),
    builder: (context, t, child) => ColoredBox(
      color: AppColors.ink.withValues(alpha: 0.45 * t),
      child: Center(
        child: Opacity(
          opacity: t,
          child: Transform.scale(
            scale: 0.8 + 0.2 * Curves.easeOutBack.transform(t),
            child: child,
          ),
        ),
      ),
    ),
    child: Container(
      constraints: const BoxConstraints(maxWidth: 380),
      margin: const EdgeInsets.all(28),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(32),
      ),
      child: child,
    ),
  );
}
