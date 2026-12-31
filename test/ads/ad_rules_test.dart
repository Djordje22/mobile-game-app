import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/ads/ad_policy.dart';
import 'package:gluggle/config/ad_config.dart';

void main() {
  group('AdConfig', () {
    const testUnit = '${AdConfig.testPublisher}/1033173712';
    const appId = 'ca-app-pub-1234567890123456~1111111111';
    const unit = 'ca-app-pub-1234567890123456/2222222222';

    String? choose({
      required bool isRelease,
      String app = appId,
      String real = unit,
    }) => AdConfig.choose(
      isRelease: isRelease,
      appId: app,
      real: real,
      test: testUnit,
    );

    test('debug builds use test ads even when real IDs exist', () {
      expect(choose(isRelease: false), testUnit);
    });

    test('release builds use only real IDs', () {
      expect(choose(isRelease: true), unit);
      expect(choose(isRelease: true, real: ''), isNull);
      expect(choose(isRelease: true, app: ''), isNull);
      expect(choose(isRelease: true, real: testUnit), isNull);
      expect(
        choose(isRelease: true, app: '${AdConfig.testPublisher}~3347511713'),
        isNull,
      );
    });
  });

  group('AdPolicy', () {
    var now = DateTime(2027);
    setUp(() => now = DateTime(2027));
    void wait(int seconds) => now = now.add(Duration(seconds: seconds));
    AdPolicy create({bool isFirstSession = false}) =>
        AdPolicy(isFirstSession: isFirstSession, clock: () => now);

    test('no interstitial before level 4', () {
      final policy = create();
      expect(policy.allowsInterstitial(wonLevel: 3), isFalse);
      expect(policy.allowsInterstitial(wonLevel: 4), isTrue);
    });

    test('the first three minutes of the first session are quiet', () {
      final policy = create(isFirstSession: true);
      wait(179);
      expect(policy.allowsInterstitial(wonLevel: 9), isFalse);
      wait(1);
      expect(policy.allowsInterstitial(wonLevel: 9), isTrue);
    });

    test('interstitials keep their distance', () {
      final policy = create()..noteInterstitial();
      wait(59);
      expect(policy.allowsInterstitial(wonLevel: 9), isFalse);
      wait(1);
      expect(policy.allowsInterstitial(wonLevel: 9), isTrue);
      policy.noteRewarded();
      wait(44);
      expect(policy.allowsInterstitial(wonLevel: 9), isFalse);
      wait(1);
      expect(policy.allowsInterstitial(wonLevel: 9), isTrue);
    });

    test('app open ads are off by default', () {
      expect(create().allowsAppOpen, isFalse);
    });
  });
}
