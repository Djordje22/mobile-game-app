import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/economy.dart';
import '../../state/app_state.dart';
import '../l10n.dart';
import '../theme/palette.dart';
import '../theme/skins.dart';

/// Selected background with a few large, still bubbles.
class GameBackground extends StatelessWidget {
  const GameBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final backdrop = AppScope.of(context).backdrop;
    final icons = backdrop.isDark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: icons,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: icons,
      ),
      child: BackdropView(backdrop: backdrop, child: child),
    );
  }
}

/// Paints one background. Also used for the previews in the shop.
class BackdropView extends StatelessWidget {
  const BackdropView({required this.backdrop, this.child, super.key});

  final Backdrop backdrop;
  final Widget? child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [backdrop.top, backdrop.bottom],
      ),
    ),
    child: CustomPaint(
      painter: _BubblePainter(backdrop.bubble),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: backdrop.ink),
        child: child ?? const SizedBox.expand(),
      ),
    ),
  );
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter(this.color);

  final Color color;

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
    final paint = Paint()..color = color;
    canvas.clipRect(Offset.zero & size);
    for (final (x, y, radius) in _bubbles) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * y),
        size.width * radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BubblePainter oldDelegate) => oldDelegate.color != color;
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
  Widget build(BuildContext context) => ConstrainedBox(
    // A fortune must not push the buttons off a small screen.
    constraints: const BoxConstraints(maxWidth: 116),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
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
                context.l10n.number(value.round()),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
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
      // The background may be dark, but panels are always light.
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.ink),
        child: child,
      ),
    ),
  );
}

class PanelTitle extends StatelessWidget {
  const PanelTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
  );
}

class PanelText extends StatelessWidget {
  const PanelText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 16, color: AppColors.inkSoft),
  );
}

IconData boosterIcon(Booster booster) => switch (booster) {
  Booster.undo => Icons.undo_rounded,
  Booster.tube => Icons.add_rounded,
  Booster.hint => Icons.lightbulb_rounded,
  Booster.skip => Icons.skip_next_rounded,
};

/// "+50 coins" or "+1 hint" with its icon.
class RewardLabel extends StatelessWidget {
  const RewardLabel.coins(this.count, {this.size = 30, super.key})
    : booster = null;

  const RewardLabel.booster(
    Booster this.booster,
    this.count, {
    this.size = 30,
    super.key,
  });

  final Booster? booster;
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      switch (booster) {
        null => CoinIcon(size: size),
        final booster => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: booster == Booster.hint ? AppColors.gold : AppColors.mint,
          ),
          child: Icon(
            boosterIcon(booster),
            size: size * 0.7,
            color: Colors.white,
          ),
        ),
      },
      SizedBox(width: size * 0.25),
      Text(
        '+$count',
        style: TextStyle(
          fontSize: size * 0.9,
          height: 1.1,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
    ],
  );
}
