import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../config/monetization_config.dart';
import '../services/analytics.dart';
import 'ad_service.dart';

/// Google AdMob, with consent through Google's User Messaging Platform.
class AdMobAdService extends AdService {
  AdMobAdService({this.analytics = const Analytics()});

  final Analytics analytics;

  bool _isRunning = false;
  bool _allowsForcedAds = true;
  bool _needsPrivacyOptions = false;

  late final _FullScreenSlot<RewardedAd> _rewarded = _FullScreenSlot(
    unit: AdConfig.rewarded,
    onChanged: notifyListeners,
    load: (unit, onLoaded, onFailed) => RewardedAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: onLoaded,
        onAdFailedToLoad: onFailed,
      ),
    ),
  );

  late final _FullScreenSlot<InterstitialAd> _interstitial = _FullScreenSlot(
    unit: AdConfig.interstitial,
    onChanged: notifyListeners,
    load: (unit, onLoaded, onFailed) => InterstitialAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: onLoaded,
        onAdFailedToLoad: onFailed,
      ),
    ),
  );

  late final _FullScreenSlot<AppOpenAd> _appOpen = _FullScreenSlot(
    unit: MonetizationConfig.appOpenAds ? AdConfig.appOpen : null,
    onChanged: notifyListeners,
    load: (unit, onLoaded, onFailed) => AppOpenAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: onLoaded,
        onAdFailedToLoad: onFailed,
      ),
    ),
  );

  // Consent

  @override
  Future<void> start() async {
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => unawaited(
        ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) debugPrint('Consent form: ${error.message}');
          unawaited(_applyConsent());
        }),
      ),
      (error) {
        debugPrint('Consent update: ${error.message}');
        unawaited(_applyConsent());
      },
    );
    // A choice from an earlier session is enough to start loading right away.
    await _applyConsent();
  }

  Future<void> _applyConsent() async {
    final info = ConsentInformation.instance;
    final canRequest = await info.canRequestAds();
    final status = await info.getPrivacyOptionsRequirementStatus();
    _needsPrivacyOptions = status == PrivacyOptionsRequirementStatus.required;
    if (canRequest && !_isRunning) {
      _isRunning = true;
      // The game is for players aged 13 and up.
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.t),
      );
      await MobileAds.instance.initialize();
      _rewarded.start();
      if (_allowsForcedAds) _startForced();
    } else if (!canRequest && _isRunning) {
      _isRunning = false;
      _rewarded.stop();
      _stopForced();
    }
    notifyListeners();
  }

  @override
  bool get needsPrivacyOptions => _needsPrivacyOptions;

  @override
  Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((error) {
      if (error != null) debugPrint('Privacy options: ${error.message}');
    });
    await _applyConsent();
  }

  // Forced ads

  @override
  bool get allowsForcedAds => _allowsForcedAds;

  @override
  set allowsForcedAds(bool value) {
    if (_allowsForcedAds == value) return;
    _allowsForcedAds = value;
    if (!_isRunning) return;
    value ? _startForced() : _stopForced();
  }

  void _startForced() {
    _interstitial.start();
    _appOpen.start();
  }

  void _stopForced() {
    _interstitial.stop();
    _appOpen.stop();
  }

  @override
  bool get isInterstitialReady => _interstitial.isReady;

  @override
  Future<bool> showInterstitial(String placement) async {
    final ad = _interstitial.take();
    if (ad == null) return false;
    final closed = Completer<bool>();
    ad
      ..onPaidEvent = _paidListener('interstitial', placement)
      ..fullScreenContentCallback = _callbacks(closed);
    return _show(ad.show, closed, _interstitial);
  }

  @override
  bool get isAppOpenReady => _appOpen.isReady;

  @override
  Future<bool> showAppOpen() async {
    final ad = _appOpen.take();
    if (ad == null) return false;
    final closed = Completer<bool>();
    ad
      ..onPaidEvent = _paidListener('app_open', 'resume')
      ..fullScreenContentCallback = _callbacks(closed);
    return _show(ad.show, closed, _appOpen);
  }

  // Rewarded ads

  @override
  bool get isRewardedReady => _rewarded.isReady;

  @override
  Future<bool> showRewarded(RewardedPlacement placement) async {
    final ad = _rewarded.take();
    if (ad == null) return false;
    var isEarned = false;
    final closed = Completer<bool>();
    ad
      ..onPaidEvent = _paidListener('rewarded', placement.name)
      ..fullScreenContentCallback = _callbacks(closed);
    await _show(
      () => ad.show(onUserEarnedReward: (_, _) => isEarned = true),
      closed,
      _rewarded,
    );
    return isEarned;
  }

  static FullScreenContentCallback<T> _callbacks<T extends Ad>(
    Completer<bool> closed,
  ) => FullScreenContentCallback(
    onAdDismissedFullScreenContent: (ad) {
      unawaited(ad.dispose());
      if (!closed.isCompleted) closed.complete(true);
    },
    onAdFailedToShowFullScreenContent: (ad, error) {
      debugPrint('Ad failed to show: ${error.message}');
      unawaited(ad.dispose());
      if (!closed.isCompleted) closed.complete(false);
    },
  );

  /// Shows an ad, waits until it closes, and loads the next one.
  static Future<bool> _show(
    Future<void> Function() show,
    Completer<bool> closed,
    _FullScreenSlot<AdWithoutView> slot,
  ) async {
    try {
      await show();
      return await closed.future;
    } on Exception catch (error) {
      debugPrint('Ad failed to show: $error');
      return false;
    } finally {
      slot.preload();
    }
  }

  OnPaidEventCallback _paidListener(String format, String placement) =>
      (ad, micros, precision, currency) => analytics.log('ad_impression', {
        'ad_platform': 'admob',
        'ad_format': format,
        'placement': placement,
        'value': micros / 1000000,
        'currency': currency,
        'precision': precision.name,
      });

  // Banners

  @override
  bool get hasBanners =>
      _isRunning && _allowsForcedAds && AdConfig.banner != null;

  @override
  Widget banner(String placement) => _AdMobBanner(
    key: ValueKey(placement),
    unit: AdConfig.banner!,
    onPaid: _paidListener('banner', placement),
  );
}

/// Keeps one full-screen ad of a kind loaded.
class _FullScreenSlot<T extends AdWithoutView> {
  _FullScreenSlot({
    required this.unit,
    required this.load,
    required this.onChanged,
  });

  /// Null turns the slot off.
  final String? unit;
  final Future<void> Function(
    String unit,
    void Function(T ad) onLoaded,
    void Function(LoadAdError error) onFailed,
  )
  load;
  final VoidCallback onChanged;

  /// Google drops ads that are older than an hour.
  static const Duration _maxAge = Duration(minutes: 55);

  T? _ad;
  bool _isActive = false;
  bool _isLoading = false;
  int _failures = 0;
  Timer? _timer;

  bool get isReady => _ad != null;

  void start() {
    _isActive = true;
    preload();
  }

  void stop() {
    _isActive = false;
    _drop();
    onChanged();
  }

  void preload() {
    final unit = this.unit;
    if (unit == null || !_isActive || _isLoading || _ad != null) return;
    _timer?.cancel();
    _isLoading = true;
    unawaited(load(unit, _onLoaded, _onFailed));
  }

  void _onLoaded(T ad) {
    _isLoading = false;
    _failures = 0;
    if (!_isActive) {
      unawaited(ad.dispose());
      return;
    }
    _ad = ad;
    _timer = Timer(_maxAge, () {
      _drop();
      preload();
    });
    onChanged();
  }

  void _onFailed(LoadAdError error) {
    _isLoading = false;
    debugPrint('Ad failed to load: ${error.code} ${error.message}');
    // 10 s, 20 s, 40 s and so on, up to about 5 minutes.
    final delay = 10 * math.pow(2, math.min(_failures++, 5)).toInt();
    _timer?.cancel();
    if (_isActive) _timer = Timer(Duration(seconds: delay), preload);
  }

  /// Hands over the ad. The caller disposes of it.
  T? take() {
    final ad = _ad;
    _ad = null;
    _timer?.cancel();
    if (ad != null) onChanged();
    return ad;
  }

  void _drop() {
    _timer?.cancel();
    final ad = _ad;
    _ad = null;
    if (ad != null) unawaited(ad.dispose());
  }
}

class _AdMobBanner extends StatefulWidget {
  const _AdMobBanner({required this.unit, required this.onPaid, super.key});

  final String unit;
  final OnPaidEventCallback onPaid;

  @override
  State<_AdMobBanner> createState() => _AdMobBannerState();
}

class _AdMobBannerState extends State<_AdMobBanner> {
  /// The size for the last width, so that later screens do not jump.
  static (int width, AdSize size)? _knownSize;

  BannerAd? _ad;
  AdSize? _size;
  bool _isLoaded = false;
  int? _width;
  Timer? _retry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width == _width) return;
    _width = width;
    if (_knownSize case (final known, final size) when known == width) {
      _size = size;
    }
    unawaited(_load(width));
  }

  @override
  void dispose() {
    _retry?.cancel();
    unawaited(_ad?.dispose());
    super.dispose();
  }

  Future<void> _load(int width) async {
    // The large size that replaces this one covers about 14% of the screen. It
    // squeezed the tubes against the buttons, which invites accidental clicks.
    final size =
        _size ??
        // ignore: deprecated_member_use
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null || width != _width) return;
    _knownSize = (width, size);
    unawaited(_ad?.dispose());
    setState(() {
      _size = size;
      _isLoaded = false;
    });
    _ad = BannerAd(
      adUnitId: widget.unit,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed to load: ${error.code} ${error.message}');
          unawaited(ad.dispose());
          if (!mounted) return;
          _ad = null;
          _retry = Timer(
            const Duration(seconds: 60),
            () => unawaited(_load(width)),
          );
        },
        onPaidEvent: widget.onPaid,
      ),
    );
    await _ad!.load();
  }

  @override
  Widget build(BuildContext context) {
    final size = _size;
    if (size == null) return const SizedBox.shrink();
    return SizedBox(
      width: size.width.toDouble(),
      height: size.height.toDouble(),
      child: _isLoaded ? AdWidget(ad: _ad!) : null,
    );
  }
}
