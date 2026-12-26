import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/model/cart_item.dart';
import 'package:cafe_app/model/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CartItem computes unitPrice and totalPrice with size and add-ons', () {
    final drink = MockDrinks.items.first; // $3.75
    final item = CartItem(
      id: CartItem.buildKey(
        drinkId: drink.id,
        size: 'L',
        sugarLevel: '50%',
        iceLevel: 'Less Ice',
        addOns: const ['Oat Milk', 'Extra Espresso Shot'],
      ),
      drink: drink,
      size: 'L', // +$1.00
      sugarLevel: '50%',
      iceLevel: 'Less Ice',
      addOns: const ['Oat Milk', 'Extra Espresso Shot'], // +$0.50 + $0.75
      quantity: 2,
    );

    expect(item.unitPrice, closeTo(6.00, 0.001));
    expect(item.totalPrice, closeTo(12.00, 0.001));

    final restored = CartItem.fromJson(item.toJson());
    expect(restored.id, item.id);
    expect(restored.quantity, 2);
    expect(restored.addOns, item.addOns);
  });

  test('UserProfile empty state defaults to FRIEND firstName', () {
    expect(UserProfile.empty.name, isEmpty);
    expect(UserProfile.empty.email, isEmpty);
    expect(UserProfile.empty.firstName, 'FRIEND');
  });
}
