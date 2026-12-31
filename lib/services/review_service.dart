import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Shows Google Play's rating card. Play decides whether it really appears.
class ReviewService {
  const ReviewService();

  static const MethodChannel _channel = MethodChannel('gluggle/updater');

  Future<void> request() async {
    // The card only works in copies that came from Google Play.
    if (appFlavor != 'play') return;
    try {
      await _channel.invokeMethod<void>('playReview');
    } on PlatformException catch (error) {
      debugPrint('Review request failed: $error');
    }
  }
}
