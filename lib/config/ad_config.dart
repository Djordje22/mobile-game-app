import 'package:flutter/foundation.dart';

/// AdMob ad unit IDs.
///
/// Debug and profile builds always use Google's test units, because clicking
/// your own real ads can get an AdMob account banned. Release builds use the
/// IDs from `config/secrets.json` and show no ads when one is missing.
abstract final class AdConfig {
  /// Google's public test publisher. It must never earn a release build ads.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  static const String _appId = String.fromEnvironment('ADMOB_ANDROID_APP_ID');

  static String? get banner => _pick(
    const String.fromEnvironment('ADMOB_ANDROID_BANNER_ID'),
    '$testPublisher/9214589741',
  );

  static String? get interstitial => _pick(
    const String.fromEnvironment('ADMOB_ANDROID_INTERSTITIAL_ID'),
    '$testPublisher/1033173712',
  );

  static String? get rewarded => _pick(
    const String.fromEnvironment('ADMOB_ANDROID_REWARDED_ID'),
    '$testPublisher/5224354917',
  );

  static String? get appOpen => _pick(
    const String.fromEnvironment('ADMOB_ANDROID_APP_OPEN_ID'),
    '$testPublisher/9257395921',
  );

  /// The Android manifest turns the ads SDK off in a release build without an
  /// app ID, so nothing may touch the SDK then.
  static bool get isEnabled =>
      !kReleaseMode ||
      isReal(_appId) &&
          [banner, interstitial, rewarded].any((unit) => unit != null);

  static String? _pick(String real, String test) =>
      choose(isRelease: kReleaseMode, appId: _appId, real: real, test: test);

  @visibleForTesting
  static String? choose({
    required bool isRelease,
    required String appId,
    required String real,
    required String test,
  }) {
    if (!isRelease) return test;
    return isReal(appId) && isReal(real) ? real : null;
  }

  @visibleForTesting
  static bool isReal(String id) =>
      id.startsWith('ca-app-pub-') && !id.startsWith(testPublisher);
}
