import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/app.dart';
import 'package:gluggle/config/economy.dart';
import 'package:gluggle/data/level_repository.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/game/move.dart';
import 'package:gluggle/game/solver.dart';
import 'package:gluggle/services/haptics_service.dart';
import 'package:gluggle/state/app_state.dart';
import 'package:gluggle/store/products.dart';
import 'package:gluggle/ui/board/board_view.dart';
import 'package:gluggle/ui/l10n.dart';

import '../support/fakes.dart';

/// Set `SHOTS=<folder>` to get a picture of every screen in every language.
final String? _shots = Platform.environment['SHOTS'];

Future<void> _run(WidgetTester tester, int milliseconds) async {
  for (var t = 0; t < milliseconds; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The real fonts, because the test font has other widths.
Future<void> _loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  for (final family
      in (manifest as List<Object?>).cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font
        in (family['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

Map<String, Object?> _arb(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
        as Map<String, Object?>;

/// Characters of a font, from its format 4 table.
Set<int> _characters(ByteData font) {
  final tables = font.getUint16(4);
  for (var i = 0; i < tables; i++) {
    final record = 12 + i * 16;
    if (font.getUint32(record) != 0x636D6170) continue; // "cmap"
    final cmap = font.getUint32(record + 8);
    for (var j = 0; j < font.getUint16(cmap + 2); j++) {
      final table = cmap + font.getUint32(cmap + 4 + j * 8 + 4);
      if (font.getUint16(table) != 4) continue;
      final segments = font.getUint16(table + 6) ~/ 2;
      return {
        for (var s = 0; s < segments; s++)
          for (
            var c = font.getUint16(table + 16 + segments * 2 + s * 2);
            c <= font.getUint16(table + 14 + s * 2) && c != 0xFFFF;
            c++
          )
            c,
      };
    }
  }
  throw const FormatException('No format 4 character table');
}

void main() {
  final codes = [for (final language in GameLanguage.values) language.code];

  test('every language has every text with the same placeholders', () {
    final english = _arb('en');
    final keys = english.keys.where((key) => !key.startsWith('@')).toSet();
    final placeholder = RegExp(r'\{(\w+)[,}]');
    Set<String?> placeholders(Object? text) => {
      for (final match in placeholder.allMatches(text! as String))
        if (english.values.whereType<Map<String, Object?>>().any(
          (meta) =>
              (meta['placeholders'] as Map<String, Object?>?)?.containsKey(
                match[1],
              ) ??
              false,
        ))
          match[1],
    };
    for (final code in codes) {
      final texts = _arb(code)..removeWhere((key, _) => key.startsWith('@'));
      expect(texts.keys.toSet(), keys, reason: code);
      for (final key in keys) {
        expect(
          placeholders(texts[key]),
          placeholders(english[key]),
          reason: '$code: $key',
        );
      }
    }
  });

  test('the font has every letter', () {
    final font = _characters(
      ByteData.sublistView(File('assets/fonts/Fredoka.ttf').readAsBytesSync()),
    );
    // The text engine builds these from a letter and an accent.
    expect(font, containsAll([0x301, 0x306, 0x307, 0x30C]));
    final composed = 'čćğİČĆĞ'.runes.toSet();
    for (final code in codes) {
      final used = {
        for (final entry in _arb(code).entries)
          if (!entry.key.startsWith('@')) ...(entry.value! as String).runes,
      };
      expect(
        String.fromCharCodes(used.difference(font).difference(composed)),
        isEmpty,
        reason: code,
      );
    }
  });

  test('numbers and plurals follow the language', () {
    AppLocalizations texts(GameLanguage language) =>
        lookupAppLocalizations(language.locale);
    expect(texts(GameLanguage.english).moves(1), '1 move');
    expect(texts(GameLanguage.english).number(18000), '18,000');
    expect(texts(GameLanguage.german).coinCount(18000), '18.000 Münzen');
    final serbian = texts(GameLanguage.serbian);
    expect(
      [
        for (final n in const [1, 2, 5, 11, 21, 22]) serbian.moves(n),
      ],
      ['1 potez', '2 poteza', '5 poteza', '11 poteza', '21 potez', '22 poteza'],
    );
    expect(serbian.coinCount(1800), '1.800 novčića');
    for (final language in GameLanguage.values) {
      for (final product in StoreProduct.values) {
        expect(texts(language).product(product), isNotEmpty);
      }
    }
  });

  group('phone language', () {
    late LevelRepository levels;
    setUpAll(() async => levels = await LevelRepository.load(rootBundle));

    Future<void> expectPlay(
      WidgetTester tester,
      Locale phone,
      String text, [
      SaveData save = const SaveData(),
    ]) async {
      tester.platformDispatcher.localesTestValue = [phone];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(
        GluggleApp(
          state: AppState(
            levels: levels,
            store: MemorySaveStore(),
            save: save,
            haptics: HapticsService(enabled: false),
          ),
        ),
      );
      await _run(tester, 100);
      expect(find.text(text), findsOneWidget, reason: '$phone');
      await tester.pumpWidget(const SizedBox());
    }

    testWidgets('is used until the player picks one', (tester) async {
      await expectPlay(tester, const Locale('sr', 'RS'), 'Igraj');
      await expectPlay(
        tester,
        const Locale.fromSubtags(
          languageCode: 'sr',
          scriptCode: 'Cyrl',
          countryCode: 'RS',
        ),
        'Igraj',
      );
      await expectPlay(tester, const Locale('pt', 'BR'), 'Jogar');
      await expectPlay(tester, const Locale('de', 'AT'), 'Spielen');
      await expectPlay(tester, const Locale('ja'), 'Play');
      await expectPlay(
        tester,
        const Locale('de'),
        'Oyna',
        const SaveData(language: 'tr'),
      );
    });
  });

  testWidgets('the player picks a language in Settings', (tester) async {
    final levels = (await tester.runAsync(
      () => LevelRepository.load(rootBundle),
    ))!;
    final store = MemorySaveStore();
    await tester.pumpWidget(
      GluggleApp(
        state: AppState(
          levels: levels,
          store: store,
          save: const SaveData(level: 9),
          haptics: HapticsService(enabled: false),
        ),
      ),
    );
    await _run(tester, 200);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await _run(tester, 500);
    expect(find.text('Automatic'), findsOneWidget);
    await tester.tap(find.text('Language'));
    await _run(tester, 500);
    await tester.ensureVisible(find.text('Srpski'));
    await tester.pump();
    await tester.tap(find.text('Srpski'));
    await _run(tester, 500);
    expect(find.text('Podešavanja'), findsOneWidget);
    expect(store.data.language, 'sr');
    expect(SaveData.fromJson(store.data.toJson()).language, 'sr');
    await tester.tap(find.bySemanticsLabel('Početna'));
    await _run(tester, 500);
    expect(find.text('Nivo 9'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  // The second phone is common, and set to the largest system text.
  for (final (language, size, textScale) in [
    for (final language in GameLanguage.values) ...[
      (language, const Size(320, 568), 1.0),
      (language, const Size(360, 640), 2.0),
    ],
  ]) {
    final name = '${language.nativeName} at ${size.width.round()} px';
    testWidgets('$name with text x$textScale fits', (tester) async {
      await tester.runAsync(_loadFonts);
      final levels = (await tester.runAsync(
        () => LevelRepository.load(rootBundle),
      ))!;
      final l10n = lookupAppLocalizations(language.locale);
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final boundary = GlobalKey();
      Future<AppState> start(SaveData save) async {
        await tester.pumpWidget(const SizedBox());
        final state = AppState(
          levels: levels,
          store: MemorySaveStore(),
          save: save.copyWith(language: language.code),
          haptics: HapticsService(enabled: false),
          ads: FakeAds()..privacyOptions = true,
          billing: FakeStore(),
          reminders: FakeReminders(),
        );
        await state.store.start();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: GluggleApp(state: state),
          ),
        );
        await _run(tester, 200);
        return state;
      }

      final problems = <String>{};
      var count = 0;
      Future<void> check(String screen) async {
        await _run(tester, 500);
        if (tester.takeException() case final error?) {
          problems.add('$screen: ${'$error'.split('\n').first}');
        }
        for (final paragraph in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          final text = paragraph.text.toPlainText();
          if (paragraph.didExceedMaxLines) {
            problems.add('$screen: "$text" is cut off');
          }
          final longestWord = paragraph.getMinIntrinsicWidth(double.infinity);
          if (longestWord > paragraph.size.width + 0.5) {
            problems.add('$screen: "$text" breaks inside a word');
          }
        }
        if (_shots case final folder?) {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await render.toImage();
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File(
                '$folder/${size.width.round()}/'
                '${language.code}-${count++}-$screen.png',
              )
              ..createSync(recursive: true)
              ..writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
      }

      Future<void> tap(Finder finder) async {
        if (finder.hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(finder);
        }
        await tester.pump();
        await tester.tap(finder);
        await _run(tester, 500);
      }

      await start(const SaveData());
      await tap(find.text(l10n.play));
      await check('tutorial');

      await start(
        const SaveData(level: 505, coins: 0, boosters: {}, dailyStreak: 3),
      );
      await check('home');
      await tap(find.bySemanticsLabel(l10n.settings));
      await check('settings');
      await tap(find.text(l10n.language));
      await check('languages');
      await tap(find.text(l10n.close));
      await tap(find.bySemanticsLabel(l10n.home));

      await tap(find.text(l10n.shop));
      await check('shop');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
      await check('shop2');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await check('shop3');
      await tap(find.bySemanticsLabel(l10n.home));

      await tap(find.text(l10n.dailyChallenge));
      await check('daily');
      await tap(find.text(l10n.close));
      await tap(find.bySemanticsLabel(l10n.noAds));
      await check('offer');
      await tap(find.text(l10n.notNow));

      await tap(find.text(l10n.play));
      for (final booster in const [Booster.tube, Booster.hint]) {
        await tap(find.text(l10n.booster(booster)));
        await check('booster-${booster.name}');
        await tap(find.text(l10n.close));
      }

      // Play into a dead end.
      final stuck = tester
          .widget<BoardView>(find.byType(BoardView).last)
          .controller;
      final random = Random(1);
      for (var i = 0; find.text(l10n.stuckTitle).evaluate().isEmpty; i++) {
        expect(i, lessThan(400));
        final moves = stuck.board.usefulMoves.toList();
        if (moves.isNotEmpty) {
          final Move(:from, :to) = moves[random.nextInt(moves.length)];
          stuck
            ..tapTube(from)
            ..tapTube(to);
        }
        await _run(tester, 1200);
      }
      await check('stuck');

      for (final (level, tip) in [
        (4, l10n.tipUndo),
        (5, l10n.tipHard),
        (6, l10n.tipHint),
        (7, l10n.tipTube),
      ]) {
        await start(SaveData(level: level, coins: 123456, dailyStreak: 1));
        await tap(find.text(l10n.play));
        expect(find.text(tip), findsOneWidget);
        await check('tip$level');
      }

      // Win level 7, with the double button and the first-win bonus.
      final controller = tester
          .widget<BoardView>(find.byType(BoardView).last)
          .controller;
      for (final Move(:from, :to)
          in const Solver().solve(controller.board).moves) {
        controller
          ..tapTube(from)
          ..tapTube(to);
      }
      for (var i = 0; find.text(l10n.next).evaluate().isEmpty; i++) {
        expect(i, lessThan(1500));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await check('win');
      expect(problems, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
