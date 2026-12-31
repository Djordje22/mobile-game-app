import 'dart:async';

import 'package:flutter/services.dart';

class HapticsService {
  HapticsService({this.enabled = true});

  bool enabled;

  void select() => _run(HapticFeedback.selectionClick);
  void light() => _run(HapticFeedback.lightImpact);
  void medium() => _run(HapticFeedback.mediumImpact);
  void heavy() => _run(HapticFeedback.heavyImpact);

  void _run(Future<void> Function() feedback) {
    if (enabled) unawaited(feedback());
  }
}
