import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/model/cart_item.dart';
import 'package:cafe_app/model/drink.dart';
import 'package:cafe_app/model/order.dart';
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
    expect(restored, item);
    expect(() => restored.addOns.add('Whipped Cream'), throwsUnsupportedError);
  });

  test('CartItem deduplicates add-ons and rejects invalid JSON payloads', () {
    final drink = MockDrinks.items.first;
    final item = CartItem(
      id: 'k1',
      drink: drink,
      size: 'S',
      sugarLevel: '0%',
      iceLevel: 'No Ice',
      addOns: const ['Caramel Drizzle', 'Caramel Drizzle'],
      quantity: 3,
    );

    expect(item.addOns, ['Caramel Drizzle']);
    expect(item.unitPrice, 4.20);
    expect(item.totalPrice, 12.60);

    final badQtyJson = item.toJson()..['quantity'] = 0;
    expect(() => CartItem.fromJson(badQtyJson), throwsFormatException);
  });

  test('Drink serializes cleanly and rejects negative or missing fields', () {
    final drink = MockDrinks.items.first;
    expect(Drink.fromJson(drink.toJson()), drink);

    final negativePrice = drink.toJson()..['price'] = -1.0;
    expect(() => Drink.fromJson(negativePrice), throwsFormatException);

    final emptyName = drink.toJson()..['name'] = ' ';
    expect(() => Drink.fromJson(emptyName), throwsFormatException);
  });

  test('CafeOrder validates status enum, immutability, and equality', () {
    final drink = MockDrinks.items.first;
    final item = CartItem(
      id: 'k1',
      drink: drink,
      size: 'M',
      sugarLevel: '50%',
      iceLevel: 'Normal',
    );
    final order = CafeOrder(
      id: '#1048',
      items: [item],
      subtotal: item.totalPrice,
      paymentMethod: 'Cash',
      status: OrderStatus.preparing,
      createdAt: DateTime(2026, 12, 26, 10, 30),
    );

    final restored = CafeOrder.fromJson(order.toJson());
    expect(restored, order);
    expect(restored.numericId, 1048);
    expect(() => restored.items.clear(), throwsUnsupportedError);

    final badStatus = order.toJson()..['status'] = 'unknown_state';
    expect(() => CafeOrder.fromJson(badStatus), throwsFormatException);

    final emptyItems = order.toJson()..['items'] = <dynamic>[];
    expect(() => CafeOrder.fromJson(emptyItems), throwsFormatException);
  });

  test('UserProfile empty state, password verification, and legacy JSON compatibility', () {
    expect(UserProfile.empty.name, isEmpty);
    expect(UserProfile.empty.email, isEmpty);
    expect(UserProfile.empty.hasRegisteredAccount, isFalse);
    expect(UserProfile.empty.firstName, 'FRIEND');
    expect(UserProfile.empty.displayFirstName, 'Friend');

    final hash = UserProfile.hashDemoPassword('secret123');
    expect(hash, isNotEmpty);
    expect(hash, isNot(contains('secret123')));

    final profile = UserProfile(
      name: 'Hem Eamsocheat',
      email: 'hem@cafeapp.app',
      sex: 'Male',
      phone: '012 345 678',
      passwordHash: hash,
    );
    expect(profile.displayFirstName, 'Hem');
    expect(profile.sex, 'Male');
    expect(profile.phone, '012 345 678');
    expect(profile.hasRegisteredAccount, isTrue);
    expect(
      profile.matchesCredentials(
        email: 'HEM@cafeapp.app',
        password: 'secret123',
      ),
      isTrue,
    );
    expect(
      profile.matchesCredentials(
        email: 'hem@cafeapp.app',
        password: 'wrong999',
      ),
      isFalse,
    );
    expect(
      profile.matchesCredentials(
        email: 'other@cafeapp.app',
        password: 'secret123',
      ),
      isFalse,
    );
    expect(UserProfile.fromJson(profile.toJson()), profile);

    // Legacy v1 JSON without passwordHash loads safely without granting login
    final legacy = UserProfile.fromJson({
      'name': 'Hem',
      'email': 'hem@cafeapp.app',
    });
    expect(legacy.hasRegisteredAccount, isFalse);
    expect(
      legacy.matchesCredentials(
        email: 'hem@cafeapp.app',
        password: 'secret123',
      ),
      isFalse,
    );

    expect(
      () => UserProfile.fromJson({'name': 123, 'email': 'a@b.com'}),
      throwsFormatException,
    );
    expect(
      () => UserProfile.fromJson({
        'name': 'Hem',
        'email': 'a@b.com',
        'passwordHash': 42,
      }),
      throwsFormatException,
    );
  });
}
