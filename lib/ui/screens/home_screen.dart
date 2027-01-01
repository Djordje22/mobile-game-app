import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/branding.dart';
import '../../config/monetization_config.dart';
import '../../state/app_state.dart';
import '../../store/products.dart';
import '../l10n.dart';
import '../theme/palette.dart';
import '../widgets/attract_board.dart';
import '../widgets/chunky_button.dart';
import '../widgets/common.dart';
import '../widgets/daily_panel.dart';
import '../widgets/store_widgets.dart';
import '../widgets/update_panel.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _isDailyOpen = false;
  bool _isNoAdsOpen = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        AppScope.read(context).onResume();
        unawaited(_followReminder());
      },
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_followReminder()),
    );
  }

  /// A tapped reminder leads straight to the Daily Challenge.
  Future<void> _followReminder() async {
    if (!mounted) return;
    final app = AppScope.read(context);
    if (!await app.takeReminderTap() || !mounted || app.isDailyDone) return;
    setState(() => _isDailyOpen = true);
  }

  /// Shows the finished day on the reward track when the player comes back.
  Future<void> _playDaily() async {
    setState(() => _isDailyOpen = false);
    await _open(const GameScreen.daily());
    if (mounted && AppScope.read(context).isDailyDone) {
      setState(() => _isDailyOpen = true);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _open(Widget screen) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => screen,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: GameBackground(
        child: ListenableBuilder(
          listenable: app.updates,
          builder: (context, _) => Stack(
            fit: StackFit.expand,
            children: [
              _buildMenu(app),
              if (_isDailyOpen)
                DailyPanel(
                  onClose: () => setState(() => _isDailyOpen = false),
                  onPlay: () => unawaited(_playDaily()),
                ),
              if (_isNoAdsOpen)
                NoAdsPanel(onClose: () => setState(() => _isNoAdsOpen = false)),
              if (app.updates.shouldPrompt) UpdatePanel(updates: app.updates),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenu(AppState app) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  CoinChip(coins: app.save.coins),
                  const Spacer(),
                  if (app.updates.hasUpdate) ...[
                    RoundIconButton(
                      icon: Icons.download_rounded,
                      label: context.l10n.updateNow,
                      isHighlighted: true,
                      onPressed: app.updates.showPrompt,
                    ),
                    const SizedBox(width: 10),
                  ],
                  if (app.sellsNoAds) ...[
                    ChunkyButton(
                      color: AppColors.panel,
                      edgeColor: const Color(0xFFB5C6F0),
                      padding: const EdgeInsets.all(5),
                      radius: 16,
                      semanticLabel: context.l10n.product(StoreProduct.noAds),
                      onPressed: () => setState(() => _isNoAdsOpen = true),
                      child: const NoAdsIcon(size: 34),
                    ),
                    const SizedBox(width: 10),
                  ],
                  RoundIconButton(
                    icon: Icons.settings_rounded,
                    label: context.l10n.settings,
                    onPressed: () => _open(const SettingsScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const FittedBox(child: _Logo()),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: AttractBoard(),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ChunkyButton(
                  radius: 30,
                  onPressed: () => _open(GameScreen.level(app.save.level)),
                  child: Column(
                    children: [
                      Text(
                        context.l10n.play,
                        style: const TextStyle(fontSize: 34, height: 1.1),
                      ),
                      Text(
                        context.l10n.level(app.save.level),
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
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _DailyButton(
                        isDone: app.isDailyDone,
                        streak: app.dailyStreak,
                        onPressed: () => setState(() => _isDailyOpen = true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ChunkyButton(
                      color: AppColors.gold,
                      edgeColor: AppColors.goldDark,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      onPressed: () => _open(const ShopScreen()),
                      child: SizedBox(
                        width: 64,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.storefront_rounded, size: 30),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                context.l10n.shop,
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (MonetizationConfig.homeBanner && app.showsGameBanner)
                app.ads.banner('home'),
            ],
          ),
        ),
      ),
    ),
  );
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
  const _DailyButton({
    required this.isDone,
    required this.streak,
    required this.onPressed,
  });

  final bool isDone;
  final int streak;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ChunkyButton(
    color: AppColors.panel,
    edgeColor: const Color(0xFFAFC1EF),
    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
    onPressed: onPressed,
    child: Row(
      children: [
        Icon(
          isDone ? Icons.check_circle_rounded : Icons.calendar_month_rounded,
          color: isDone ? AppColors.mint : AppColors.accent,
          size: 34,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.dailyChallenge,
                textAlign: TextAlign.start,
                style: const TextStyle(color: AppColors.ink, fontSize: 19),
              ),
              Text(
                streak > 0
                    ? context.l10n.streak(streak)
                    : context.l10n.dailyReady,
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
