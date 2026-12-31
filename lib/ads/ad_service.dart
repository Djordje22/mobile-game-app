import 'package:flutter/widgets.dart';

/// What the player gets for watching an ad to the end.
enum RewardedPlacement { tube, hint, undo, skip, doubleCoins, freeCoins }

/// Ads, independent of the ad network, so that another one can replace AdMob.
///
/// Notifies when an ad becomes ready or stops being ready.
abstract class AdService extends ChangeNotifier {
  /// Asks for consent where the law requires it, then loads the first ads.
  Future<void> start();

  /// False once the player bought No Ads. Rewarded ads stay available.
  bool get allowsForcedAds;
  set allowsForcedAds(bool value);

  bool get isRewardedReady;

  /// Completes when the ad closes, with true only if the reward was earned.
  Future<bool> showRewarded(RewardedPlacement placement);

  bool get isInterstitialReady;

  /// Completes when the ad closes, with false when none was shown.
  Future<bool> showInterstitial(String placement);

  bool get isAppOpenReady;
  Future<bool> showAppOpen();

  bool get hasBanners;

  /// A banner as wide as its parent. It reserves its height before it loads.
  Widget banner(String placement);

  /// Whether Settings must offer a way to change the consent choice.
  bool get needsPrivacyOptions;
  Future<void> showPrivacyOptions();
}

/// Used where ads are off: tests, and release builds without ad unit IDs.
class NoAdService extends AdService {
  @override
  bool allowsForcedAds = false;

  @override
  Future<void> start() async {}

  @override
  bool get isRewardedReady => false;

  @override
  Future<bool> showRewarded(RewardedPlacement placement) async => false;

  @override
  bool get isInterstitialReady => false;

  @override
  Future<bool> showInterstitial(String placement) async => false;

  @override
  bool get isAppOpenReady => false;

  @override
  Future<bool> showAppOpen() async => false;

  @override
  bool get hasBanners => false;

  @override
  Widget banner(String placement) => const SizedBox.shrink();

  @override
  bool get needsPrivacyOptions => false;

  @override
  Future<void> showPrivacyOptions() async {}
}
