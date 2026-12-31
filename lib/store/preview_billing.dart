import 'dart:async';

import 'billing_backend.dart';
import 'products.dart';

/// Pretends to be a store, so that debug and preview builds can show the shop
/// before the products exist in Play Console. Every purchase succeeds and
/// nobody pays. Never used in release builds.
class PreviewBilling implements BillingBackend {
  final StreamController<StorePurchase> _purchases =
      StreamController.broadcast();

  @override
  bool get isPreview => true;

  @override
  Stream<StorePurchase> get purchases => _purchases.stream;

  @override
  Future<Map<StoreProduct, String>> prices() async => {
    for (final product in StoreProduct.values) product: product.suggestedPrice,
  };

  @override
  Future<bool> buy(StoreProduct product) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    _purchases.add(
      StorePurchase(
        state: PurchaseState.purchased,
        productId: product.id,
        token: 'preview-${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    return true;
  }

  /// Unknown, so that the game keeps what it remembers.
  @override
  Future<List<StorePurchase>?> owned() async => null;

  @override
  Future<void> finish(StorePurchase purchase, {required bool consume}) async {}
}
