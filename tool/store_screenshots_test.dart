// Draws the Google Play screenshots from the real game, in every language.
//
//   flutter test tool/store_screenshots_test.dart
//
// Writes 1080x1920 pictures to build/store/<Play language>/. The captions come
// from store/listing/<Play language>/captions.txt, one line per picture.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gluggle/app.dart';
import 'package:gluggle/data/level_repository.dart';
import 'package:gluggle/data/save_data.dart';
import 'package:gluggle/data/save_store.dart';
import 'package:gluggle/game/move.dart';
import 'package:gluggle/game/solver.dart';
import 'package:gluggle/services/haptics_service.dart';
import 'package:gluggle/state/app_state.dart';
import 'package:gluggle/ui/board/board_view.dart';
import 'package:gluggle/ui/board/game_controller.dart';
import 'package:gluggle/ui/l10n.dart';

const Size _picture = Size(1080, 1920);
const Size _phone = Size(390, 690);
const double _scale = 2.2;
const Rect _screen = Rect.fromLTWH(111, 350, 390 * _scale, 690 * _scale);

/// Folder in store/listing for each language of the game.
const Map<GameLanguage, String> _folders = {
  GameLanguage.english: 'en-US',
  GameLanguage.german: 'de-DE',
  GameLanguage.spanish: 'es-ES',
  GameLanguage.french: 'fr-FR',
  GameLanguage.indonesian: 'id',
  GameLanguage.italian: 'it-IT',
  GameLanguage.portuguese: 'pt-BR',
  GameLanguage.serbian: 'sr',
  GameLanguage.turkish: 'tr-TR',
};

/// Top and bottom color behind each picture.
const List<(Color, Color)> _backgrounds = [
  (Color(0xFF7A5CFF), Color(0xFF3B2BD6)),
  (Color(0xFFFF7DA2), Color(0xFFD03A67)),
  (Color(0xFF3FC5F0), Color(0xFF1B6FD0)),
  (Color(0xFFFFB02E), Color(0xFFE8703A)),
  (Color(0xFF4A2F9E), Color(0xFF15112F)),
  (Color(0xFF2CCB95), Color(0xFF0B8080)),
  (Color(0xFFB06BFF), Color(0xFF6A2FD0)),
];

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

/// Puts the screen of the game on a colored background with a caption.
Future<ui.Image> _compose(ui.Image screen, String caption, int index) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final (top, bottom) = _backgrounds[index];
  canvas.drawRect(
    Offset.zero & _picture,
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 1920), [
        top,
        bottom,
      ]),
  );
  final bubble = Paint()..color = const Color(0x1FFFFFFF);
  canvas
    ..drawCircle(const Offset(80, 300), 190, bubble)
    ..drawCircle(const Offset(1010, 90), 140, bubble);

  TextPainter text(double size, [double width = 960]) => TextPainter(
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
    text: TextSpan(
      text: caption,
      style: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFFFFFFF),
      ),
    ),
  )..layout(maxWidth: width);
  int lines(TextPainter painter) => painter.computeLineMetrics().length;

  // One line if it stays readable, otherwise two lines of similar length.
  var painter = text(92);
  for (var size = 92.0; size > 74 && lines(painter) > 1; size -= 2) {
    painter = text(size);
  }
  if (lines(painter) > 1) {
    painter = text(92);
    for (var width = 960.0; width > 300; width -= 20) {
      final narrower = text(92, width);
      if (lines(narrower) > 2 || narrower.minIntrinsicWidth > width) break;
      painter = narrower;
    }
  }
  painter.paint(
    canvas,
    Offset((1080 - painter.width) / 2, 178 - painter.height / 2),
  );

  final frame = RRect.fromRectAndRadius(
    _screen.inflate(16),
    const Radius.circular(76),
  );
  canvas
    ..drawRRect(
      frame.shift(const Offset(0, 14)),
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    )
    ..drawRRect(frame, Paint()..color = const Color(0xFFFFFFFF))
    ..clipRRect(RRect.fromRectAndRadius(_screen, const Radius.circular(60)))
    ..drawImage(
      screen,
      _screen.topLeft,
      Paint()..filterQuality = FilterQuality.high,
    );
  return recorder.endRecording().toImage(
    _picture.width.round(),
    _picture.height.round(),
  );
}

void main() {
  for (final MapEntry(key: language, value: folder) in _folders.entries) {
    testWidgets(folder, (tester) async {
      debugDisableShadows = false;
      await tester.runAsync(_loadFonts);
      final levels = (await tester.runAsync(
        () => LevelRepository.load(rootBundle),
      ))!;
      final l10n = lookupAppLocalizations(language.locale);
      final captions = File('store/listing/$folder/captions.txt')
          .readAsLinesSync();
      expect(captions, hasLength(_backgrounds.length));
      tester.view
        ..physicalSize = _phone
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 10);
      addTearDown(tester.view.reset);

      Future<void> run(int milliseconds) async {
        for (var t = 0; t < milliseconds; t += 16) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      final boundary = GlobalKey();
      Future<void> open(SaveData save) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: GluggleApp(
              state: AppState(
                levels: levels,
                store: MemorySaveStore(),
                save: save.copyWith(language: language.code),
                haptics: HapticsService(enabled: false),
              ),
            ),
          ),
        );
        await run(300);
      }

      GameController controller() =>
          tester.widget<BoardView>(find.byType(BoardView).last).controller;

      /// Opens the level of [save] and plays [part] of its solution.
      Future<List<Move>> play(SaveData save, double part) async {
        await open(save);
        await tester.tap(find.text(l10n.play));
        await run(600);
        final moves = const Solver().solve(controller().board).moves;
        final count = (moves.length * part).round();
        for (final Move(:from, :to) in moves.take(count)) {
          controller()
            ..tapTube(from)
            ..tapTube(to);
          await run(1300);
        }
        return moves.skip(count).toList();
      }

      Future<void> shoot(int index) async {
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final screen = await render.toImage(pixelRatio: _scale);
          final image = await _compose(screen, captions[index], index);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('build/store/$folder/${index + 1}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      }

      const tips = {'undo', 'hard', 'hint', 'tube', 'hidden'};

      final rest = await play(
        const SaveData(level: 38, coins: 1240, seenTips: tips),
        0.3,
      );
      // Show a big pour of a bright color, not of gray, brown or navy.
      const dull = {9, 11, 13};
      for (final Move(:from, :to) in rest) {
        final board = controller().board;
        final isPretty =
            board.pourAmount(from, to) > 1 &&
            !dull.contains(board[from].units.last);
        controller()
          ..tapTube(from)
          ..tapTube(to);
        await run(isPretty ? 300 : 1300);
        if (isPretty) break;
      }
      await shoot(0);

      await play(const SaveData(level: 8, coins: 1310, seenTips: tips), 1);
      for (var i = 0; find.text(l10n.next).evaluate().isEmpty; i++) {
        expect(i, lessThan(600));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await run(1100);
      await shoot(1);

      await play(const SaveData(level: 405, coins: 5230, seenTips: tips), 0.12);
      await shoot(2);

      final yesterday = DateTime.now().toUtc().subtract(
        const Duration(days: 1),
      );
      await open(
        SaveData(
          level: 64,
          coins: 2150,
          dailyStreak: 4,
          lastDaily: yesterday.toIso8601String().substring(0, 10),
        ),
      );
      await tester.tap(find.text(l10n.dailyChallenge));
      await run(600);
      await shoot(3);

      await play(
        const SaveData(
          level: 72,
          coins: 860,
          owned: {'tube_neon', 'bg_night'},
          tubeStyle: 'tube_neon',
          backdrop: 'bg_night',
          seenTips: tips,
        ),
        0.4,
      );
      await shoot(4);

      await play(
        const SaveData(
          level: 96,
          coins: 1725,
          colorblind: true,
          owned: {'bg_mint'},
          backdrop: 'bg_mint',
          seenTips: tips,
        ),
        0.3,
      );
      await shoot(5);

      await play(
        const SaveData(
          level: 121,
          coins: 980,
          owned: {'bg_lavender', 'tube_candy'},
          backdrop: 'bg_lavender',
          tubeStyle: 'tube_candy',
          seenTips: tips,
        ),
        0.25,
      );
      await tester.tap(find.text(l10n.hint));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await run(500);
      expect(controller().hint, isNotNull);
      await shoot(6);

      await tester.pumpWidget(const SizedBox());
      debugDisableShadows = true;
    });
  }
}
