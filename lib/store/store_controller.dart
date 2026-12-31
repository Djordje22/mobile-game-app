import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/analytics.dart';
import 'billing_backend.dart';
import 'products.dart';

/// Checks a purchase before its content is granted. To verify on a server,
/// pass a function that sends the token there.
typedef PurchaseVerifier = Future<bool> Function(StorePurchase purchase);

/// Remembers what was bought. Implemented by the game's save.
abstract interface class PurchaseLedger {
  /// Whether [grant] already ran for this purchase.
  bool isGranted(String token);

  /// Pays out [product]. Completes once it is stored on the device.
  /// [withCoins] is false when an old purchase is only being restored.
  Future<void> grant(
    StoreProduct product,
    String token, {
    required bool withCoins,
  });

  /// Products the player owns forever.
  Set<StoreProduct> get entitlements;
  Future<void> setEntitlements(Set<StoreProduct> products);
}

enum PurchaseOutcome { completed, pending, canceled, failed }

/// Sells products and makes sure that every paid purchase is granted exactly
/// once, even when the game closes in the middle.
class StoreController extends ChangeNotifier {
  StoreController({
    required this._backend,
    required this._ledger,
    this._verify = _looksValid,
    this._analytics = const Analytics(),
  });

  /// Null where nothing is sold.
  final BillingBackend? _backend;
  final PurchaseLedger _ledger;
  final PurchaseVerifier _verify;
  final Analytics _analytics;

  Map<StoreProduct, String> _prices = const {};
  StreamSubscription<StorePurchase>? _subscription;
  Completer<PurchaseOutcome>? _buying;
  Timer? _giveUp;

  /// Purchases are handled one after another.
  Future<void> _queue = Future.value();
  int _handled = 0;

  bool get isPreview => _backend?.isPreview ?? false;
  bool get isOpen => _prices.isNotEmpty;
  bool get isBuying => _buying != null;

  /// Localized price, or null when [product] is not on sale.
  String? priceOf(StoreProduct product) => _prices[product];

  static Future<bool> _looksValid(StorePurchase purchase) async =>
      purchase.token.isNotEmpty;

  Future<void> start() async {
    final backend = _backend;
    if (backend == null) return;
    // Listen first: unfinished purchases can arrive right away.
    _subscription ??= backend.purchases.listen((purchase) {
      unawaited(_enqueue(purchase));
    });
    await refresh();
  }

  /// Loads prices if they are missing, and checks what the player owns.
  Future<void> refresh() async {
    final backend = _backend;
    if (backend == null) return;
    if (_prices.isEmpty) {
      try {
        _prices = await backend.prices();
        notifyListeners();
      } on Exception catch (error) {
        debugPrint('Prices: $error');
      }
    }
    await restore();
  }

  /// A payment can finish while the game is in the background.
  Future<void> onResume() async {
    if (_buying != null) {
      // The payment sheet reports back within moments. Never block the shop
      // if it does not. A late result is still granted.
      _giveUp ??= Timer(
        const Duration(seconds: 8),
        () => _finishBuying(PurchaseOutcome.canceled),
      );
    }
    await refresh();
  }

  Future<PurchaseOutcome> buy(StoreProduct product) async {
    final backend = _backend;
    if (backend == null || _buying != null) return PurchaseOutcome.failed;
    final buying = _buying = Completer();
    notifyListeners();
    try {
      if (!await backend.buy(product)) _finishBuying(PurchaseOutcome.failed);
    } on Exception catch (error) {
      debugPrint('Buying failed: $error');
      _finishBuying(PurchaseOutcome.failed);
    }
    final outcome = await buying.future;
    if (outcome != PurchaseOutcome.failed || product.isConsumable) {
      return outcome;
    }
    // The usual reason is that the player already owns it.
    await restore();
    return _ledger.entitlements.contains(product)
        ? PurchaseOutcome.completed
        : outcome;
  }

  void _finishBuying(PurchaseOutcome outcome) {
    _giveUp?.cancel();
    _giveUp = null;
    final buying = _buying;
    if (buying == null) return;
    _buying = null;
    buying.complete(outcome);
    notifyListeners();
  }

  /// Grants everything the player owns and takes back what was refunded.
  /// Returns false when the store did not answer.
  Future<bool> restore() async {
    final backend = _backend;
    if (backend == null) return false;
    final handledBefore = _handled;
    final List<StorePurchase>? owned;
    try {
      owned = await backend.owned();
    } on Exception catch (error) {
      debugPrint('Owned purchases: $error');
      return false;
    }
    if (owned == null) return false;
    for (final purchase in owned) {
      await _enqueue(purchase, isNew: false);
    }
    final active = {
      for (final purchase in owned)
        if (purchase.state == PurchaseState.purchased)
          if (StoreProduct.byId(purchase.productId) case final product?
              when !product.isConsumable)
            product,
    };
    await (_queue = _queue.then((_) async {
      // A purchase that arrived meanwhile is missing from this list.
      if (_handled != handledBefore) return;
      if (setEquals(active, _ledger.entitlements)) return;
      await _ledger.setEntitlements(active);
    }));
    return true;
  }

  Future<void> _enqueue(StorePurchase purchase, {bool isNew = true}) =>
      _queue = _queue.then((_) async {
        try {
          await _handle(purchase, isNew: isNew);
        } on Object catch (error) {
          // Not finished, so the store reports it again next time.
          debugPrint('Purchase ${purchase.productId}: $error');
          if (isNew) _finishBuying(PurchaseOutcome.failed);
        }
      });

  Future<void> _handle(StorePurchase purchase, {required bool isNew}) async {
    if (purchase.state != PurchaseState.purchased) {
      if (!isNew) return;
      return _finishBuying(switch (purchase.state) {
        PurchaseState.pending => PurchaseOutcome.pending,
        PurchaseState.canceled => PurchaseOutcome.canceled,
        _ => PurchaseOutcome.failed,
      });
    }
    final product = StoreProduct.byId(purchase.productId);
    if (product == null || !await _verify(purchase)) {
      if (isNew) _finishBuying(PurchaseOutcome.failed);
      return;
    }
    if (isNew) _handled++;
    final isRepeat = _ledger.isGranted(purchase.token);
    if (!isRepeat) {
      // A lasting product that was confirmed before belongs to a player who
      // reinstalled the game. Its coins were paid out back then.
      final isFirstTime = product.isConsumable || !purchase.isAcknowledged;
      await _ledger.grant(product, purchase.token, withCoins: isFirstTime);
      if (isFirstTime) {
        _analytics.log('iap_purchase', {
          'product': product.id,
          'price': _prices[product] ?? '',
        });
      }
    }
    if (isNew) _finishBuying(PurchaseOutcome.completed);
    // Only now, after the content is saved.
    if (product.isConsumable || !purchase.isAcknowledged) {
      await _backend!.finish(purchase, consume: product.isConsumable);
    }
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
