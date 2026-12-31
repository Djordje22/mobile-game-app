import 'package:flutter/foundation.dart';

/// Receives game events. Phase 6 sends them to Firebase.
class Analytics {
  const Analytics();

  void log(String event, [Map<String, Object> parameters = const {}]) {
    if (kDebugMode) debugPrint('event: $event $parameters');
  }
}
