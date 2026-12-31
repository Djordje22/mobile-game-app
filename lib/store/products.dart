/// Everything sold for real money.
///
/// The IDs must match Play Console and can never change or be reused. Google
/// Play decides the real price; [suggestedPrice] is what to enter there, and
/// what preview builds show.
enum StoreProduct {
  noAds('remove_ads', r'$2.99'),
  noAdsBundle('no_ads_bundle', r'$4.99', coins: 1000),
  coinsSmall('coins_small', r'$0.99', coins: 500),
  coinsMedium('coins_medium', r'$2.99', coins: 1800, bonus: 20),
  coinsLarge('coins_large', r'$4.99', coins: 3500, bonus: 40),
  coinsHuge('coins_huge', r'$9.99', coins: 8000, bonus: 60),
  coinsMega('coins_mega', r'$19.99', coins: 18000, bonus: 80);

  const StoreProduct(
    this.id,
    this.suggestedPrice, {
    this.coins = 0,
    this.bonus = 0,
  });

  final String id;
  final String suggestedPrice;

  /// Coins paid out once per purchase.
  final int coins;

  /// Extra coins in percent, compared to buying small packs.
  final int bonus;

  /// Consumables can be bought again. The others are owned forever.
  bool get isConsumable => switch (this) {
    noAds || noAdsBundle => false,
    _ => true,
  };

  static const List<StoreProduct> coinPacks = [
    coinsSmall,
    coinsMedium,
    coinsLarge,
    coinsHuge,
    coinsMega,
  ];

  static StoreProduct? byId(String id) {
    for (final product in values) {
      if (product.id == id) return product;
    }
    return null;
  }
}
