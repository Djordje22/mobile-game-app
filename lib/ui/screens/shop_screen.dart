import 'package:material_ui/material_ui.dart';

import '../../game/board.dart';
import '../../game/level.dart';
import '../../services/audio_service.dart';
import '../../state/app_state.dart';
import '../board/board_view.dart';
import '../board/game_controller.dart';
import '../strings.dart';
import '../theme/palette.dart';
import '../theme/skins.dart';
import '../widgets/chunky_button.dart';
import '../widgets/common.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  /// Price of the last item the player could not afford.
  int? _missing;

  void _use(Skin skin) {
    final app = AppScope.read(context);
    final isPurchase = !app.owns(skin);
    if (!app.useSkin(skin)) {
      app.audio.play(Sfx.invalid);
      setState(() => _missing = skin.price);
      return;
    }
    if (isPurchase) app.audio.play(Sfx.coin);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: GameBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                        child: Row(
                          children: [
                            RoundIconButton(
                              icon: Icons.arrow_back_rounded,
                              label: Strings.home,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Text(
                                Strings.shop,
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            CoinChip(coins: app.save.coins),
                          ],
                        ),
                      ),
                      Expanded(
                        child: CustomScrollView(
                          slivers: [
                            const _SectionTitle(Strings.tubes),
                            _SkinGrid(skins: TubeStyle.all, onUse: _use),
                            const _SectionTitle(Strings.backgrounds),
                            _SkinGrid(skins: Backdrop.all, onUse: _use),
                            const SliverPadding(
                              padding: EdgeInsets.only(bottom: 24),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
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

class NotEnoughCoinsPanel extends StatelessWidget {
  const NotEnoughCoinsPanel({
    required this.price,
    required this.onClose,
    super.key,
  });

  final int price;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => OverlayPanel(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: CoinIcon(size: 56)),
        const SizedBox(height: 12),
        const PanelTitle(Strings.notEnoughTitle),
        const SizedBox(height: 6),
        PanelText(Strings.notEnoughBody(price)),
        const SizedBox(height: 20),
        ChunkyButton(onPressed: onClose, child: const Text(Strings.ok)),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(24, 14, 24, 10),
    sliver: SliverToBoxAdapter(
      child: Text(
        text,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class _SkinGrid extends StatelessWidget {
  const _SkinGrid({required this.skins, required this.onUse});

  final List<Skin> skins;
  final void Function(Skin skin) onUse;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    sliver: SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisExtent: 232,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: skins.length,
      itemBuilder: (context, index) =>
          _SkinCard(skin: skins[index], onUse: () => onUse(skins[index])),
    ),
  );
}

class _SkinCard extends StatelessWidget {
  const _SkinCard({required this.skin, required this.onUse});

  final Skin skin;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final isSelected = app.isSelected(skin);
    final isOwned = app.owns(skin);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(24),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          width: 4,
          color: isSelected ? AppColors.mint : AppColors.panel,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: switch (skin) {
              final TubeStyle style => _TubePreview(style: style),
              final Backdrop backdrop => BackdropView(backdrop: backdrop),
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Column(
              children: [
                Text(
                  skin.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ChunkyButton(
                    radius: 16,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    color: isOwned ? AppColors.mint : AppColors.primary,
                    edgeColor: isOwned
                        ? AppColors.mintDark
                        : AppColors.primaryDark,
                    semanticLabel: '${skin.name}, ${skin.price}',
                    onPressed: isSelected ? null : onUse,
                    child: isOwned
                        ? Text(
                            isSelected ? Strings.inUse : Strings.use,
                            style: const TextStyle(fontSize: 17),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CoinIcon(size: 20),
                              const SizedBox(width: 6),
                              Text(
                                '${skin.price}',
                                style: const TextStyle(fontSize: 17),
                              ),
                            ],
                          ),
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

/// Three still tubes in the style on sale.
class _TubePreview extends StatefulWidget {
  const _TubePreview({required this.style});

  final TubeStyle style;

  @override
  State<_TubePreview> createState() => _TubePreviewState();
}

class _TubePreviewState extends State<_TubePreview> {
  final GameController _controller = GameController(
    Level(
      number: 0,
      par: 1,
      board: Board.of([
        [2, 4, 1],
        [7, 7, 7, 7],
        [5, 3],
      ]),
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFE4EDFF),
    child: ExcludeSemantics(
      child: IgnorePointer(
        child: BoardView(
          controller: _controller,
          style: widget.style,
          interactive: false,
        ),
      ),
    ),
  );
}
