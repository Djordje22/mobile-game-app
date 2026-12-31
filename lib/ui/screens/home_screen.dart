import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/branding.dart';
import '../../state/app_state.dart';
import '../strings.dart';
import '../theme/palette.dart';
import '../widgets/attract_board.dart';
import '../widgets/chunky_button.dart';
import '../widgets/common.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    unawaited(
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 260),
          pageBuilder: (_, _, _) => screen,
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CoinChip(coins: app.save.coins),
                        RoundIconButton(
                          icon: Icons.settings_rounded,
                          label: Strings.settings,
                          onPressed: () =>
                              _open(context, const SettingsScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const FittedBox(child: _Logo()),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: AttractBoard(showSymbols: app.save.colorblind),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ChunkyButton(
                        radius: 30,
                        onPressed: () =>
                            _open(context, GameScreen.level(app.save.level)),
                        child: Column(
                          children: [
                            const Text(
                              Strings.play,
                              style: TextStyle(fontSize: 34, height: 1.1),
                            ),
                            Text(
                              Strings.level(app.save.level),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _DailyButton(
                      isDone: app.isDailyDone,
                      onPressed: () => _open(context, const GameScreen.daily()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The name with every letter in its own liquid color.
class _Logo extends StatelessWidget {
  const _Logo();

  static const List<int> _colors = [1, 6, 4, 3, 7, 2, 5];

  @override
  Widget build(BuildContext context) {
    final letters = Branding.appName.split('');
    return Semantics(
      label: Branding.appName,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, letter) in letters.indexed)
            Transform.translate(
              offset: Offset(0, i.isEven ? 3 : -3),
              child: Stack(
                children: [
                  Text(
                    letter,
                    style: TextStyle(
                      fontSize: 72,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 12
                        ..strokeJoin = StrokeJoin.round
                        ..color = Colors.white,
                    ),
                  ),
                  Text(
                    letter,
                    style: TextStyle(
                      fontSize: 72,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: liquids[_colors[i % _colors.length]].color,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DailyButton extends StatelessWidget {
  const _DailyButton({required this.isDone, required this.onPressed});

  final bool isDone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ChunkyButton(
    color: AppColors.panel,
    edgeColor: const Color(0xFFAFC1EF),
    padding: const EdgeInsets.fromLTRB(16, 12, 18, 12),
    onPressed: isDone ? null : onPressed,
    child: Row(
      children: [
        Icon(
          isDone ? Icons.check_circle_rounded : Icons.calendar_month_rounded,
          color: isDone ? AppColors.mint : AppColors.accent,
          size: 34,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                Strings.dailyChallenge,
                style: TextStyle(color: AppColors.ink, fontSize: 19),
              ),
              Text(
                isDone ? Strings.dailyDone : Strings.dailyReady,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  color: AppColors.inkSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
