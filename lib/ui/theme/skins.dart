import 'package:material_ui/material_ui.dart';

import '../../store/products.dart';
import 'palette.dart';

/// Something the shop sells for coins, or as part of a [product].
sealed class Skin {
  const Skin({
    required this.id,
    required this.name,
    required this.price,
    this.product,
  });

  /// Stored in the save. Never rename.
  final String id;
  final String name;

  /// Coins. Zero means everyone owns it.
  final int price;

  /// Real-money product that contains this. Coins cannot buy it then.
  final StoreProduct? product;
}

/// How tubes are drawn. The proportions stay the same for every style, so the
/// board layout and the pour animation do not depend on it.
class TubeStyle extends Skin {
  const TubeStyle({
    required super.id,
    required super.name,
    required super.price,
    super.product,
    this.cornerFactor = 0.48,
    this.edge = AppColors.glassEdge,
    this.rim = const Color(0xF2FFFFFF),
    this.glass = const Color(0x80FFFFFF),
    this.glassOnDark = const Color(0x99000000),
    this.cork = AppColors.cork,
    this.hasTicks = false,
  });

  /// Bottom corner radius, relative to the tube width.
  final double cornerFactor;
  final Color edge;
  final Color rim;
  final Color glass;

  /// Glass for dark backdrops. Pale glass turns gray there and hides the gray
  /// liquid.
  final Color glassOnDark;
  final Color cork;

  /// Measuring marks on the glass.
  final bool hasTicks;

  /// This style with the glass that suits [backdrop].
  TubeStyle on(Backdrop backdrop) => backdrop.isDark
      ? TubeStyle(
          id: id,
          name: name,
          price: price,
          product: product,
          cornerFactor: cornerFactor,
          edge: edge,
          rim: rim,
          glass: glassOnDark,
          glassOnDark: glassOnDark,
          cork: cork,
          hasTicks: hasTicks,
        )
      : this;

  static const List<TubeStyle> all = [
    TubeStyle(id: 'tube_classic', name: 'Classic', price: 0),
    TubeStyle(
      id: 'tube_beaker',
      name: 'Lab',
      price: 250,
      cornerFactor: 0.14,
      edge: Color(0xFF5D77A6),
      hasTicks: true,
      cork: Color(0xFF4A5C86),
    ),
    TubeStyle(
      id: 'tube_candy',
      name: 'Candy',
      price: 400,
      cornerFactor: 0.38,
      edge: Color(0xFFFF7DB4),
      rim: Color(0xFFFFE2EF),
      cork: Color(0xFFFF9CC7),
    ),
    TubeStyle(
      id: 'tube_gold',
      name: 'Royal',
      price: 700,
      edge: Color(0xFFD99A1C),
      rim: Color(0xFFFFE08A),
      glass: Color(0x80FFF7DF),
      cork: Color(0xFF8E2C3E),
    ),
    TubeStyle(
      id: 'tube_neon',
      name: 'Neon',
      price: 1000,
      cornerFactor: 0.3,
      edge: Color(0xFF19D3F3),
      rim: Color(0xFF1B2352),
      glass: Color(0xE60B0E1A),
      glassOnDark: Color(0xE60B0E1A),
      cork: Color(0xFFFF3EA5),
    ),
    TubeStyle(
      id: 'tube_aurora',
      name: 'Aurora',
      price: 0,
      product: StoreProduct.noAdsBundle,
      cornerFactor: 0.42,
      edge: Color(0xFF5FE3B4),
      rim: Color(0xFFC9B8FF),
      cork: Color(0xFFB06BFF),
    ),
  ];

  static TubeStyle byId(String id) =>
      all.firstWhere((style) => style.id == id, orElse: () => all.first);
}

/// Screen background and the text colors that are readable on it.
class Backdrop extends Skin {
  const Backdrop({
    required super.id,
    required super.name,
    required super.price,
    super.product,
    required this.top,
    required this.bottom,
    this.isDark = false,
  });

  final Color top;
  final Color bottom;
  final bool isDark;

  Color get ink => isDark ? Colors.white : AppColors.ink;
  Color get inkSoft => isDark ? const Color(0xFFC4CEF2) : AppColors.inkSoft;
  Color get bubble =>
      isDark ? const Color(0x12FFFFFF) : const Color(0x4DFFFFFF);

  static const List<Backdrop> all = [
    Backdrop(
      id: 'bg_sky',
      name: 'Sky',
      price: 0,
      top: AppColors.skyTop,
      bottom: AppColors.skyBottom,
    ),
    Backdrop(
      id: 'bg_peach',
      name: 'Peach',
      price: 150,
      top: Color(0xFFFFF5EA),
      bottom: Color(0xFFFFCDB2),
    ),
    Backdrop(
      id: 'bg_mint',
      name: 'Mint',
      price: 250,
      top: Color(0xFFF0FFF8),
      bottom: Color(0xFFB4EAD2),
    ),
    Backdrop(
      id: 'bg_lavender',
      name: 'Lavender',
      price: 350,
      top: Color(0xFFFAF5FF),
      bottom: Color(0xFFD6C6FF),
    ),
    Backdrop(
      id: 'bg_ocean',
      name: 'Deep sea',
      price: 600,
      top: Color(0xFF1D5C86),
      bottom: Color(0xFF0A2540),
      isDark: true,
    ),
    Backdrop(
      id: 'bg_night',
      name: 'Night',
      price: 800,
      top: Color(0xFF3A2F6B),
      bottom: Color(0xFF15112F),
      isDark: true,
    ),
    Backdrop(
      id: 'bg_aurora',
      name: 'Aurora',
      price: 0,
      product: StoreProduct.noAdsBundle,
      top: Color(0xFF12776F),
      bottom: Color(0xFF3B1B66),
      isDark: true,
    ),
  ];

  static Backdrop byId(String id) =>
      all.firstWhere((backdrop) => backdrop.id == id, orElse: () => all.first);
}
