// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get play => 'Jogar';

  @override
  String level(int number) {
    return 'Nível $number';
  }

  @override
  String get hard => 'Difícil';

  @override
  String get shop => 'Loja';

  @override
  String get dailyChallenge => 'Desafio diário';

  @override
  String get dailyReady => 'Tem um novo quebra-cabeça';

  @override
  String get dailyDone => 'Feito por hoje. Volte amanhã!';

  @override
  String get dailyReminder => 'Lembrete diário';

  @override
  String get dailyReminderHint =>
      'À noite, se o quebra-cabeça do dia ainda estiver esperando';

  @override
  String get keepStreak =>
      'Resolva o quebra-cabeça de hoje para manter sua sequência';

  @override
  String get allowNotifications =>
      'Permita as notificações do Gluggle nas configurações do celular';

  @override
  String get dailyIntro =>
      'Um quebra-cabeça novo por dia. Volte todo dia e ganhe mais.';

  @override
  String day(int number) {
    return 'Dia $number';
  }

  @override
  String streak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias seguidos',
      one: '$countString dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String get restart => 'Reiniciar';

  @override
  String get addTube => 'Tubo';

  @override
  String get hint => 'Dica';

  @override
  String get skip => 'Pular';

  @override
  String get levelComplete => 'Nível completo!';

  @override
  String get dailyComplete => 'Desafio completo!';

  @override
  String get firstWin => 'Primeira vitória de hoje';

  @override
  String get next => 'Próximo';

  @override
  String get home => 'Início';

  @override
  String moves(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jogadas',
      one: '$countString jogada',
    );
    return '$_temp0';
  }

  @override
  String get stuckTitle => 'Sem saída!';

  @override
  String get stuckBody =>
      'Esta posição não tem solução. Adicione um tubo ou volte.';

  @override
  String get extraTube => 'Tubo extra';

  @override
  String get undoMove => 'Desfazer jogada';

  @override
  String get restartLevel => 'Reiniciar nível';

  @override
  String get skipLevel => 'Pular nível';

  @override
  String get noHint => 'Não há solução daqui. Desfaça uma jogada.';

  @override
  String get notEnoughTitle => 'Faltam moedas';

  @override
  String notEnoughBody(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Você precisa de $priceString moedas. Vença níveis e jogue o desafio diário para ganhar mais.';
  }

  @override
  String get getCoins => 'Obter moedas';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Fechar';

  @override
  String moreUndos(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Mais $countString desfazer';
  }

  @override
  String get undoBody => 'Volte suas últimas jogadas neste nível.';

  @override
  String get tubeBody => 'Mais um tubo vazio para este nível.';

  @override
  String get hintBody => 'Veja a melhor próxima jogada.';

  @override
  String get skipBody => 'Vá direto para o próximo nível.';

  @override
  String get free => 'Grátis';

  @override
  String payCoins(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return 'Pagar $priceString moedas';
  }

  @override
  String get doubleCoins => 'Dobrar moedas';

  @override
  String get noAdsTitle => 'Jogue sem anúncios';

  @override
  String get noAdsBody =>
      'Sem banners e sem anúncios entre níveis, para sempre. Os vídeos com prêmio que você escolher continuam.';

  @override
  String get notNow => 'Agora não';

  @override
  String get bestValue => 'Melhor oferta';

  @override
  String get offerNoAds => 'Sem banners nem anúncios pop-up';

  @override
  String get offerTheme => 'Tubos e fundo Aurora';

  @override
  String get noAds => 'Sem anúncios';

  @override
  String get noAdsBundle => 'Pacote sem anúncios';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString moedas',
      one: '$countString moeda',
    );
    return '$_temp0';
  }

  @override
  String get coins => 'Moedas';

  @override
  String get watchForCoins => 'Ver um vídeo e ganhar moedas';

  @override
  String leftToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Restam $countString hoje';
  }

  @override
  String get inBundle => 'No pacote';

  @override
  String get thanksNoAds => 'Obrigado! Os anúncios sumiram.';

  @override
  String thanksBundle(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Obrigado! Os anúncios sumiram, e você ganhou $coinsString moedas e Aurora.';
  }

  @override
  String thanksCoins(int coins) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return 'Obrigado! Você ganhou $coinsString moedas.';
  }

  @override
  String get purchasePending =>
      'Seu pagamento está pendente. Você recebe a compra assim que ele for aprovado.';

  @override
  String get purchaseFailed =>
      'A compra não foi concluída. Tente de novo mais tarde.';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get restoreDone => 'Suas compras estão em dia';

  @override
  String get restoreFailed =>
      'O Google Play não respondeu. Verifique sua conexão e tente de novo.';

  @override
  String get privacyChoices => 'Opções de privacidade';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get previewStore => 'Versão de teste: compras simuladas e grátis.';

  @override
  String get tubes => 'Tubos';

  @override
  String get backgrounds => 'Fundos';

  @override
  String get inUse => 'Em uso';

  @override
  String get use => 'Usar';

  @override
  String get settings => 'Ajustes';

  @override
  String get sound => 'Som';

  @override
  String get haptics => 'Vibração';

  @override
  String get colorblind => 'Símbolos de cor';

  @override
  String get colorblindHint => 'Mostra um símbolo diferente em cada cor';

  @override
  String get language => 'Idioma';

  @override
  String get automatic => 'Automático';

  @override
  String version(String name) {
    return 'Versão $name';
  }

  @override
  String get tutorialPick => 'Toque em um tubo para pegá-lo';

  @override
  String get tutorialPour => 'Agora toque onde despejar';

  @override
  String get tutorialGoal => 'Encha cada tubo com uma só cor';

  @override
  String get tipUndo => 'Errou? É só desfazer';

  @override
  String get tipHint => 'Precisa de ajuda? A dica mostra a próxima jogada';

  @override
  String get tipHard => 'Nível difícil: mais cores, mais moedas!';

  @override
  String get tipTube => 'Sem espaço? Adicione um tubo';

  @override
  String get tipHidden => 'Despeje o de cima para ver o que há em ?';

  @override
  String get updateTitle => 'Nova versão!';

  @override
  String updateVersion(String name) {
    return 'A versão $name está pronta';
  }

  @override
  String get updateBodyPlain => 'Há uma nova versão do jogo.';

  @override
  String get updateNow => 'Atualizar';

  @override
  String get updateLater => 'Depois';

  @override
  String get updateDownloading => 'Baixando…';

  @override
  String get updateInstall => 'Instalar';

  @override
  String get updateInstallHint =>
      'O Android vai pedir confirmação. Depois abra o jogo de novo. Seu progresso está salvo.';

  @override
  String get updatePermission => 'Abrir ajustes';

  @override
  String get updatePermissionHint =>
      'Permita que o Gluggle instale atualizações e volte aqui. Só precisa fazer isso uma vez.';

  @override
  String get updateFailed =>
      'O download falhou. Verifique sua conexão e tente de novo.';

  @override
  String get updateRetry => 'Tentar de novo';

  @override
  String get updateRequired =>
      'Esta versão é antiga demais. Atualize para continuar jogando.';

  @override
  String get checkUpdates => 'Buscar atualizações';

  @override
  String get checking => 'Verificando…';

  @override
  String get upToDate => 'Você tem a versão mais nova';

  @override
  String get skinClassic => 'Clássico';

  @override
  String get skinLab => 'Laboratório';

  @override
  String get skinCandy => 'Doce';

  @override
  String get skinRoyal => 'Real';

  @override
  String get skinSky => 'Céu';

  @override
  String get skinPeach => 'Pêssego';

  @override
  String get skinMint => 'Menta';

  @override
  String get skinLavender => 'Lavanda';

  @override
  String get skinSea => 'Mar profundo';

  @override
  String get skinNight => 'Noite';
}
