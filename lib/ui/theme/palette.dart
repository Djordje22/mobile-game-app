import 'package:material_ui/material_ui.dart';

/// UI colors. The board sits on a light sky gradient so that the liquids are
/// the most saturated thing on screen.
abstract final class AppColors {
  static const Color ink = Color(0xFF27315E);
  static const Color inkSoft = Color(0xFF6673A6);
  static const Color skyTop = Color(0xFFF3F7FF);
  static const Color skyBottom = Color(0xFFC3D6FF);
  static const Color panel = Color(0xFFFFFFFF);
  static const Color glassEdge = Color(0xFF8FA5DC);
  static const Color primary = Color(0xFF5B4BFF);
  static const Color primaryDark = Color(0xFF3F30CF);
  static const Color accent = Color(0xFFFF5C8A);
  static const Color accentDark = Color(0xFFD03A67);
  static const Color gold = Color(0xFFFFC02E);
  static const Color goldDark = Color(0xFFDE9400);
  static const Color mint = Color(0xFF1FC98B);
  static const Color mintDark = Color(0xFF129A69);
  static const Color cork = Color(0xFFE2A766);
  static const Color hidden = Color(0xFF5E6A94);
}

/// One liquid: its color and the symbol used in colorblind mode.
class Liquid {
  const Liquid(this.color, this.symbol);

  final Color color;
  final IconData symbol;
}

/// Liquids by color id. Id 0 is unused by the game logic.
const List<Liquid> liquids = [
  Liquid(AppColors.hidden, Icons.question_mark_rounded),
  Liquid(Color(0xFFEF3340), Icons.favorite_rounded),
  Liquid(Color(0xFF2563EB), Icons.water_drop_rounded),
  Liquid(Color(0xFF22A447), Icons.spa_rounded),
  Liquid(Color(0xFFFFD60A), Icons.star_rounded),
  Liquid(Color(0xFF8B2FE0), Icons.diamond),
  Liquid(Color(0xFFFF8412), Icons.change_history_rounded),
  Liquid(Color(0xFF2FD4F2), Icons.cloud_rounded),
  Liquid(Color(0xFFFF85C8), Icons.circle),
  Liquid(Color(0xFF8A5529), Icons.pets_rounded),
  Liquid(Color(0xFFA9E51C), Icons.bolt_rounded),
  Liquid(Color(0xFF1B2A78), Icons.anchor_rounded),
  Liquid(Color(0xFF0B8080), Icons.hexagon_rounded),
  Liquid(Color(0xFF98A2B8), Icons.square_rounded),
  Liquid(Color(0xFFC01277), Icons.music_note_rounded),
];

ThemeData buildTheme() {
  final base = ThemeData(
    fontFamily: 'Fredoka',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.panel,
    ),
    scaffoldBackgroundColor: AppColors.skyTop,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
