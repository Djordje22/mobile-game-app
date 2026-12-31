/// When ads may appear. Remote Config will override these in Phase 6.
abstract final class MonetizationConfig {
  /// First level whose win may be followed by an interstitial.
  static const int interstitialFromLevel = 4;
  static const Duration betweenInterstitials = Duration(seconds: 60);
  static const Duration afterRewarded = Duration(seconds: 45);

  /// No interstitials this long after the very first launch.
  static const Duration firstSessionGrace = Duration(minutes: 3);

  static const int bannerFromLevel = 2;
  static const bool homeBanner = false;
  static const bool appOpenAds = false;

  /// The No Ads offer appears once this many interstitials were shown, and
  /// then at most once a day.
  static const int noAdsOfferAfter = 5;
}
