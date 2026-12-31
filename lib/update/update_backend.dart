import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../config/app_config.dart';
import 'update_info.dart';

/// Result of asking for a newer version.
class AvailableUpdate {
  const AvailableUpdate({this.info, this.isDownloaded = false});

  /// Details, when the source provides them. Google Play does not.
  final UpdateInfo? info;
  final bool isDownloaded;
}

enum InstallStart {
  /// The system took over. The game closes when the update is installed.
  started,

  /// The player first has to allow this app to install updates.
  needsPermission,
}

/// Where updates come from.
abstract interface class UpdateBackend {
  /// Returns null when the game is up to date.
  Future<AvailableUpdate?> check(int currentVersionCode);

  /// Completes with false when the player declined the download.
  Future<bool> download(void Function(double progress) onProgress);

  Future<InstallStart> install();

  /// True once [install] no longer needs a permission.
  Future<bool> canInstall();

  Future<void> requestPermission();

  /// The backend for this build, or null where updates do not apply.
  static UpdateBackend? forThisBuild() {
    // The preview build is a separate app, so no release can replace it.
    if (!Platform.isAndroid || kProfileMode) return null;
    return switch (appFlavor) {
      'sideload' => GithubUpdateBackend(),
      'play' => PlayUpdateBackend(),
      _ => null,
    };
  }
}

const MethodChannel _channel = MethodChannel('gluggle/updater');

/// Updates APKs that were installed from GitHub releases.
class GithubUpdateBackend implements UpdateBackend {
  GithubUpdateBackend({Uri? manifest, this._directory})
    : _manifest = manifest ?? Uri.parse(AppConfig.updateManifest);

  static const Duration _timeout = Duration(seconds: 15);

  final Uri _manifest;
  Directory? _directory;
  UpdateInfo? _info;

  Future<File> _apkFor(UpdateInfo info) async {
    final directory = _directory ??= Directory(
      (await _channel.invokeMethod<String>('directory'))!,
    );
    return File('${directory.path}/gluggle-${info.versionCode}.apk');
  }

  @override
  Future<AvailableUpdate?> check(int currentVersionCode) async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(_manifest);
      final response = await request.close().timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Status ${response.statusCode}', uri: _manifest);
      }
      final text = await response.transform(utf8.decoder).join();
      final info = UpdateInfo.fromJson(jsonDecode(text));
      if (info.versionCode <= currentVersionCode) {
        await _deleteDownloads(except: null);
        return null;
      }
      _info = info;
      final apk = await _apkFor(info);
      await _deleteDownloads(except: apk);
      return AvailableUpdate(
        info: info,
        isDownloaded: apk.existsSync() && await _isValid(apk, info),
      );
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<bool> download(void Function(double progress) onProgress) async {
    final info = _info!;
    final apk = await _apkFor(info);
    if (apk.existsSync() && await _isValid(apk, info)) return true;

    final part = File('${apk.path}.part');
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(info.url);
      final response = await request.close().timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Status ${response.statusCode}', uri: info.url);
      }
      final sink = part.openWrite();
      var received = 0;
      try {
        // A stalled connection fails instead of hanging forever.
        await for (final chunk in response.timeout(_timeout)) {
          sink.add(chunk);
          received += chunk.length;
          if (received > info.size) {
            throw const FormatException('The download is too large');
          }
          onProgress(received / info.size);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
      if (!await _isValid(part, info)) {
        throw const FormatException('The download is damaged');
      }
      await part.rename(apk.path);
      return true;
    } finally {
      client.close(force: true);
      if (part.existsSync()) await part.delete();
    }
  }

  @override
  Future<InstallStart> install() async {
    if (!await canInstall()) return InstallStart.needsPermission;
    final apk = await _apkFor(_info!);
    await _channel.invokeMethod<void>('install', apk.path);
    return InstallStart.started;
  }

  @override
  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  @override
  Future<void> requestPermission() =>
      _channel.invokeMethod<void>('requestPermission');

  static Future<bool> _isValid(File file, UpdateInfo info) async {
    if (await file.length() != info.size) return false;
    final digest = await sha256.bind(file.openRead()).first;
    return '$digest' == info.sha256;
  }

  /// Old downloads are useless once a newer version is known or installed.
  Future<void> _deleteDownloads({required File? except}) async {
    final directory = _directory ??= Directory(
      (await _channel.invokeMethod<String>('directory'))!,
    );
    if (!directory.existsSync()) return;
    for (final file in directory.listSync().whereType<File>()) {
      if (file.path != except?.path) await file.delete();
    }
  }
}

/// Google Play's own in-app updates. Play downloads in the background and
/// restarts the game after installing.
class PlayUpdateBackend implements UpdateBackend {
  @override
  Future<AvailableUpdate?> check(int currentVersionCode) async =>
      switch (await _channel.invokeMethod<String>('playCheck')) {
        'available' => const AvailableUpdate(),
        'downloaded' => const AvailableUpdate(isDownloaded: true),
        _ => null,
      };

  @override
  Future<bool> download(void Function(double progress) onProgress) async {
    final done = Completer<bool>();
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'progress':
          onProgress(call.arguments as double);
        case 'downloaded':
          if (!done.isCompleted) done.complete(true);
        case 'failed':
          if (!done.isCompleted) {
            done.completeError(const HttpException('Play download failed'));
          }
      }
    });
    try {
      final accepted = await _channel.invokeMethod<bool>('playDownload');
      return accepted == true && await done.future;
    } finally {
      _channel.setMethodCallHandler(null);
    }
  }

  @override
  Future<InstallStart> install() async {
    await _channel.invokeMethod<void>('playInstall');
    return InstallStart.started;
  }

  @override
  Future<bool> canInstall() async => true;

  @override
  Future<void> requestPermission() async {}
}
