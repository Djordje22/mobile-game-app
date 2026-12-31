import '../config/monetization_config.dart';

/// Decides when a full-screen ad may interrupt the player.
class AdPolicy {
  AdPolicy({required this.isFirstSession, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    _start = _clock();
  }

  final bool isFirstSession;
  final DateTime Function() _clock;
  late final DateTime _start;
  DateTime? _lastInterstitial;
  DateTime? _lastRewarded;

  /// [wonLevel] is the level the player just won.
  bool allowsInterstitial({required int wonLevel}) =>
      wonLevel >= MonetizationConfig.interstitialFromLevel && _isQuietTimeOver;

  bool get allowsAppOpen => MonetizationConfig.appOpenAds && _isQuietTimeOver;

  bool get _isQuietTimeOver =>
      (!isFirstSession ||
          _hasPassed(_start, MonetizationConfig.firstSessionGrace)) &&
      _hasPassed(_lastInterstitial, MonetizationConfig.betweenInterstitials) &&
      _hasPassed(_lastRewarded, MonetizationConfig.afterRewarded);

  bool _hasPassed(DateTime? since, Duration time) =>
      since == null || _clock().difference(since) >= time;

  void noteInterstitial() => _lastInterstitial = _clock();
  void noteRewarded() => _lastRewarded = _clock();
}
