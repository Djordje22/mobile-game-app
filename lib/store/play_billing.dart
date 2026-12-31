import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';

import 'billing_backend.dart';
import 'products.dart';

/// Google Play Billing.
class PlayBilling implements BillingBackend {
  PlayBilling() {
    InAppPurchaseAndroidPlatform.registerPlatform();
  }

  static InAppPurchasePlatform get _store => InAppPurchasePlatform.instance;
  static InAppPurchaseAndroidPlatformAddition get _android =>
      InAppPurchasePlatformAddition.instance!
          as InAppPurchaseAndroidPlatformAddition;

  final Map<StoreProduct, ProductDetails> _details = {};

  @override
  bool get isPreview => false;

  @override
  late final Stream<StorePurchase> purchases = _store.purchaseStream.expand(
    (batch) => batch.map(_convert),
  );

  @override
  Future<Map<StoreProduct, String>> prices() async {
    if (!await _store.isAvailable()) return const {};
    final response = await _store.queryProductDetails({
      for (final product in StoreProduct.values) product.id,
    });
    if (response.error case final error?) {
      debugPrint('Products: ${error.code} ${error.message}');
    }
    for (final details in response.productDetails) {
      if (StoreProduct.byId(details.id) case final product?) {
        _details[product] = details;
      }
    }
    return {
      for (final MapEntry(:key, :value) in _details.entries) key: value.price,
    };
  }

  @override
  Future<bool> buy(StoreProduct product) async {
    final details = _details[product];
    if (details == null) return false;
    final parameters = PurchaseParam(productDetails: details);
    // The game consumes coin packs itself, after it saved the coins.
    return product.isConsumable
        ? _store.buyConsumable(purchaseParam: parameters, autoConsume: false)
        : _store.buyNonConsumable(purchaseParam: parameters);
  }

  @override
  Future<List<StorePurchase>?> owned() async {
    if (!await _store.isAvailable()) return null;
    final response = await _android.queryPastPurchases();
    if (response.error != null) return null;
    return [for (final details in response.pastPurchases) _convert(details)];
  }

  @override
  Future<void> finish(StorePurchase purchase, {required bool consume}) async {
    final details = purchase.receipt! as GooglePlayPurchaseDetails;
    if (consume) {
      final result = await _android.consumePurchase(details);
      if (result.responseCode != BillingResponse.ok) {
        throw StateError('Consuming failed: ${result.responseCode}');
      }
    } else {
      await _store.completePurchase(details);
    }
  }

  static StorePurchase _convert(PurchaseDetails details) => StorePurchase(
    state: switch (details.status) {
      PurchaseStatus.purchased ||
      PurchaseStatus.restored => PurchaseState.purchased,
      PurchaseStatus.pending => PurchaseState.pending,
      PurchaseStatus.canceled => PurchaseState.canceled,
      PurchaseStatus.error => PurchaseState.failed,
    },
    productId: details.productID,
    token: details.verificationData.serverVerificationData,
    isAcknowledged: !details.pendingCompletePurchase,
    receipt: details,
  );
}
