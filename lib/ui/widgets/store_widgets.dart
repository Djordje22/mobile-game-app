import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/economy.dart';
import '../../services/audio_service.dart';
import '../../state/app_state.dart';
import '../../store/products.dart';
import '../../store/store_controller.dart';
import '../l10n.dart';
import '../theme/palette.dart';
import 'chunky_button.dart';
import 'common.dart';

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
      );

/// Buys [product] and tells the player how it went. Returns true on success.
Future<bool> buyProduct(BuildContext context, StoreProduct product) async {
  final app = AppScope.read(context);
  final outcome = await app.store.buy(product);
  if (outcome == PurchaseOutcome.completed) {
    app.audio.play(Sfx.win, volume: 0.8);
    app.haptics.medium();
  }
  if (!context.mounted) return outcome == PurchaseOutcome.completed;
  switch (outcome) {
    case PurchaseOutcome.completed:
      showMessage(context, context.l10n.purchaseDone(product));
    case PurchaseOutcome.pending:
      showMessage(context, context.l10n.purchasePending);
    case PurchaseOutcome.failed:
      showMessage(context, context.l10n.purchaseFailed);
    case PurchaseOutcome.canceled:
      break;
  }
  return outcome == PurchaseOutcome.completed;
}

/// Small sign that a button plays a video ad.
class AdIcon extends StatelessWidget {
  const AdIcon({this.size = 26, this.color = Colors.white, super.key});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.smart_display_rounded, size: size, color: color);
}

/// "Ads" crossed out.
class NoAdsIcon extends StatelessWidget {
  const NoAdsIcon({this.size = 44, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: Text(
            'ADS',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: size * 0.29,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Icon(
          Icons.block_rounded,
          size: size,
          color: AppColors.accent.withValues(alpha: 0.85),
        ),
      ],
    ),
  );
}

/// Button that shows a price and buys a product.
class BuyButton extends StatelessWidget {
  const BuyButton({
    required this.product,
    this.onBought,
    this.color = AppColors.mint,
    this.edgeColor = AppColors.mintDark,
    this.fontSize = 19,
    super.key,
  });

  final StoreProduct product;
  final VoidCallback? onBought;
  final Color color;
  final Color edgeColor;
  final double fontSize;

  Future<void> _buy(BuildContext context) async {
    if (await buyProduct(context, product)) onBought?.call();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final price = app.store.priceOf(product) ?? '';
    return ChunkyButton(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: color,
      edgeColor: edgeColor,
      semanticLabel: '${context.l10n.product(product)}, $price',
      onPressed: app.store.isBuying ? null : () => unawaited(_buy(context)),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(price, style: TextStyle(fontSize: fontSize)),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text) : color = AppColors.accent;

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// The two ways to get rid of ads.
class NoAdsOffers extends StatelessWidget {
  const NoAdsOffers({this.onBought, super.key});

  final VoidCallback? onBought;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (store.priceOf(StoreProduct.noAdsBundle) != null)
          _OfferCard(
            product: StoreProduct.noAdsBundle,
            color: const Color(0xFFFFF1CC),
            onBought: onBought,
            pill: context.l10n.bestValue,
            details: [
              context.l10n.offerNoAds,
              context.l10n.coinCount(StoreProduct.noAdsBundle.coins),
              context.l10n.offerTheme,
            ],
          ),
        const SizedBox(height: 12),
        _OfferCard(
          product: StoreProduct.noAds,
          color: const Color(0xFFEAF0FF),
          onBought: onBought,
          details: [context.l10n.offerNoAds],
        ),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.product,
    required this.color,
    required this.details,
    required this.onBought,
    this.pill,
  });

  final StoreProduct product;
  final Color color;
  final List<String> details;
  final VoidCallback? onBought;
  final String? pill;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 3),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final buy = BuyButton(product: product, onBought: onBought);
        // Small phones have no room for text between the icon and the price.
        if (constraints.maxWidth < 300) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const NoAdsIcon(),
                  const SizedBox(width: 12),
                  Expanded(child: _title(context)),
                ],
              ),
              const SizedBox(height: 6),
              _details(),
              const SizedBox(height: 8),
              buy,
            ],
          );
        }
        return Row(
          children: [
            const NoAdsIcon(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_title(context), _details()],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(width: 92, child: buy),
          ],
        );
      },
    ),
  );

  Widget _title(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (pill case final pill?) ...[_Pill(pill), const SizedBox(height: 4)],
      Text(
        context.l10n.product(product),
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 19,
          height: 1.15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _details() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final line in details)
        Text(
          line,
          style: const TextStyle(color: AppColors.inkSoft, fontSize: 14),
        ),
    ],
  );
}

/// Coins for money.
class CoinPackCard extends StatelessWidget {
  const CoinPackCard({required this.product, super.key});

  final StoreProduct product;

  @override
  Widget build(BuildContext context) => _CoinCard(
    coins: product.coins,
    pill: product.bonus > 0 ? '+${product.bonus}%' : null,
    iconSize: 34 + 5.0 * StoreProduct.coinPacks.indexOf(product),
    button: BuyButton(product: product),
  );
}

/// Coins for watching an ad.
class FreeCoinsCard extends StatelessWidget {
  const FreeCoinsCard({super.key});

  Future<void> _watch(BuildContext context) async {
    final app = AppScope.read(context);
    if (await app.watchForCoins()) app.audio.play(Sfx.coin);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return _CoinCard(
      coins: Economy.coinsPerAd,
      pill: context.l10n.leftToday(app.coinAdsLeft),
      iconSize: 34,
      button: ChunkyButton(
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        semanticLabel: context.l10n.watchForCoins,
        onPressed: app.canWatchForCoins
            ? () => unawaited(_watch(context))
            : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              const AdIcon(size: 22),
              const SizedBox(width: 6),
              Text(context.l10n.free, style: const TextStyle(fontSize: 19)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoinCard extends StatelessWidget {
  const _CoinCard({
    required this.coins,
    required this.iconSize,
    required this.button,
    this.pill,
  });

  final int coins;
  final double iconSize;
  final Widget button;
  final String? pill;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
    decoration: BoxDecoration(
      color: AppColors.panel,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      children: [
        SizedBox(
          height: 22,
          child: pill == null ? null : FittedBox(child: _Pill(pill!)),
        ),
        Expanded(
          child: Center(child: CoinIcon(size: iconSize)),
        ),
        FittedBox(
          child: Text(
            context.l10n.number(coins),
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(width: double.infinity, child: button),
      ],
    ),
  );
}

/// Offers No Ads over the current screen.
class NoAdsPanel extends StatelessWidget {
  const NoAdsPanel({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => OverlayPanel(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelTitle(context.l10n.noAdsTitle),
          const SizedBox(height: 6),
          PanelText(context.l10n.noAdsBody),
          const SizedBox(height: 18),
          NoAdsOffers(onBought: onClose),
          const PreviewNotice(),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onClose,
            child: Text(
              context.l10n.notNow,
              style: const TextStyle(fontSize: 17),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Says that nobody pays anything in a preview build.
class PreviewNotice extends StatelessWidget {
  const PreviewNotice({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppScope.of(context).store.isPreview) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        context.l10n.previewStore,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.accentDark, fontSize: 14),
      ),
    );
  }
}

/// Offers a booster for an ad or for coins.
class BoosterPanel extends StatelessWidget {
  const BoosterPanel({
    required this.booster,
    required this.onWatch,
    required this.onPay,
    required this.onShop,
    required this.onClose,
    super.key,
  });

  final Booster booster;
  final VoidCallback onWatch;
  final VoidCallback onPay;
  final VoidCallback onShop;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final price = Economy.prices[booster]!;
    final canPay = app.save.coins >= price;
    final hasAd = app.ads.isRewardedReady;
    return OverlayPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Icon(
              boosterIcon(booster),
              size: 58,
              color: booster == Booster.hint ? AppColors.gold : AppColors.mint,
            ),
          ),
          const SizedBox(height: 6),
          PanelTitle(
            hasAd || canPay
                ? context.l10n.boosterTitle(booster)
                : context.l10n.notEnoughTitle,
          ),
          const SizedBox(height: 6),
          PanelText(
            hasAd || canPay
                ? context.l10n.boosterBody(booster)
                : context.l10n.notEnoughBody(price),
          ),
          const SizedBox(height: 20),
          if (hasAd) ...[
            ChunkyButton(
              color: AppColors.mint,
              edgeColor: AppColors.mintDark,
              onPressed: onWatch,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AdIcon(),
                  const SizedBox(width: 10),
                  Flexible(child: FittedBox(child: Text(context.l10n.free))),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (canPay) ...[
            ChunkyButton(
              semanticLabel: context.l10n.payCoins(price),
              onPressed: onPay,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CoinIcon(size: 26),
                  const SizedBox(width: 10),
                  Text('$price'),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ] else if (app.store.isOpen) ...[
            ChunkyButton(
              color: AppColors.gold,
              edgeColor: AppColors.goldDark,
              onPressed: onShop,
              child: Text(context.l10n.getCoins),
            ),
            const SizedBox(height: 10),
          ],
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
