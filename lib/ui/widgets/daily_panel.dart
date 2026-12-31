import 'package:material_ui/material_ui.dart';

import '../../config/economy.dart';
import '../../state/app_state.dart';
import '../l10n.dart';
import '../theme/palette.dart';
import 'chunky_button.dart';
import 'common.dart';

/// The seven-day reward track and the button to today's puzzle.
class DailyPanel extends StatelessWidget {
  const DailyPanel({required this.onPlay, required this.onClose, super.key});

  final VoidCallback onPlay;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final today = app.dailyRewardIndex;
    const rewards = Economy.dailyRewards;
    return OverlayPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelTitle(context.l10n.dailyChallenge),
          const SizedBox(height: 6),
          PanelText(
            app.dailyStreak > 0
                ? context.l10n.streak(app.dailyStreak)
                : context.l10n.dailyIntro,
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final (i, reward) in rewards.indexed)
                    _Day(
                      number: i + 1,
                      reward: reward,
                      isDone: i < today || (i == today && app.isDailyDone),
                      isToday: i == today,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ChunkyButton(
            color: AppColors.mint,
            edgeColor: AppColors.mintDark,
            onPressed: app.isDailyDone ? null : onPlay,
            child: Text(
              app.isDailyDone ? context.l10n.dailyDone : context.l10n.play,
              style: TextStyle(fontSize: app.isDailyDone ? 16 : 24),
            ),
          ),
          TextButton(
            onPressed: onClose,
            child: Text(
              context.l10n.close,
              style: const TextStyle(fontSize: 17),
            ),
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.number,
    required this.reward,
    required this.isDone,
    required this.isToday,
  });

  final int number;
  final DailyReward reward;
  final bool isDone;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Container(
    width: number == 7 ? 144 : 68,
    height: 96,
    decoration: BoxDecoration(
      color: isDone ? const Color(0xFFDDF7EB) : const Color(0xFFF0F4FF),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        width: 3,
        color: isToday ? AppColors.accent : Colors.transparent,
      ),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          context.l10n.day(number),
          style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 4),
        if (isDone)
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.mint,
            size: 36,
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: RewardLabel.coins(reward.coins, size: 17),
            ),
          ),
          const SizedBox(height: 3),
          if (reward.boosters.isEmpty)
            const SizedBox(height: 18)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final MapEntry(:key, :value) in reward.boosters.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: RewardLabel.booster(key, value, size: 16),
                  ),
              ],
            ),
        ],
      ],
    ),
  );
}
