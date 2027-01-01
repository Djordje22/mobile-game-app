import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gluggle/ads/ad_service.dart';
import 'package:gluggle/services/reminder_service.dart';
import 'package:gluggle/store/billing_backend.dart';
import 'package:gluggle/store/products.dart';

/// Ads that are ready at once and close as soon as they are shown.
class FakeAds extends AdService {
  bool isReady = true;

  /// Whether the player watches rewarded ads to the end.
  bool isWatched = true;
  final List<RewardedPlacement> rewarded = [];
  int interstitials = 0;
  bool privacyOptions = false;

  @override
  bool allowsForcedAds = true;

  @override
  Future<void> start() async {}

  @override
  bool get isRewardedReady => isReady;

  @override
  Future<bool> showRewarded(RewardedPlacement placement) async {
    rewarded.add(placement);
    return isWatched;
  }

  @override
  bool get isInterstitialReady => isReady && allowsForcedAds;

  @override
  Future<bool> showInterstitial(String placement) async {
    interstitials++;
    return true;
  }

  @override
  bool get isAppOpenReady => false;

  @override
  Future<bool> showAppOpen() async => false;

  @override
  bool get hasBanners => isReady && allowsForcedAds;

  @override
  Widget banner(String placement) =>
      SizedBox(key: ValueKey('banner-$placement'), height: 60);

  @override
  bool get needsPrivacyOptions => privacyOptions;

  @override
  Future<void> showPrivacyOptions() async {}
}

/// Remembers the plan instead of handing it to the phone.
class FakeReminders implements ReminderBackend {
  bool allowed = true;
  bool tapped = false;
  int requests = 0;
  String channel = '';
  List<Reminder> planned = const [];

  @override
  Future<void> plan(String channel, List<Reminder> reminders) async {
    this.channel = channel;
    planned = reminders;
  }

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    requests++;
    return allowed;
  }

  @override
  Future<bool> takeTap() async {
    final wasTapped = tapped;
    tapped = false;
    return wasTapped;
  }
}

/// A store like Google Play: it keeps purchases until they are consumed and
/// reports them again until they are finished.
class FakeStore implements BillingBackend {
  final StreamController<StorePurchase> _purchases = StreamController.broadcast(
    sync: true,
  );

  /// Purchases on the player's account, by token.
  final Map<String, StorePurchase> account = {};
  PurchaseState nextState = PurchaseState.purchased;
  bool isOnline = true;
  bool finishFails = false;
  int _tokens = 0;

  @override
  bool get isPreview => false;

  @override
  Stream<StorePurchase> get purchases => _purchases.stream;

  @override
  Future<Map<StoreProduct, String>> prices() async => {
    if (isOnline)
      for (final product in StoreProduct.values)
        product: product.suggestedPrice,
  };

  @override
  Future<bool> buy(StoreProduct product) async {
    if (!isOnline) return false;
    if (nextState != PurchaseState.purchased) {
      deliver(StorePurchase(state: nextState));
      return true;
    }
    deliver(addToAccount(product));
    return true;
  }

  StorePurchase addToAccount(
    StoreProduct product, {
    bool isAcknowledged = false,
  }) {
    final token = 'token-${_tokens++}';
    return account[token] = StorePurchase(
      state: PurchaseState.purchased,
      productId: product.id,
      token: token,
      isAcknowledged: isAcknowledged,
    );
  }

  void deliver(StorePurchase purchase) => _purchases.add(purchase);

  @override
  Future<List<StorePurchase>?> owned() async =>
      isOnline ? account.values.toList() : null;

  @override
  Future<void> finish(StorePurchase purchase, {required bool consume}) async {
    if (finishFails) throw StateError('offline');
    if (consume) {
      account.remove(purchase.token);
    } else {
      account[purchase.token] = StorePurchase(
        state: purchase.state,
        productId: purchase.productId,
        token: purchase.token,
        isAcknowledged: true,
      );
    }
  }
}
