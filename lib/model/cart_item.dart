import 'drink.dart';

class DrinkAddOn {
  const DrinkAddOn({required this.name, required this.price});

  final String name;
  final double price;

  static const List<DrinkAddOn> available = [
    DrinkAddOn(name: 'Extra Espresso Shot', price: 0.75),
    DrinkAddOn(name: 'Oat Milk', price: 0.50),
    DrinkAddOn(name: 'Whipped Cream', price: 0.50),
    DrinkAddOn(name: 'Caramel Drizzle', price: 0.45),
  ];

  static double priceFor(String name) {
    for (final addOn in available) {
      if (addOn.name == name) return addOn.price;
    }
    return 0.0;
  }
}

class CartItem {
  const CartItem({
    required this.id,
    required this.drink,
    required this.size,
    required this.sugarLevel,
    required this.iceLevel,
    this.addOns = const [],
    this.quantity = 1,
  });

  final String id;
  final Drink drink;
  final String size;
  final String sugarLevel;
  final String iceLevel;
  final List<String> addOns;
  final int quantity;

  static double sizeExtra(String size) {
    switch (size) {
      case 'M':
        return 0.50;
      case 'L':
        return 1.00;
      case 'S':
      default:
        return 0.0;
    }
  }

  static String buildKey({
    required String drinkId,
    required String size,
    required String sugarLevel,
    required String iceLevel,
    required List<String> addOns,
  }) {
    final sortedAddOns = [...addOns]..sort();
    return '$drinkId|$size|$sugarLevel|$iceLevel|${sortedAddOns.join(",")}';
  }

  double get addOnsTotal =>
      addOns.fold(0.0, (sum, name) => sum + DrinkAddOn.priceFor(name));

  double get unitPrice => drink.price + sizeExtra(size) + addOnsTotal;

  double get totalPrice => unitPrice * quantity;

  String get customizationSummary {
    final parts = <String>[
      'Size $size',
      'Sugar $sugarLevel',
      if (iceLevel != 'N/A') iceLevel,
      if (addOns.isNotEmpty) '+ ${addOns.join(", ")}',
    ];
    return parts.join(' • ');
  }

  CartItem copyWith({
    String? id,
    Drink? drink,
    String? size,
    String? sugarLevel,
    String? iceLevel,
    List<String>? addOns,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      drink: drink ?? this.drink,
      size: size ?? this.size,
      sugarLevel: sugarLevel ?? this.sugarLevel,
      iceLevel: iceLevel ?? this.iceLevel,
      addOns: addOns ?? this.addOns,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'drink': drink.toJson(),
    'size': size,
    'sugarLevel': sugarLevel,
    'iceLevel': iceLevel,
    'addOns': addOns,
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    id: json['id'] as String,
    drink: Drink.fromJson(json['drink'] as Map<String, dynamic>),
    size: json['size'] as String,
    sugarLevel: json['sugarLevel'] as String,
    iceLevel: json['iceLevel'] as String,
    addOns: (json['addOns'] as List<dynamic>? ?? const [])
        .map((e) => e as String)
        .toList(),
    quantity: json['quantity'] as int? ?? 1,
  );
}
