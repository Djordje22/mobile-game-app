// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get play => 'Main';

  @override
  String level(int number) {
    return 'Level $number';
  }

  @override
  String get hard => 'Sulit';

  @override
  String get shop => 'Toko';

  @override
  String get dailyChallenge => 'Tantangan Harian';

  @override
  String get dailyReady => 'Puzzle baru sudah siap';

  @override
  String get dailyDone => 'Selesai untuk hari ini. Kembali besok!';

  @override
  String get dailyReminder => 'Pengingat harian';

  @override
  String get dailyReminderHint =>
      'Malam hari, jika puzzle hari ini masih menunggu';

  @override
  String get keepStreak =>
      'Selesaikan puzzle hari ini agar rentetanmu tidak putus';

  @override
  String get allowNotifications =>
      'Izinkan notifikasi Gluggle di setelan ponsel';

  @override
  String get dailyIntro =>
      'Satu puzzle baru setiap hari. Kembali tiap hari untuk hadiah lebih besar.';

  @override
  String day(int number) {
    return 'Hari $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hari berturut-turut',
      one: '$countString hari berturut-turut',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Urungkan';

  @override
  String get restart => 'Ulangi';

  @override
  String get addTube => 'Tabung';

  @override
  String get hint => 'Petunjuk';

  @override
  String get skip => 'Lewati';

  @override
  String get levelComplete => 'Level selesai!';

  @override
  String get dailyComplete => 'Tantangan selesai!';

  @override
  String get firstWin => 'Menang pertama hari ini';

  @override
  String get next => 'Lanjut';

  @override
  String get home => 'Beranda';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString langkah',
      one: '$countString langkah',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'Jalan buntu!';

  @override
  String get stuckBody =>
      'Posisi ini tidak bisa diselesaikan. Tambah tabung atau mundur selangkah.';

  @override
  String get extraTube => 'Tabung tambahan';

  @override
  String get undoMove => 'Urungkan langkah';

  @override
  String get restartLevel => 'Ulangi level';

  @override
  String get skipLevel => 'Lewati level';

  @override
  String get noHint => 'Tidak ada solusi dari sini. Coba urungkan.';

  @override
  String get notEnoughTitle => 'Koin tidak cukup';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Kamu butuh $priceString koin. Menangkan level dan mainkan Tantangan Harian untuk dapat lebih banyak.';
  }

  @override
  String get getCoins => 'Dapatkan koin';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Tutup';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString urungkan lagi';
  }

  @override
  String get undoBody => 'Batalkan langkah terakhirmu di level ini.';

  @override
  String get tubeBody => 'Satu tabung kosong lagi untuk level ini.';

  @override
  String get hintBody => 'Lihat langkah terbaik berikutnya.';

  @override
  String get skipBody => 'Langsung ke level berikutnya.';

  @override
  String get free => 'Gratis';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Bayar $priceString koin';
  }

  @override
  String get doubleCoins => 'Gandakan koin';

  @override
  String get noAdsTitle => 'Main tanpa iklan';

  @override
  String get noAdsBody =>
      'Tanpa banner dan iklan antar level, selamanya. Video berhadiah pilihanmu tetap ada.';

  @override
  String get notNow => 'Nanti saja';

  @override
  String get bestValue => 'Paling hemat';

  @override
  String get offerNoAds => 'Tanpa banner dan iklan pop-up';

  @override
  String get offerTheme => 'Tabung dan latar Aurora';

  @override
  String get noAds => 'Tanpa Iklan';

  @override
  String get noAdsBundle => 'Paket Tanpa Iklan';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString koin',
      one: '$countString koin',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Koin';

  @override
  String get watchForCoins => 'Tonton video untuk koin gratis';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Sisa $countString hari ini';
  }

  @override
  String get inBundle => 'Dalam paket';

  @override
  String get thanksNoAds => 'Terima kasih! Iklan sudah hilang.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Terima kasih! Iklan hilang, dan kamu dapat $coinsString koin serta Aurora.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Terima kasih! Kamu dapat $coinsString koin.';
  }

  @override
  String get purchasePending =>
      'Pembayaranmu masih diproses. Pembelianmu masuk begitu selesai.';

  @override
  String get purchaseFailed => 'Pembelian gagal. Coba lagi nanti.';

  @override
  String get restorePurchases => 'Pulihkan pembelian';

  @override
  String get restoreDone => 'Pembelianmu sudah diperbarui';

  @override
  String get restoreFailed =>
      'Google Play tidak merespons. Periksa koneksimu dan coba lagi.';

  @override
  String get privacyChoices => 'Pilihan privasi';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get previewStore =>
      'Versi pratinjau: pembelian hanya simulasi dan gratis.';

  @override
  String get tubes => 'Tabung';

  @override
  String get backgrounds => 'Latar';

  @override
  String get inUse => 'Dipakai';

  @override
  String get use => 'Pakai';

  @override
  String get settings => 'Pengaturan';

  @override
  String get sound => 'Suara';

  @override
  String get haptics => 'Getaran';

  @override
  String get colorblind => 'Simbol warna';

  @override
  String get colorblindHint => 'Menampilkan simbol berbeda di tiap warna';

  @override
  String get language => 'Bahasa';

  @override
  String get automatic => 'Otomatis';

  @override
  String version(String name) {
    return 'Versi $name';
  }

  @override
  String get tutorialPick => 'Ketuk tabung untuk mengangkatnya';

  @override
  String get tutorialPour => 'Sekarang ketuk tabung tujuan';

  @override
  String get tutorialGoal => 'Isi tiap tabung dengan satu warna';

  @override
  String get tipUndo => 'Salah langkah? Urungkan saja';

  @override
  String get tipHint =>
      'Butuh bantuan? Petunjuk menunjukkan langkah berikutnya';

  @override
  String get tipHard => 'Level sulit: lebih banyak warna dan koin!';

  @override
  String get tipTube => 'Kehabisan tempat? Tambah tabung';

  @override
  String get tipHidden => 'Tuang yang di atas untuk melihat isi ?';

  @override
  String get updateTitle => 'Versi baru!';

  @override
  String updateVersion(String name) {
    return 'Versi $name sudah siap';
  }

  @override
  String get updateBodyPlain => 'Versi baru game ini sudah siap.';

  @override
  String get updateNow => 'Perbarui';

  @override
  String get updateLater => 'Nanti';

  @override
  String get updateDownloading => 'Mengunduh…';

  @override
  String get updateInstall => 'Pasang';

  @override
  String get updateInstallHint =>
      'Android akan meminta konfirmasi. Lalu buka lagi gamenya. Progresmu aman.';

  @override
  String get updatePermission => 'Buka pengaturan';

  @override
  String get updatePermissionHint =>
      'Izinkan Gluggle memasang pembaruan, lalu kembali ke sini. Cukup sekali saja.';

  @override
  String get updateFailed => 'Unduhan gagal. Periksa koneksimu dan coba lagi.';

  @override
  String get updateRetry => 'Coba lagi';

  @override
  String get updateRequired =>
      'Versi ini terlalu lama. Perbarui untuk terus bermain.';

  @override
  String get checkUpdates => 'Cek pembaruan';

  @override
  String get checking => 'Memeriksa…';

  @override
  String get upToDate => 'Kamu sudah pakai versi terbaru';

  @override
  String get skinClassic => 'Klasik';

  @override
  String get skinLab => 'Lab';

  @override
  String get skinCandy => 'Permen';

  @override
  String get skinRoyal => 'Kerajaan';

  @override
  String get skinSky => 'Langit';

  @override
  String get skinPeach => 'Persik';

  @override
  String get skinMint => 'Mint';

  @override
  String get skinLavender => 'Lavender';

  @override
  String get skinSea => 'Laut dalam';

  @override
  String get skinNight => 'Malam';
}
