import 'package:flutter/foundation.dart';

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
  CartItem({
    required this.id,
    required this.drink,
    required this.size,
    required this.sugarLevel,
    required this.iceLevel,
    List<String> addOns = const [],
    this.quantity = 1,
  }) : assert(quantity > 0, 'CartItem quantity must be positive'),
       addOns = List<String>.unmodifiable(addOns.toSet().toList()..sort());

  final String id;
  final Drink drink;
  final String size;
  final String sugarLevel;
  final String iceLevel;
  final List<String> addOns;
  final int quantity;

  static double roundCurrency(double value) => (value * 100).round() / 100;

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
    final normalizedAddOns = addOns.toSet().toList()..sort();
    return '$drinkId|$size|$sugarLevel|$iceLevel|${normalizedAddOns.join(",")}';
  }

  double get addOnsTotal => roundCurrency(
    addOns.fold(0.0, (sum, name) => sum + DrinkAddOn.priceFor(name)),
  );

  double get unitPrice =>
      roundCurrency(drink.price + sizeExtra(size) + addOnsTotal);

  double get totalPrice => roundCurrency(unitPrice * quantity);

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

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final drinkJson = json['drink'];
    final size = json['size'];
    final sugarLevel = json['sugarLevel'];
    final iceLevel = json['iceLevel'];
    final rawAddOns = json['addOns'];
    final rawQuantity = json['quantity'];

    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('Invalid cart item id.');
    }
    if (drinkJson is! Map<String, dynamic>) {
      throw const FormatException('Invalid cart item drink payload.');
    }
    if (size is! String || size.trim().isEmpty) {
      throw const FormatException('Invalid cart item size.');
    }
    if (sugarLevel is! String) {
      throw const FormatException('Invalid cart item sugarLevel.');
    }
    if (iceLevel is! String) {
      throw const FormatException('Invalid cart item iceLevel.');
    }

    final parsedAddOns = <String>[];
    if (rawAddOns != null) {
      if (rawAddOns is! List<dynamic>) {
        throw const FormatException('Invalid cart item addOns.');
      }
      for (final entry in rawAddOns) {
        if (entry is! String) {
          throw const FormatException('Invalid add-on entry.');
        }
        parsedAddOns.add(entry);
      }
    }

    final quantity = rawQuantity ?? 1;
    if (quantity is! int || quantity <= 0) {
      throw const FormatException('Cart item quantity must be a positive int.');
    }

    return CartItem(
      id: id,
      drink: Drink.fromJson(drinkJson),
      size: size,
      sugarLevel: sugarLevel,
      iceLevel: iceLevel,
      addOns: parsedAddOns,
      quantity: quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          id == other.id &&
          drink == other.drink &&
          size == other.size &&
          sugarLevel == other.sugarLevel &&
          iceLevel == other.iceLevel &&
          listEquals(addOns, other.addOns) &&
          quantity == other.quantity;

  @override
  int get hashCode => Object.hash(
    id,
    drink,
    size,
    sugarLevel,
    iceLevel,
    Object.hashAll(addOns),
    quantity,
  );
}
