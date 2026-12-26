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
      imageUrl:
          'https://images.unsplash.com/photo-1577968897966-3d4325b36b61?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
          'https://images.unsplash.com/photo-1485808191679-5f86510681a2?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/caramel_macchiato.jpg',
      isFeatured: false,
    ),
    Drink(
      id: 'esp_03',
      name: 'Classic Cappuccino',
      category: 'ESPRESSO',
      price: 3.50,
      description:
          'Balanced one-third espresso, one-third hot milk, and one-third thick cocoa-dusted milk foam.',
      imageUrl:
          'https://images.unsplash.com/photo-1534778101976-62847782c213?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/cappuccino_latte.jpg',
      isFeatured: false,
    ),
    Drink(
      id: 'cb_01',
      name: 'Iced Cold Brew',
      category: 'COLD BREW',
      price: 3.95,
      description:
          'Slow-steeped for 18 hours in cold filtered water for a bold, chocolatey finish with ultra-low acidity.',
      imageUrl:
          'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
          'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/orange_espresso_tonic.jpg',
      isFeatured: false,
    ),
    Drink(
      id: 'mat_01',
      name: 'Ceremonial Uji Matcha',
      category: 'MATCHA',
      price: 4.75,
      description:
          'Stone-ground first-harvest Kyoto matcha hand-whisked to a jade froth and poured over silky milk.',
      imageUrl:
          'https://images.unsplash.com/photo-1515823064-d6e0c04616a7?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
          'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/strawberry_matcha.jpg',
      badge: 'NEW',
      isFeatured: false,
    ),
    Drink(
      id: 'bak_01',
      name: 'Almond Croissant',
      category: 'BAKERY',
      price: 3.60,
      description:
          'Flaky French butter croissant twice-baked with toasted almond frangipane and powdered sugar.',
      imageUrl:
          'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/chocolate_croissant.jpg',
      badge: 'NEW',
      isFeatured: false,
    ),
  ];

  static Drink? findById(String id) {
    for (final drink in items) {
      if (drink.id == id) return drink;
    }
    return null;
  }
}
