import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../game/board.dart';
import '../../game/level.dart';
import '../../services/audio_service.dart';
import '../../state/app_state.dart';
import '../../store/products.dart';
import '../board/board_view.dart';
import '../board/game_controller.dart';
import '../l10n.dart';
import '../theme/palette.dart';
import '../theme/skins.dart';
import '../widgets/chunky_button.dart';
import '../widgets/common.dart';
import '../widgets/store_widgets.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  /// Price of the last item the player could not afford.
  int? _missing;
  bool _isBundleOpen = false;

  @override
  void initState() {
    super.initState();
    // The first try may have failed without a connection.
    unawaited(AppScope.read(context).store.refresh());
  }

  void _use(Skin skin) {
    final app = AppScope.read(context);
    if (skin.product != null && !app.owns(skin)) {
      setState(() => _isBundleOpen = true);
      return;
    }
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
                              label: context.l10n.home,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  context.l10n.shop,
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            CoinChip(coins: app.save.coins),
                          ],
                        ),
                      ),
                      Expanded(
                        child: CustomScrollView(
                          slivers: [
                            if (app.store.isPreview)
                              const SliverToBoxAdapter(child: PreviewNotice()),
                            if (app.sellsNoAds)
                              const SliverPadding(
                                padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
                                sliver: SliverToBoxAdapter(
                                  child: NoAdsOffers(),
                                ),
                              ),
                            ..._buildCoins(app),
                            _SectionTitle(context.l10n.tubes),
                            _SkinGrid(
                              skins: _visible(app, TubeStyle.all),
                              onUse: _use,
                            ),
                            _SectionTitle(context.l10n.backgrounds),
                            _SkinGrid(
                              skins: _visible(app, Backdrop.all),
                              onUse: _use,
                            ),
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
            if (_isBundleOpen)
              NoAdsPanel(onClose: () => setState(() => _isBundleOpen = false)),
          ],
        ),
      ),
    );
  }

  /// Hides premium looks that cannot be bought right now.
  static List<Skin> _visible(AppState app, List<Skin> skins) => [
    for (final skin in skins)
      if (app.owns(skin) ||
          skin.product == null ||
          app.store.priceOf(skin.product!) != null)
        skin,
  ];

  List<Widget> _buildCoins(AppState app) {
    final cards = [
      if (app.canWatchForCoins) const FreeCoinsCard(),
      for (final product in StoreProduct.coinPacks)
        if (app.store.priceOf(product) != null) CoinPackCard(product: product),
    ];
    if (cards.isEmpty) return const [];
    return [
      _SectionTitle(context.l10n.coins),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 140,
            mainAxisExtent: 172,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          delegate: SliverChildListDelegate(cards),
        ),
      ),
    ];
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
        PanelTitle(context.l10n.notEnoughTitle),
        const SizedBox(height: 6),
        PanelText(context.l10n.notEnoughBody(price)),
        const SizedBox(height: 20),
        ChunkyButton(onPressed: onClose, child: Text(context.l10n.ok)),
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
                  context.l10n.skin(skin),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    color: isOwned ? AppColors.mint : AppColors.primary,
                    edgeColor: isOwned
                        ? AppColors.mintDark
                        : AppColors.primaryDark,
                    semanticLabel: switch (skin) {
                      _ when isSelected =>
                        '${context.l10n.skin(skin)}, ${context.l10n.inUse}',
                      _ when isOwned =>
                        '${context.l10n.skin(skin)}, ${context.l10n.use}',
                      Skin(product: _?) =>
                        '${context.l10n.skin(skin)}, ${context.l10n.inBundle}',
                      _ => '${context.l10n.skin(skin)}, ${skin.price}',
                    },
                    onPressed: isSelected ? null : onUse,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: isOwned
                          ? Text(
                              isSelected
                                  ? context.l10n.inUse
                                  : context.l10n.use,
                              style: const TextStyle(fontSize: 17),
                            )
                          : skin.product != null
                          ? Text(
                              context.l10n.inBundle,
                              style: const TextStyle(fontSize: 17),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CoinIcon(size: 20),
                                const SizedBox(width: 6),
                                Text(
                                  context.l10n.number(skin.price),
                                  style: const TextStyle(fontSize: 17),
                                ),
                              ],
                            ),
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
