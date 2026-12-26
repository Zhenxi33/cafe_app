import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/model/cart_item.dart';
import 'package:cafe_app/service/cart_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CartService service;

  setUp(() {
    service = CartService();
  });

  test('adding identical drink and customizations merges quantity', () {
    final drink = MockDrinks.items.first;
    var items = <CartItem>[];

    items = service.addItem(
      items,
      drink: drink,
      size: 'M',
      sugarLevel: '50%',
      iceLevel: 'Normal',
      addOns: const ['Oat Milk', 'Extra Espresso Shot'],
    );
    items = service.addItem(
      items,
      drink: drink,
      size: 'M',
      sugarLevel: '50%',
      iceLevel: 'Normal',
      addOns: const ['Extra Espresso Shot', 'Oat Milk'],
      quantity: 2,
    );

    expect(items, hasLength(1));
    expect(items.first.quantity, 3);
    expect(service.itemCount(items), 3);
  });

  test('different sizes or customizations create separate cart lines', () {
    final drink = MockDrinks.items.first;
    var items = service.addItem(
      const <CartItem>[],
      drink: drink,
      size: 'S',
      sugarLevel: '50%',
      iceLevel: 'Normal',
    );
    items = service.addItem(
      items,
      drink: drink,
      size: 'L',
      sugarLevel: '50%',
      iceLevel: 'Normal',
    );

    expect(items, hasLength(2));
    expect(service.itemCount(items), 2);
    expect(service.subtotal(items), 8.50);
  });

  test('increment, decrement to removal, removeItem, and subtotal work', () {
    final drink = MockDrinks.items.first; // $3.75
    var items = service.addItem(
      const <CartItem>[],
      drink: drink,
      size: 'S',
      sugarLevel: '25%',
      iceLevel: 'No Ice',
    );

    final id = items.first.id;
    items = service.incrementQuantity(items, id);
    expect(items.first.quantity, 2);
    expect(service.subtotal(items), 7.50);

    items = service.decrementQuantity(items, id);
    expect(items.first.quantity, 1);

    items = service.decrementQuantity(items, id);
    expect(items, isEmpty);

    // Removing or updating a nonexistent id returns safely without crashing
    expect(service.removeItem(items, 'missing'), isEmpty);
    expect(service.incrementQuantity(items, 'missing'), isEmpty);
  });

  test('rejects zero, negative, or above-limit quantities', () {
    final drink = MockDrinks.items.first;
    expect(
      () => service.addItem(
        const <CartItem>[],
        drink: drink,
        size: 'M',
        sugarLevel: '50%',
        iceLevel: 'Normal',
        quantity: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => service.addItem(
        const <CartItem>[],
        drink: drink,
        size: 'M',
        sugarLevel: '50%',
        iceLevel: 'Normal',
        quantity: -2,
      ),
      throwsArgumentError,
    );
    expect(
      () => service.addItem(
        const <CartItem>[],
        drink: drink,
        size: 'M',
        sugarLevel: '50%',
        iceLevel: 'Normal',
        quantity: CartService.maxItemQuantity + 1,
      ),
      throwsArgumentError,
    );
  });
}
