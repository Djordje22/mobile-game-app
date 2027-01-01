// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get play => 'Jugar';

  @override
  String level(int number) {
    return 'Nivel $number';
  }

  @override
  String get hard => 'Difícil';

  @override
  String get shop => 'Tienda';

  @override
  String get dailyChallenge => 'Reto diario';

  @override
  String get dailyReady => 'Hay un nuevo puzle';

  @override
  String get dailyDone => 'Hecho por hoy. ¡Vuelve mañana!';

  @override
  String get dailyReminder => 'Recordatorio diario';

  @override
  String get dailyReminderHint =>
      'Por la noche, si el puzle del día aún te espera';

  @override
  String get keepStreak => 'Resuelve el puzle de hoy para mantener tu racha';

  @override
  String get allowNotifications =>
      'Permite las notificaciones de Gluggle en los ajustes del teléfono';

  @override
  String get dailyIntro => 'Un puzle nuevo al día. Vuelve cada día y gana más.';

  @override
  String day(int number) {
    return 'Día $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString días seguidos',
      one: '$countString día seguido',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get restart => 'Reiniciar';

  @override
  String get addTube => 'Tubo';

  @override
  String get hint => 'Pista';

  @override
  String get skip => 'Saltar';

  @override
  String get levelComplete => '¡Nivel superado!';

  @override
  String get dailyComplete => '¡Reto superado!';

  @override
  String get firstWin => 'Primera victoria de hoy';

  @override
  String get next => 'Siguiente';

  @override
  String get home => 'Inicio';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString movimientos',
      one: '$countString movimiento',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => '¡Sin salida!';

  @override
  String get stuckBody =>
      'Esta posición no tiene solución. Añade un tubo o retrocede.';

  @override
  String get extraTube => 'Tubo extra';

  @override
  String get undoMove => 'Deshacer movimiento';

  @override
  String get restartLevel => 'Reiniciar nivel';

  @override
  String get skipLevel => 'Saltar nivel';

  @override
  String get noHint => 'Desde aquí no hay solución. Deshaz un movimiento.';

  @override
  String get notEnoughTitle => 'Faltan monedas';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Necesitas $priceString monedas. Supera niveles y juega el reto diario para ganar más.';
  }

  @override
  String get getCoins => 'Más monedas';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Cerrar';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString deshacer más';
  }

  @override
  String get undoBody => 'Retrocede tus últimos movimientos en este nivel.';

  @override
  String get tubeBody => 'Un tubo vacío más para este nivel.';

  @override
  String get hintBody => 'Mira el mejor movimiento siguiente.';

  @override
  String get skipBody => 'Ve directo al siguiente nivel.';

  @override
  String get free => 'Gratis';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Pagar $priceString monedas';
  }

  @override
  String get doubleCoins => 'Duplicar monedas';

  @override
  String get noAdsTitle => 'Juega sin anuncios';

  @override
  String get noAdsBody =>
      'Sin banners ni anuncios entre niveles, para siempre. Los vídeos con premio que elijas ver se quedan.';

  @override
  String get notNow => 'Ahora no';

  @override
  String get bestValue => 'Mejor oferta';

  @override
  String get offerNoAds => 'Sin banners ni anuncios emergentes';

  @override
  String get offerTheme => 'Tubos y fondo Aurora';

  @override
  String get noAds => 'Sin anuncios';

  @override
  String get noAdsBundle => 'Pack sin anuncios';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString monedas',
      one: '$countString moneda',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Monedas';

  @override
  String get watchForCoins => 'Ver un vídeo y ganar monedas';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Quedan $countString hoy';
  }

  @override
  String get inBundle => 'En el pack';

  @override
  String get thanksNoAds => '¡Gracias! Se acabaron los anuncios.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return '¡Gracias! Se acabaron los anuncios y tienes $coinsString monedas y Aurora.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return '¡Gracias! Tienes $coinsString monedas más.';
  }

  @override
  String get purchasePending =>
      'Tu pago está pendiente. Recibirás la compra en cuanto se complete.';

  @override
  String get purchaseFailed => 'La compra no se completó. Inténtalo más tarde.';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get restoreDone => 'Tus compras están al día';

  @override
  String get restoreFailed =>
      'Google Play no responde. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get privacyChoices => 'Opciones de privacidad';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get previewStore => 'Versión de prueba: compras simuladas y gratis.';

  @override
  String get tubes => 'Tubos';

  @override
  String get backgrounds => 'Fondos';

  @override
  String get inUse => 'En uso';

  @override
  String get use => 'Usar';

  @override
  String get settings => 'Ajustes';

  @override
  String get sound => 'Sonido';

  @override
  String get haptics => 'Vibración';

  @override
  String get colorblind => 'Símbolos de color';

  @override
  String get colorblindHint => 'Muestra un símbolo distinto en cada color';

  @override
  String get language => 'Idioma';

  @override
  String get automatic => 'Automático';

  @override
  String version(String name) {
    return 'Versión $name';
  }

  @override
  String get tutorialPick => 'Toca un tubo para levantarlo';

  @override
  String get tutorialPour => 'Ahora toca dónde verter';

  @override
  String get tutorialGoal => 'Llena cada tubo de un solo color';

  @override
  String get tipUndo => '¿Un error? Deshacer lo arregla';

  @override
  String get tipHint => '¿Ayuda? La pista muestra el siguiente paso';

  @override
  String get tipHard => 'Nivel difícil: ¡más colores y más monedas!';

  @override
  String get tipTube => '¿Sin espacio? Añade un tubo';

  @override
  String get tipHidden => 'Vierte lo de arriba para ver qué hay bajo ?';

  @override
  String get updateTitle => '¡Nueva versión!';

  @override
  String updateVersion(String name) {
    return 'La versión $name está lista';
  }

  @override
  String get updateBodyPlain => 'Hay una nueva versión del juego.';

  @override
  String get updateNow => 'Actualizar';

  @override
  String get updateLater => 'Más tarde';

  @override
  String get updateDownloading => 'Descargando…';

  @override
  String get updateInstall => 'Instalar';

  @override
  String get updateInstallHint =>
      'Android te pedirá confirmar. Después abre el juego otra vez. Tu progreso está a salvo.';

  @override
  String get updatePermission => 'Abrir ajustes';

  @override
  String get updatePermissionHint =>
      'Permite que Gluggle instale actualizaciones y vuelve aquí. Solo hace falta una vez.';

  @override
  String get updateFailed =>
      'La descarga falló. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get updateRetry => 'Reintentar';

  @override
  String get updateRequired =>
      'Esta versión es demasiado antigua. Actualiza para seguir jugando.';

  @override
  String get checkUpdates => 'Buscar actualizaciones';

  @override
  String get checking => 'Buscando…';

  @override
  String get upToDate => 'Tienes la última versión';

  @override
  String get skinClassic => 'Clásico';

  @override
  String get skinLab => 'Laboratorio';

  @override
  String get skinCandy => 'Caramelo';

  @override
  String get skinRoyal => 'Real';

  @override
  String get skinSky => 'Cielo';

  @override
  String get skinPeach => 'Melocotón';

  @override
  String get skinMint => 'Menta';

  @override
  String get skinLavender => 'Lavanda';

  @override
  String get skinSea => 'Mar profundo';

  @override
  String get skinNight => 'Noche';
}
