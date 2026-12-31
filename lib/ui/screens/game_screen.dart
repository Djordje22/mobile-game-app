import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/economy.dart';
import '../../game/difficulty_curve.dart';
import '../../game/level.dart';
import '../../services/audio_service.dart';
import '../../state/app_state.dart';
import '../board/board_view.dart';
import '../board/game_controller.dart';
import '../strings.dart';
import '../theme/palette.dart';
import '../widgets/chunky_button.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen.level(int this.number, {super.key});

  const GameScreen.daily({super.key}) : number = null;

  /// Level to open, or null for the Daily Challenge.
  final int? number;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameController? _controller;
  ({WinReward reward, int stars})? _win;

  /// Price of the booster the player could not afford.
  int? _missing;
  String? _tip;
  bool _stuckDismissed = false;
  bool _boardSettled = true;
  Timer? _winTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_load(widget.number));
  }

  @override
  void dispose() {
    _winTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  AppState get _app => AppScope.read(context);

  Future<void> _load(int? number) async {
    final app = _app;
    final level = number == null
        ? await app.levels.daily(app.today)
        : await app.levels.level(number);
    if (!mounted) return;
    final previous = _controller;
    setState(() {
      _controller = GameController(level, isGuided: level.number == 1)
        ..addListener(_onChanged);
      _tip = _tipFor(level);
      _win = null;
      _stuckDismissed = false;
      _boardSettled = true;
    });
    // The old board is still mounted until this frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
  }

  void _onChanged() {
    final controller = _controller!;
    setState(() {
      if (!controller.isStuck) _stuckDismissed = false;
    });
  }

  void _onPourStart(int units) {
    _app.audio.play(Sfx.pour(units), pitchSpread: 0.07);
  }

  void _onTubeComplete() {
    _app.audio.play(Sfx.complete, volume: 0.8);
    _app.haptics.medium();
  }

  void _onSettled() {
    setState(() => _boardSettled = true);
    final controller = _controller!;
    if (!controller.isWon || _win != null) return;
    // Save right away, then let the last cork land before the panel covers it.
    final level = controller.level;
    final stars = level.starsFor(controller.moves);
    final reward = _app.completeLevel(level, moves: controller.moves);
    _winTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _app.audio.play(Sfx.win);
      _app.haptics.heavy();
      setState(() => _win = (reward: reward, stars: stars));
    });
  }

  void _onBoardEvent(BoardEvent event) {
    switch (event) {
      case PourEvent():
        _app.haptics.light();
        _boardSettled = false;
      case RejectEvent():
        _app.audio.play(Sfx.invalid, volume: 0.7);
        _app.haptics.light();
      case ResetEvent():
        _boardSettled = true;
      case SelectEvent():
        _app.audio.play(Sfx.tap, volume: 0.6);
        _app.haptics.select();
    }
  }

  /// A tip the player has not seen yet, for a level that introduces something.
  String? _tipFor(Level level) {
    const tips = {
      4: ('undo', Strings.tipUndo),
      5: ('hard', Strings.tipHard),
      6: ('hint', Strings.tipHint),
      7: ('tube', Strings.tipTube),
      DifficultyCurve.firstHiddenLevel: ('hidden', Strings.tipHidden),
    };
    if (level.kind == LevelKind.daily) return null;
    final tip = tips[level.number];
    if (tip == null || _app.save.seenTips.contains(tip.$1)) return null;
    // Saving notifies listeners, so wait until this frame is done.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _app.markTipSeen(tip.$1);
    });
    return tip.$2;
  }

  /// Pays for [booster], or explains what is missing.
  bool _pay(Booster booster) {
    final app = _app;
    final usesCoins = app.save.boosterCount(booster) == 0;
    if (!app.pay(booster)) {
      app.audio.play(Sfx.invalid);
      setState(() => _missing = Economy.prices[booster]);
      return false;
    }
    if (usesCoins) app.audio.play(Sfx.coin, volume: 0.7);
    return true;
  }

  void _undo() {
    final controller = _controller!;
    if (!controller.canUndo) return;
    if (controller.undosLeft == 0) {
      if (!_pay(Booster.undo)) return;
      controller.refillUndos();
    }
    controller.undo();
  }

  void _restart() {
    final controller = _controller!..restart();
    _app.noteRestart(controller.level);
  }

  void _addTube() {
    final controller = _controller!;
    if (controller.canAddTube && _pay(Booster.tube)) controller.addTube();
  }

  void _skip() {
    final level = _controller!.level;
    if (!_app.canSkip(level) || !_pay(Booster.skip)) return;
    _app.skipLevel(level);
    unawaited(_load(level.number + 1));
  }

  Future<void> _hint() async {
    final controller = _controller!;
    if (!_app.canPay(Booster.hint)) {
      _pay(Booster.hint);
      return;
    }
    // Free when the same hint is still showing or there is nothing to show.
    if (controller.hint != null) return;
    final result = await controller.requestHint();
    if (!mounted) return;
    switch (result) {
      case HintResult.shown:
        _pay(Booster.hint);
      case HintResult.noSolution:
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text(Strings.noHint),
            ),
          );
      case HintResult.ignored:
        break;
    }
  }

  void _next() {
    final level = _controller!.level;
    if (level.kind == LevelKind.daily) {
      Navigator.of(context).pop();
      return;
    }
    _app.maybeAskForReview(level: level, stars: _win!.stars);
    unawaited(_load(level.number + 1));
  }

  void _openSettings() => unawaited(
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
  );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final controller = _controller;
    final win = _win;
    return Scaffold(
      body: GameBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Column(
                children: [
                  _Header(
                    level: controller?.level,
                    coins: app.save.coins,
                    onHome: () => Navigator.of(context).pop(),
                    onSettings: _openSettings,
                  ),
                  if (controller != null)
                    _Tip(controller: controller, tip: _tip),
                  Expanded(
                    child: controller == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: _EventTap(
                              events: controller.events,
                              onEvent: _onBoardEvent,
                              child: BoardView(
                                controller: controller,
                                style: app.tubeStyle,
                                showSymbols: app.save.colorblind,
                                onPourStart: _onPourStart,
                                onTubeComplete: _onTubeComplete,
                                onSettled: _onSettled,
                              ),
                            ),
                          ),
                  ),
                  if (controller != null)
                    _BoosterBar(
                      controller: controller,
                      canSkip: app.canSkip(controller.level),
                      onUndo: _undo,
                      onRestart: _restart,
                      onAddTube: _addTube,
                      onHint: _hint,
                      onSkip: _skip,
                    ),
                ],
              ),
            ),
            if (controller != null &&
                controller.isStuck &&
                _boardSettled &&
                !_stuckDismissed)
              _StuckPanel(
                controller: controller,
                canSkip: app.canSkip(controller.level),
                onUndo: _undo,
                onRestart: _restart,
                onAddTube: _addTube,
                onSkip: _skip,
                onClose: () => setState(() => _stuckDismissed = true),
              ),
            if (win != null) ...[
              _WinPanel(
                level: controller!.level,
                moves: controller.moves,
                reward: win.reward,
                stars: win.stars,
                onNext: _next,
              ),
              const Confetti(),
            ],
            if (_missing case final price?)
              NotEnoughCoinsPanel(
                price: price,
                onClose: () => setState(() => _missing = null),
              ),
          ],
        ),
      ),
    );
  }
}

/// Listens to board events for as long as its child is on screen.
class _EventTap extends StatefulWidget {
  const _EventTap({
    required this.events,
    required this.onEvent,
    required this.child,
  });

  final Stream<BoardEvent> events;
  final void Function(BoardEvent event) onEvent;
  final Widget child;

  @override
  State<_EventTap> createState() => _EventTapState();
}

class _EventTapState extends State<_EventTap> {
  late StreamSubscription<BoardEvent> _subscription = _listen();

  StreamSubscription<BoardEvent> _listen() =>
      widget.events.listen((event) => widget.onEvent(event));

  @override
  void didUpdateWidget(_EventTap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.events != widget.events) {
      unawaited(_subscription.cancel());
      _subscription = _listen();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Header extends StatelessWidget {
  const _Header({
    required this.level,
    required this.coins,
    required this.onHome,
    required this.onSettings,
  });

  final Level? level;
  final int coins;
  final VoidCallback onHome;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final level = this.level;
    final title = switch (level) {
      null => '',
      Level(kind: LevelKind.daily) => Strings.dailyChallenge,
      Level(:final number) => Strings.level(number),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          RoundIconButton(
            icon: Icons.home_rounded,
            label: Strings.home,
            onPressed: onHome,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (level?.kind == LevelKind.hard) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        Strings.hard,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          CoinChip(coins: coins),
          const SizedBox(width: 10),
          RoundIconButton(
            icon: Icons.settings_rounded,
            label: Strings.settings,
            onPressed: onSettings,
          ),
        ],
      ),
    );
  }
}

/// One line of help under the header: the tutorial, or a contextual tip.
class _Tip extends StatelessWidget {
  const _Tip({required this.controller, required this.tip});

  final GameController controller;

  /// Shown until the first pour.
  final String? tip;

  @override
  Widget build(BuildContext context) {
    final isTutorial = controller.level.kind == LevelKind.tutorial;
    if (!isTutorial && tip == null) return const SizedBox.shrink();
    final text = switch (controller) {
      _ when !isTutorial => controller.moves == 0 ? tip! : '',
      _ when !controller.isGuided || controller.moves > 1 =>
        Strings.tutorialGoal,
      GameController(selected: null) => Strings.tutorialPick,
      _ => Strings.tutorialPour,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          text,
          key: ValueKey(text),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w500,
            color: AppScope.of(context).backdrop.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _BoosterBar extends StatelessWidget {
  const _BoosterBar({
    required this.controller,
    required this.canSkip,
    required this.onUndo,
    required this.onRestart,
    required this.onAddTube,
    required this.onHint,
    required this.onSkip,
  });

  final GameController controller;
  final bool canSkip;
  final VoidCallback onUndo;
  final VoidCallback onRestart;
  final VoidCallback onAddTube;
  final VoidCallback onHint;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Row(
        children: [
          _BoosterButton(
            icon: Icons.undo_rounded,
            label: Strings.undo,
            badge: controller.undosLeft > 0
                ? _CountBadge(controller.undosLeft)
                : const _PriceBadge(Booster.undo),
            onPressed: controller.canUndo ? onUndo : null,
          ),
          _BoosterButton(
            icon: Icons.refresh_rounded,
            label: Strings.restart,
            onPressed: controller.moves > 0 && !controller.isWon
                ? onRestart
                : null,
          ),
          _BoosterButton(
            icon: boosterIcon(Booster.tube),
            label: Strings.addTube,
            color: AppColors.mint,
            edgeColor: AppColors.mintDark,
            badge: controller.canAddTube
                ? const _PriceBadge(Booster.tube)
                : null,
            onPressed: controller.canAddTube ? onAddTube : null,
          ),
          _BoosterButton(
            icon: boosterIcon(Booster.hint),
            label: Strings.hint,
            color: AppColors.gold,
            edgeColor: AppColors.goldDark,
            badge: const _PriceBadge(Booster.hint),
            onPressed: controller.canHint ? onHint : null,
          ),
          if (canSkip)
            _BoosterButton(
              icon: boosterIcon(Booster.skip),
              label: Strings.skip,
              color: AppColors.accent,
              edgeColor: AppColors.accentDark,
              badge: const _PriceBadge(Booster.skip),
              onPressed: controller.isWon ? null : onSkip,
            ),
        ],
      ),
    ),
  );
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.primary,
    this.edgeColor = AppColors.primaryDark,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color edgeColor;
  final Widget? badge;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          SizedBox(
            width: double.infinity,
            child: ChunkyButton(
              color: color,
              edgeColor: edgeColor,
              radius: 20,
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              onPressed: onPressed,
              child: Column(
                children: [
                  Icon(icon, size: 28),
                  FittedBox(
                    child: Text(label, style: const TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ),
          ),
          if (badge case final badge?)
            Positioned(top: -11, child: IgnorePointer(child: badge)),
        ],
      ),
    ),
  );
}

/// How many of something is left.
class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => _Badge(
    color: AppColors.accent,
    child: Text(
      '$count',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13,
        height: 1.15,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Owned boosters, or the price in coins when there are none.
class _PriceBadge extends StatelessWidget {
  const _PriceBadge(this.booster);

  final Booster booster;

  @override
  Widget build(BuildContext context) {
    final owned = AppScope.of(context).save.boosterCount(booster);
    if (owned > 0) return _CountBadge(owned);
    return _Badge(
      color: Colors.white,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(size: 14),
          const SizedBox(width: 3),
          Text(
            '${Economy.prices[booster]}',
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 13,
              height: 1.15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 26, minHeight: 24),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Color(0x3327315E), blurRadius: 3)],
    ),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}

class _StuckPanel extends StatelessWidget {
  const _StuckPanel({
    required this.controller,
    required this.canSkip,
    required this.onUndo,
    required this.onRestart,
    required this.onAddTube,
    required this.onSkip,
    required this.onClose,
  });

  final GameController controller;
  final bool canSkip;
  final VoidCallback onUndo;
  final VoidCallback onRestart;
  final VoidCallback onAddTube;
  final VoidCallback onSkip;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => OverlayPanel(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PanelTitle(Strings.stuckTitle),
        const SizedBox(height: 8),
        const PanelText(Strings.stuckBody),
        const SizedBox(height: 20),
        if (controller.canAddTube) ...[
          _PaidButton(
            text: Strings.getTube,
            badge: const _PriceBadge(Booster.tube),
            color: AppColors.mint,
            edgeColor: AppColors.mintDark,
            onPressed: onAddTube,
          ),
          const SizedBox(height: 10),
        ],
        if (controller.canUndo) ...[
          _PaidButton(
            text: Strings.undoMove,
            badge: controller.undosLeft > 0
                ? _CountBadge(controller.undosLeft)
                : const _PriceBadge(Booster.undo),
            onPressed: onUndo,
          ),
          const SizedBox(height: 10),
        ],
        if (canSkip) ...[
          _PaidButton(
            text: Strings.skipLevel,
            badge: const _PriceBadge(Booster.skip),
            color: AppColors.accent,
            edgeColor: AppColors.accentDark,
            onPressed: onSkip,
          ),
          const SizedBox(height: 10),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(
              onPressed: onRestart,
              child: const Text(
                Strings.restartLevel,
                style: TextStyle(fontSize: 17),
              ),
            ),
            TextButton(
              onPressed: onClose,
              child: const Text(Strings.close, style: TextStyle(fontSize: 17)),
            ),
          ],
        ),
      ],
    ),
  );
}

class _PaidButton extends StatelessWidget {
  const _PaidButton({
    required this.text,
    required this.badge,
    required this.onPressed,
    this.color = AppColors.primary,
    this.edgeColor = AppColors.primaryDark,
  });

  final String text;
  final Widget badge;
  final VoidCallback onPressed;
  final Color color;
  final Color edgeColor;

  @override
  Widget build(BuildContext context) => ChunkyButton(
    color: color,
    edgeColor: edgeColor,
    onPressed: onPressed,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: FittedBox(child: Text(text))),
        const SizedBox(width: 10),
        badge,
      ],
    ),
  );
}

class _WinPanel extends StatelessWidget {
  const _WinPanel({
    required this.level,
    required this.moves,
    required this.reward,
    required this.stars,
    required this.onNext,
  });

  final Level level;
  final int moves;
  final WinReward reward;
  final int stars;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isDaily = level.kind == LevelKind.daily;
    return OverlayPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isDaily ? Strings.dailyComplete : Strings.levelComplete,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++) _Star(index: i, isEarned: i < stars),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            Strings.moves(moves),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 18,
            runSpacing: 8,
            children: [
              if (reward.coins > 0) RewardLabel.coins(reward.coins),
              for (final MapEntry(:key, :value) in reward.boosters.entries)
                RewardLabel.booster(key, value),
            ],
          ),
          if (reward.firstWinBonus > 0) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Flexible(child: PanelText(Strings.firstWin)),
                const SizedBox(width: 8),
                RewardLabel.coins(reward.firstWinBonus, size: 20),
              ],
            ),
          ],
          const SizedBox(height: 20),
          ChunkyButton(
            color: AppColors.mint,
            edgeColor: AppColors.mintDark,
            onPressed: onNext,
            child: Text(
              isDaily ? Strings.home : Strings.next,
              style: const TextStyle(fontSize: 26),
            ),
          ),
        ],
      ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.index, required this.isEarned});

  final int index;
  final bool isEarned;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 420 + 180 * index),
    curve: Interval(0.3 + 0.15 * index, 1, curve: Curves.elasticOut),
    builder: (context, t, _) => Transform.scale(
      scale: isEarned ? t : 1,
      child: Icon(
        Icons.star_rounded,
        size: index == 1 ? 76 : 60,
        color: isEarned ? AppColors.gold : const Color(0xFFDDE5F8),
      ),
    ),
  );
}
