import '../model/drink.dart';

class MockDrinks {
  MockDrinks._();

  static const List<String> categories = [
    'ALL',
    'ESPRESSO',
    'COLD BREW',
    'MATCHA',
    'BAKERY',
  ];

  static const List<Drink> items = [
    Drink(
      id: 'esp_01',
      name: 'Double Shot Flat White',
      category: 'ESPRESSO',
      price: 3.75,
      description:
          'Velvety steamed micro-foam poured over a rich double ristretto of our house-roasted single-origin beans.',
      assetPath: 'assets/images/hot_espresso.jpg',
      badge: 'BEST SELLER',
      isFeatured: true,
    ),
    Drink(
      id: 'esp_02',
      name: 'Caramel Macchiato',
      category: 'ESPRESSO',
      price: 4.25,
      description:
          'Freshly pulled espresso layered with creamy steamed milk, Madagascar vanilla, and buttery house caramel.',
      assetPath: 'assets/images/caramel_macchiato.jpg',
    ),
    Drink(
      id: 'esp_03',
      name: 'Classic Cappuccino',
      category: 'ESPRESSO',
      price: 3.50,
      description:
          'Balanced one-third espresso, one-third hot milk, and one-third thick cocoa-dusted milk foam.',
      assetPath: 'assets/images/cappuccino_latte.jpg',
    ),
    Drink(
      id: 'cb_01',
      name: 'Iced Cold Brew',
      category: 'COLD BREW',
      price: 3.95,
      description:
          'Slow-steeped for 18 hours in cold filtered water for a bold, chocolatey finish with ultra-low acidity.',
      assetPath: 'assets/images/iced_cold_brew.jpg',
      badge: 'BEST SELLER',
      isFeatured: true,
    ),
    Drink(
      id: 'cb_02',
      name: 'Iced Vanilla Latte',
      category: 'COLD BREW',
      price: 4.40,
      description:
          'Chilled double espresso shaken with cold milk, real vanilla bean syrup, and crystal-clear ice.',
      assetPath: 'assets/images/iced_vanilla_latte.jpg',
      badge: 'NEW',
      isFeatured: true,
    ),
    Drink(
      id: 'cb_03',
      name: 'Orange Espresso Tonic',
      category: 'COLD BREW',
      price: 4.65,
      description:
          'Bright espresso floated over crisp botanical tonic water and fresh-pressed Valencia orange zest.',
      assetPath: 'assets/images/orange_espresso_tonic.jpg',
    ),
    Drink(
      id: 'mat_01',
      name: 'Ceremonial Uji Matcha',
      category: 'MATCHA',
      price: 4.75,
      description:
          'Stone-ground first-harvest Kyoto matcha hand-whisked to a jade froth and poured over silky milk.',
      assetPath: 'assets/images/iced_matcha_latte.jpg',
      badge: 'BEST SELLER',
      isFeatured: true,
    ),
    Drink(
      id: 'mat_02',
      name: 'Strawberry Matcha Cloud',
      category: 'MATCHA',
      price: 5.10,
      description:
          'House-made strawberry compote layered with chilled milk and topped with vibrant whisked matcha.',
      assetPath: 'assets/images/strawberry_matcha.jpg',
      badge: 'NEW',
    ),
    Drink(
      id: 'bak_01',
      name: 'Almond Croissant',
      category: 'BAKERY',
      price: 3.60,
      description:
          'Flaky French butter croissant twice-baked with toasted almond frangipane and powdered sugar.',
      assetPath: 'assets/images/almond_croissant.jpg',
      badge: 'BEST SELLER',
      isFeatured: true,
    ),
    Drink(
      id: 'bak_02',
      name: 'Dark Chocolate Kouign-Amann',
      category: 'BAKERY',
      price: 3.90,
      description:
          'Caramelized laminated pastry filled with molten 70% dark chocolate ganache and flaky sea salt.',
      assetPath: 'assets/images/chocolate_croissant.jpg',
      badge: 'NEW',
    ),
  ];

  static Drink? findById(String id) {
    for (final drink in items) {
      if (drink.id == id) return drink;
    }
    return null;
  }
}
