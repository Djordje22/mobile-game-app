// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get play => 'Oyna';

  @override
  String level(int number) {
    return 'Seviye $number';
  }

  @override
  String get hard => 'Zor';

  @override
  String get shop => 'Mağaza';

  @override
  String get dailyChallenge => 'Günün Bulmacası';

  @override
  String get dailyReady => 'Yeni bulmaca hazır';

  @override
  String get dailyDone => 'Bugünlük bitti. Yarın yine gel!';

  @override
  String get dailyReminder => 'Günlük hatırlatma';

  @override
  String get dailyReminderHint => 'Akşamları, günün bulmacası hâlâ bekliyorsa';

  @override
  String get keepStreak => 'Serini sürdürmek için bugünün bulmacasını çöz';

  @override
  String get allowNotifications =>
      'Telefon ayarlarından Gluggle bildirimlerine izin ver';

  @override
  String get dailyIntro =>
      'Her gün yeni bir bulmaca. Her gün gel, ödüller büyüsün.';

  @override
  String day(int number) {
    return '$number. gün';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gün üst üste',
      one: '$countString gündür',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Geri al';

  @override
  String get restart => 'Baştan';

  @override
  String get addTube => 'Tüp';

  @override
  String get hint => 'İpucu';

  @override
  String get skip => 'Atla';

  @override
  String get levelComplete => 'Seviye tamam!';

  @override
  String get dailyComplete => 'Günlük tamam!';

  @override
  String get firstWin => 'Bugünün ilk galibiyeti';

  @override
  String get next => 'Sonraki';

  @override
  String get home => 'Ana ekran';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hamle',
      one: '$countString hamle',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'Çıkış yok!';

  @override
  String get stuckBody => 'Bu durum çözülemez. Ek tüp al veya geri dön.';

  @override
  String get extraTube => 'Ek tüp';

  @override
  String get undoMove => 'Son hamleyi geri al';

  @override
  String get restartLevel => 'Yeniden başla';

  @override
  String get skipLevel => 'Seviyeyi atla';

  @override
  String get noHint => 'Buradan çözüm yok. Hamleni geri al.';

  @override
  String get notEnoughTitle => 'Yeterli jeton yok';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$priceString jeton gerekiyor. Daha fazlası için seviyeleri geç ve günün bulmacasını çöz.';
  }

  @override
  String get getCoins => 'Jeton al';

  @override
  String get ok => 'Tamam';

  @override
  String get close => 'Kapat';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString geri alma hakkı';
  }

  @override
  String get undoBody => 'Bu seviyedeki son hamlelerini geri al.';

  @override
  String get tubeBody => 'Bu seviye için bir boş tüp daha.';

  @override
  String get hintBody => 'En iyi sonraki hamleyi gör.';

  @override
  String get skipBody => 'Doğrudan sonraki seviyeye geç.';

  @override
  String get free => 'Ücretsiz';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$priceString jeton öde';
  }

  @override
  String get doubleCoins => 'Jetonları ikiye katla';

  @override
  String get noAdsTitle => 'Reklamsız oyna';

  @override
  String get noAdsBody =>
      'Banner yok, seviyeler arasında reklam yok, sonsuza dek. Ödül için kendi seçtiğin videolar kalır.';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get bestValue => 'En avantajlı';

  @override
  String get offerNoAds => 'Banner ve açılır reklam yok';

  @override
  String get offerTheme => 'Aurora tüpler ve arka plan';

  @override
  String get noAds => 'Reklamsız';

  @override
  String get noAdsBundle => 'Reklamsız paket';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jeton',
      one: '$countString jeton',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Jetonlar';

  @override
  String get watchForCoins => 'Ücretsiz jeton için video izle';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Bugün $countString kaldı';
  }

  @override
  String get inBundle => 'Pakette';

  @override
  String get thanksNoAds => 'Teşekkürler! Reklamlar gitti.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Teşekkürler! Reklamlar gitti, $coinsString jeton ve Aurora senin.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Teşekkürler! $coinsString jeton aldın.';
  }

  @override
  String get purchasePending =>
      'Ödemen bekliyor. Onaylanınca satın aldığın hemen gelir.';

  @override
  String get purchaseFailed =>
      'Satın alma tamamlanmadı. Lütfen sonra tekrar dene.';

  @override
  String get restorePurchases => 'Satın almaları geri yükle';

  @override
  String get restoreDone => 'Satın almaların güncel';

  @override
  String get restoreFailed =>
      'Google Play yanıt vermedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get privacyChoices => 'Gizlilik seçenekleri';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get previewStore =>
      'Önizleme: satın almalar deneme amaçlı ve ücretsiz.';

  @override
  String get tubes => 'Tüpler';

  @override
  String get backgrounds => 'Arka planlar';

  @override
  String get inUse => 'Kullanımda';

  @override
  String get use => 'Kullan';

  @override
  String get settings => 'Ayarlar';

  @override
  String get sound => 'Ses';

  @override
  String get haptics => 'Titreşim';

  @override
  String get colorblind => 'Renk sembolleri';

  @override
  String get colorblindHint => 'Her rengin üzerinde farklı bir sembol gösterir';

  @override
  String get language => 'Dil';

  @override
  String get automatic => 'Otomatik';

  @override
  String version(String name) {
    return 'Sürüm $name';
  }

  @override
  String get tutorialPick => 'Almak için bir tüpe dokun';

  @override
  String get tutorialPour => 'Şimdi dökeceğin tüpe dokun';

  @override
  String get tutorialGoal => 'Her tüpü tek renkle doldur';

  @override
  String get tipUndo => 'Hata mı yaptın? Geri al';

  @override
  String get tipHint => 'Yardım mı lazım? İpucu sonraki hamleyi gösterir';

  @override
  String get tipHard => 'Zor seviye: daha çok renk, daha çok jeton!';

  @override
  String get tipTube => 'Yer mi kalmadı? Ek tüp al';

  @override
  String get tipHidden => '? altında ne olduğunu görmek için üsttekini dök';

  @override
  String get updateTitle => 'Yeni sürüm!';

  @override
  String updateVersion(String name) {
    return '$name sürümü hazır';
  }

  @override
  String get updateBodyPlain => 'Oyunun yeni sürümü hazır.';

  @override
  String get updateNow => 'Güncelle';

  @override
  String get updateLater => 'Sonra';

  @override
  String get updateDownloading => 'İndiriliyor…';

  @override
  String get updateInstall => 'Yükle';

  @override
  String get updateInstallHint =>
      'Android onay isteyecek. Sonra oyunu tekrar aç. İlerlemen güvende.';

  @override
  String get updatePermission => 'Ayarları aç';

  @override
  String get updatePermissionHint =>
      'Gluggle’ın güncelleme yüklemesine izin ver, sonra buraya dön. Bunu bir kez yapman yeterli.';

  @override
  String get updateFailed =>
      'İndirme başarısız. Bağlantını kontrol edip tekrar dene.';

  @override
  String get updateRetry => 'Tekrar dene';

  @override
  String get updateRequired =>
      'Bu sürüm çok eski. Oynamaya devam etmek için güncelle.';

  @override
  String get checkUpdates => 'Güncellemeleri denetle';

  @override
  String get checking => 'Denetleniyor…';

  @override
  String get upToDate => 'En yeni sürüme sahipsin';

  @override
  String get skinClassic => 'Klasik';

  @override
  String get skinLab => 'Laboratuvar';

  @override
  String get skinCandy => 'Şeker';

  @override
  String get skinRoyal => 'Kraliyet';

  @override
  String get skinSky => 'Gökyüzü';

  @override
  String get skinPeach => 'Şeftali';

  @override
  String get skinMint => 'Nane';

  @override
  String get skinLavender => 'Lavanta';

  @override
  String get skinSea => 'Derin deniz';

  @override
  String get skinNight => 'Gece';
}
