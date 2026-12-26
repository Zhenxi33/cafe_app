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
    );
    items = service.addItem(
      items,
      drink: drink,
      size: 'M',
      sugarLevel: '50%',
      iceLevel: 'Normal',
      quantity: 2,
    );

    expect(items, hasLength(1));
    expect(items.first.quantity, 3);
    expect(service.itemCount(items), 3);
  });

  test('increment, decrement to removal, and subtotal work accurately', () {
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
    expect(service.subtotal(items), closeTo(7.50, 0.001));

    items = service.decrementQuantity(items, id);
    expect(items.first.quantity, 1);

    items = service.decrementQuantity(items, id);
    expect(items, isEmpty);
  });
}
