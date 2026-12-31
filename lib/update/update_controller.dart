import 'dart:async';

import 'package:flutter/widgets.dart';

import 'update_backend.dart';
import 'update_info.dart';

enum UpdatePhase {
  /// Up to date, or not checked yet.
  none,
  available,
  downloading,

  /// Downloaded and verified. Installing takes one more tap.
  ready,
  needsPermission,
  failed,
}

/// Finds updates and walks the player through installing one.
class UpdateController extends ChangeNotifier {
  UpdateController({
    required this.currentVersionCode,
    this._backend,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const Duration checkInterval = Duration(hours: 1);

  final int currentVersionCode;
  final UpdateBackend? _backend;
  final DateTime Function() _clock;

  UpdatePhase _phase = UpdatePhase.none;
  UpdateInfo? _info;
  double _progress = 0;
  bool _isDismissed = false;
  bool _isChecking = false;
  DateTime? _lastCheck;

  UpdatePhase get phase => _phase;
  UpdateInfo? get info => _info;
  double get progress => _progress;
  bool get isChecking => _isChecking;

  /// Whether this build can update itself at all.
  bool get isSupported => _backend != null;
  bool get hasUpdate => _phase != UpdatePhase.none;

  /// This version is too old to keep playing with.
  bool get isRequired =>
      hasUpdate && currentVersionCode < (_info?.minVersionCode ?? 0);

  /// The panel should open by itself.
  bool get shouldPrompt => hasUpdate && (!_isDismissed || isRequired);

  /// Looks for an update. Network problems are ignored on purpose: the game
  /// works offline, and the next check will find the update.
  Future<void> check() async {
    final backend = _backend;
    if (backend == null || _isChecking || _phase == UpdatePhase.downloading) {
      return;
    }
    _isChecking = true;
    _lastCheck = _clock();
    notifyListeners();
    try {
      final found = await backend.check(currentVersionCode);
      if (found == null) {
        _phase = UpdatePhase.none;
        _info = null;
      } else {
        _info = found.info;
        _phase = found.isDownloaded ? UpdatePhase.ready : UpdatePhase.available;
      }
    } on Object catch (error) {
      debugPrint('Update check failed: $error');
    }
    _isChecking = false;
    notifyListeners();
  }

  /// The one action behind the Update button: downloads if needed, asks for
  /// the permission if needed, and starts the installer.
  Future<void> update() async {
    final backend = _backend;
    if (backend == null || !hasUpdate || _phase == UpdatePhase.downloading) {
      return;
    }
    try {
      if (_phase == UpdatePhase.available || _phase == UpdatePhase.failed) {
        _progress = 0;
        _setPhase(UpdatePhase.downloading);
        final downloaded = await backend.download((progress) {
          // Whole percents are enough, and save hundreds of rebuilds.
          if ((progress * 100).floor() == (_progress * 100).floor()) return;
          _progress = progress.clamp(0.0, 1.0);
          notifyListeners();
        });
        if (!downloaded) {
          _setPhase(UpdatePhase.available);
          return;
        }
      }
      if (_phase == UpdatePhase.needsPermission) {
        await backend.requestPermission();
        return;
      }
      await _install(backend);
    } on Object catch (error) {
      debugPrint('Update failed: $error');
      _setPhase(UpdatePhase.failed);
    }
  }

  /// Call when the game comes back to the foreground.
  Future<void> onResume() async {
    final backend = _backend;
    if (backend == null) return;
    if (_phase == UpdatePhase.needsPermission) {
      try {
        if (await backend.canInstall()) await _install(backend);
      } on Object catch (error) {
        debugPrint('Update failed: $error');
        _setPhase(UpdatePhase.failed);
      }
      return;
    }
    final last = _lastCheck;
    if (last == null || _clock().difference(last) >= checkInterval) {
      await check();
    }
  }

  /// "Later": stay quiet until the next launch.
  void dismiss() {
    _isDismissed = true;
    notifyListeners();
  }

  void showPrompt() {
    _isDismissed = false;
    notifyListeners();
  }

  Future<void> _install(UpdateBackend backend) async {
    final start = await backend.install();
    _setPhase(switch (start) {
      InstallStart.started => UpdatePhase.ready,
      InstallStart.needsPermission => UpdatePhase.needsPermission,
    });
  }

  void _setPhase(UpdatePhase phase) {
    _phase = phase;
    notifyListeners();
  }
}
