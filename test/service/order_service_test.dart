import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/model/cart_item.dart';
import 'package:cafe_app/model/order.dart';
import 'package:cafe_app/service/cart_service.dart';
import 'package:cafe_app/service/order_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CartService cartService;
  late OrderService orderService;
  late List<CartItem> sampleItems;

  setUp(() {
    cartService = CartService();
    orderService = OrderService();
    sampleItems = cartService.addItem(
      const <CartItem>[],
      drink: MockDrinks.items.first,
      size: 'M',
      sugarLevel: '50%',
      iceLevel: 'Normal',
    );
  });

  test('createOrder builds a pickup order with matching total and rejects empty cart', () {
    expect(
      () => orderService.createOrder(
        orderNumber: 1048,
        items: const <CartItem>[],
        paymentMethod: 'ABA Pay',
      ),
      throwsArgumentError,
    );

    final order = orderService.createOrder(
      orderNumber: 1048,
      items: sampleItems,
      paymentMethod: 'ABA Pay',
    );

    expect(order.id, '#1048');
    expect(order.total, closeTo(order.subtotal, 0.001));
    expect(order.paymentMethod, 'ABA Pay');
  });

  test('status progresses Placed -> Preparing -> Ready -> Completed', () {
    final placed = orderService.createOrder(
      orderNumber: 1049,
      items: sampleItems,
      paymentMethod: 'Cash',
    );
    expect(placed.status, OrderStatus.placed);

    final next1 = orderService.nextSimulatedStatus(placed.status);
    expect(next1, OrderStatus.preparing);
    final preparing = orderService.updateStatus(placed, next1!);

    final next2 = orderService.nextSimulatedStatus(preparing.status);
    expect(next2, OrderStatus.ready);
    final ready = orderService.updateStatus(preparing, next2!);

    expect(orderService.nextSimulatedStatus(ready.status), isNull);

    final completed = orderService.markAsReceived(ready);
    expect(completed.status, OrderStatus.completed);
  });
}
