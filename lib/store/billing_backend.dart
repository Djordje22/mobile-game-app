import 'products.dart';

enum PurchaseState { purchased, pending, canceled, failed }

/// One purchase as the store reports it.
class StorePurchase {
  const StorePurchase({
    required this.state,
    this.productId = '',
    this.token = '',
    this.isAcknowledged = false,
    this.receipt,
  });

  final PurchaseState state;

  /// Empty when the store does not say, as for canceled purchases.
  final String productId;

  /// Unique per purchase. A server would use it to verify the purchase.
  final String token;

  /// Whether the game confirmed this purchase to the store before.
  final bool isAcknowledged;

  /// The store's own object, for [BillingBackend.finish].
  final Object? receipt;
}

/// A store that takes real money.
abstract interface class BillingBackend {
  /// New purchases, and purchases that changed state.
  Stream<StorePurchase> get purchases;

  /// Localized prices of the products that are on sale. Empty when the store
  /// cannot be reached.
  Future<Map<StoreProduct, String>> prices();

  /// Opens the store's payment sheet. The result arrives in [purchases].
  /// Returns false when the sheet could not open.
  Future<bool> buy(StoreProduct product);

  /// What the player owns, or null when the store did not answer.
  Future<List<StorePurchase>?> owned();

  /// Confirms [purchase] after its content was granted. Google refunds
  /// purchases that are never confirmed. [consume] allows buying it again.
  Future<void> finish(StorePurchase purchase, {required bool consume});

  /// True when purchases are only simulated.
  bool get isPreview;
}
