import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/update/update_backend.dart';
import 'package:gluggle/update/update_controller.dart';
import 'package:gluggle/update/update_info.dart';

class _FakeBackend implements UpdateBackend {
  AvailableUpdate? update;
  bool allowed = true;
  bool downloadFails = false;
  int checks = 0;
  int downloads = 0;
  int installs = 0;
  int permissionRequests = 0;

  @override
  Future<AvailableUpdate?> check(int currentVersionCode) async {
    checks++;
    return update;
  }

  @override
  Future<bool> download(void Function(double progress) onProgress) async {
    downloads++;
    onProgress(0.5);
    if (downloadFails) throw const HttpException('offline');
    onProgress(1);
    return true;
  }

  @override
  Future<InstallStart> install() async {
    if (!allowed) return InstallStart.needsPermission;
    installs++;
    return InstallStart.started;
  }

  @override
  Future<bool> canInstall() async => allowed;

  @override
  Future<void> requestPermission() async => permissionRequests++;
}

UpdateInfo _info({int code = 5, int min = 0}) => UpdateInfo(
  versionCode: code,
  versionName: '0.$code.0',
  url: Uri.parse('https://example.com/a.apk'),
  sha256: 'a' * 64,
  size: 10,
  minVersionCode: min,
);

void main() {
  group('UpdateController', () {
    late _FakeBackend backend;
    late UpdateController controller;
    var now = DateTime(2027);

    setUp(() {
      now = DateTime(2027);
      backend = _FakeBackend();
      controller = UpdateController(
        currentVersionCode: 2,
        backend: backend,
        clock: () => now,
      );
    });

    test('stays quiet when up to date', () async {
      await controller.check();
      expect(controller.hasUpdate, isFalse);
      expect(controller.shouldPrompt, isFalse);
    });

    test('one tap downloads and starts the installer', () async {
      backend.update = AvailableUpdate(info: _info());
      await controller.check();
      expect(controller.shouldPrompt, isTrue);
      final phases = <UpdatePhase>{};
      controller.addListener(() => phases.add(controller.phase));
      await controller.update();
      expect(phases, contains(UpdatePhase.downloading));
      expect(backend.installs, 1);
      expect(controller.phase, UpdatePhase.ready);

      // The player canceled the system dialog: no second download.
      await controller.update();
      expect(backend.downloads, 1);
      expect(backend.installs, 2);
    });

    test('continues by itself once the permission is granted', () async {
      backend
        ..update = AvailableUpdate(info: _info())
        ..allowed = false;
      await controller.check();
      await controller.update();
      expect(controller.phase, UpdatePhase.needsPermission);
      await controller.update();
      expect(backend.permissionRequests, 1);

      await controller.onResume();
      expect(controller.phase, UpdatePhase.needsPermission);
      backend.allowed = true;
      await controller.onResume();
      expect(backend.installs, 1);
      expect(backend.downloads, 1);
    });

    test('a failed download can be retried', () async {
      backend
        ..update = AvailableUpdate(info: _info())
        ..downloadFails = true;
      await controller.check();
      await controller.update();
      expect(controller.phase, UpdatePhase.failed);
      backend.downloadFails = false;
      await controller.update();
      expect(backend.installs, 1);
    });

    test('later hides the prompt, unless the update is required', () async {
      backend.update = AvailableUpdate(info: _info());
      await controller.check();
      controller.dismiss();
      expect(controller.shouldPrompt, isFalse);
      expect(controller.hasUpdate, isTrue);

      backend.update = AvailableUpdate(info: _info(min: 3));
      await controller.check();
      expect(controller.isRequired, isTrue);
      expect(controller.shouldPrompt, isTrue);
    });

    test('checks again on resume, but not too often', () async {
      await controller.check();
      await controller.onResume();
      expect(backend.checks, 1);
      now = now.add(const Duration(hours: 2));
      await controller.onResume();
      expect(backend.checks, 2);
    });

    test('does nothing without a backend', () async {
      final none = UpdateController(currentVersionCode: 1);
      await none.check();
      await none.update();
      await none.onResume();
      expect(none.isSupported, isFalse);
      expect(none.hasUpdate, isFalse);
    });
  });

  group('GithubUpdateBackend', () {
    late HttpServer server;
    late Directory directory;
    late List<int> apk;
    late Map<String, Object?> manifest;
    late GithubUpdateBackend backend;

    setUp(() async {
      apk = List.generate(200000, (i) => i * 7 % 256);
      directory = Directory.systemTemp.createTempSync('gluggle_update');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final base = 'http://127.0.0.1:${server.port}';
      manifest = {
        'versionCode': 7,
        'versionName': '0.7.0',
        'url': '$base/redirect',
        'sha256': '${sha256.convert(apk)}',
        'size': apk.length,
        'notes': ['New things'],
      };
      server.listen((request) {
        final response = request.response;
        switch (request.uri.path) {
          case '/latest.json':
            response.write(jsonEncode(manifest));
          // GitHub answers release downloads with a redirect.
          case '/redirect':
            response
              ..statusCode = HttpStatus.found
              ..headers.set('location', '$base/app.apk');
          case '/app.apk':
            response.add(apk);
          default:
            response.statusCode = HttpStatus.notFound;
        }
        response.close();
      });
      backend = GithubUpdateBackend(
        manifest: Uri.parse('$base/latest.json'),
        directory: directory,
      );
    });

    tearDown(() async {
      await server.close(force: true);
      directory.deleteSync(recursive: true);
    });

    test('downloads and verifies a newer version', () async {
      final update = await backend.check(6);
      expect(update!.info!.versionName, '0.7.0');
      expect(update.info!.notes, ['New things']);
      expect(update.isDownloaded, isFalse);
      var last = 0.0;
      expect(await backend.download((p) => last = p), isTrue);
      expect(last, 1);
      expect(File('${directory.path}/gluggle-7.apk').readAsBytesSync(), apk);
      expect((await backend.check(6))!.isDownloaded, isTrue);
    });

    test('ignores the same or an older version and cleans up', () async {
      File('${directory.path}/gluggle-7.apk').writeAsBytesSync(apk);
      expect(await backend.check(7), isNull);
      expect(directory.listSync(), isEmpty);
    });

    test('rejects a damaged download and leaves nothing behind', () async {
      manifest['sha256'] = 'b' * 64;
      await backend.check(6);
      await expectLater(
        backend.download((_) {}),
        throwsA(isA<FormatException>()),
      );
      expect(directory.listSync(), isEmpty);
    });

    test('rejects a download larger than announced', () async {
      manifest['size'] = 1000;
      await backend.check(6);
      await expectLater(
        backend.download((_) {}),
        throwsA(isA<FormatException>()),
      );
      expect(directory.listSync(), isEmpty);
    });
  });

  test('a malformed manifest is rejected', () {
    expect(
      () => UpdateInfo.fromJson({'versionCode': 1}),
      throwsFormatException,
    );
    expect(() => UpdateInfo.fromJson('x'), throwsFormatException);
  });

  // Every installed copy reads this file, so a mistake in it stops updates.
  final published = File('release/latest.json');
  test('the published manifest is valid', () {
    final info = UpdateInfo.fromJson(jsonDecode(published.readAsStringSync()));
    expect(info.versionCode, greaterThan(1));
    expect(info.minVersionCode, lessThanOrEqualTo(info.versionCode));
    expect(info.notes, isNotEmpty);
    expect(info.url.path, endsWith('gluggle-v${info.versionName}.apk'));
  }, skip: !published.existsSync());
}
