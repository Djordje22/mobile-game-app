import 'dart:async';

import 'package:material_ui/material_ui.dart';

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
  ({int coins, int stars})? _win;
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
      _controller = GameController(level)..addListener(_onChanged);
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
    final coins = _app.completeLevel(level, moves: controller.moves);
    _winTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _app.audio.play(Sfx.win);
      _app.haptics.heavy();
      setState(() => _win = (coins: coins, stars: stars));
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

  Future<void> _hint() async {
    final found = await _controller!.requestHint();
    if (!mounted || found) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(Strings.noHint),
        ),
      );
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
      body: SkyBackground(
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
                  if (controller != null) _Tip(controller: controller),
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
                                showSymbols: app.save.colorblind,
                                onPourStart: _onPourStart,
                                onTubeComplete: _onTubeComplete,
                                onSettled: _onSettled,
                              ),
                            ),
                          ),
                  ),
                  if (controller != null)
                    _BoosterBar(controller: controller, onHint: _hint),
                ],
              ),
            ),
            if (controller != null &&
                controller.isStuck &&
                _boardSettled &&
                !_stuckDismissed)
              _StuckPanel(
                controller: controller,
                onDismiss: () => setState(() => _stuckDismissed = true),
              ),
            if (win != null) ...[
              _WinPanel(
                level: controller!.level,
                moves: controller.moves,
                coins: win.coins,
                stars: win.stars,
                onNext: controller.level.kind == LevelKind.daily
                    ? () => Navigator.of(context).pop()
                    : () => unawaited(_load(controller.level.number + 1)),
              ),
              const Confetti(),
            ],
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

/// One-line instructions on the first level.
class _Tip extends StatelessWidget {
  const _Tip({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final level = controller.level;
    if (level.kind != LevelKind.tutorial ||
        level.number > DifficultyCurve.lastTutorialLevel) {
      return const SizedBox.shrink();
    }
    final text = switch (controller) {
      _ when level.number > 1 || controller.moves > 1 => Strings.tutorialGoal,
      GameController(selected: null) => Strings.tutorialPick,
      _ => Strings.tutorialPour,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          text,
          key: ValueKey(text),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _BoosterBar extends StatelessWidget {
  const _BoosterBar({required this.controller, required this.onHint});

  final GameController controller;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Row(
        children: [
          _Booster(
            icon: Icons.undo_rounded,
            label: Strings.undo,
            badge: '${controller.undosLeft}',
            onPressed: controller.canUndo ? controller.undo : null,
          ),
          _Booster(
            icon: Icons.refresh_rounded,
            label: Strings.restart,
            onPressed: controller.moves > 0 && !controller.isWon
                ? controller.restart
                : null,
          ),
          _Booster(
            icon: Icons.add_rounded,
            label: Strings.addTube,
            color: AppColors.mint,
            edgeColor: AppColors.mintDark,
            onPressed: controller.canAddTube ? controller.addTube : null,
          ),
          _Booster(
            icon: Icons.lightbulb_rounded,
            label: Strings.hint,
            color: AppColors.gold,
            edgeColor: AppColors.goldDark,
            onPressed: controller.canHint ? onHint : null,
          ),
        ],
      ),
    ),
  );
}

class _Booster extends StatelessWidget {
  const _Booster({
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
  final String? badge;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: double.infinity,
            child: ChunkyButton(
              color: color,
              edgeColor: edgeColor,
              radius: 20,
              padding: const EdgeInsets.symmetric(vertical: 8),
              onPressed: onPressed,
              child: Column(
                children: [
                  Icon(icon, size: 28),
                  Text(label, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -6,
              right: -4,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 24),
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _StuckPanel extends StatelessWidget {
  const _StuckPanel({required this.controller, required this.onDismiss});

  final GameController controller;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => OverlayPanel(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          Strings.stuckTitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const Text(
          Strings.stuckBody,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 20),
        if (controller.canAddTube) ...[
          ChunkyButton(
            color: AppColors.mint,
            edgeColor: AppColors.mintDark,
            onPressed: () {
              onDismiss();
              controller.addTube();
            },
            child: const Text(Strings.getTube),
          ),
          const SizedBox(height: 10),
        ],
        if (controller.canUndo) ...[
          ChunkyButton(
            onPressed: () {
              onDismiss();
              controller.undo();
            },
            child: const Text(Strings.undoMove),
          ),
          const SizedBox(height: 6),
        ],
        TextButton(
          onPressed: () {
            onDismiss();
            controller.restart();
          },
          child: const Text(
            Strings.restartLevel,
            style: TextStyle(fontSize: 17),
          ),
        ),
      ],
    ),
  );
}

class _WinPanel extends StatelessWidget {
  const _WinPanel({
    required this.level,
    required this.moves,
    required this.coins,
    required this.stars,
    required this.onNext,
  });

  final Level level;
  final int moves;
  final int coins;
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
          if (coins > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CoinIcon(size: 32),
                const SizedBox(width: 10),
                Text(
                  '+$coins',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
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
