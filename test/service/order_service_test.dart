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

  test('createOrder builds a pickup order with matching total and rejects invalid inputs', () {
    expect(
      () => orderService.createOrder(
        orderNumber: 1048,
        items: const <CartItem>[],
        paymentMethod: 'Cash',
      ),
      throwsArgumentError,
    );
    expect(
      () => orderService.createOrder(
        orderNumber: 0,
        items: sampleItems,
        paymentMethod: 'Cash',
      ),
      throwsArgumentError,
    );
    expect(
      () => orderService.createOrder(
        orderNumber: 1048,
        items: sampleItems,
        paymentMethod: '   ',
      ),
      throwsArgumentError,
    );

    final order = orderService.createOrder(
      orderNumber: 1048,
      items: sampleItems,
      paymentMethod: 'Cash',
    );

    expect(order.id, '#1048');
    expect(order.total, cartService.subtotal(sampleItems));
    expect(order.paymentMethod, 'Cash');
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

    // markAsReceived is idempotent for already completed orders
    expect(orderService.markAsReceived(completed), completed);
  });

  test('rejects invalid and backward order status transitions', () {
    final placed = orderService.createOrder(
      orderNumber: 1050,
      items: sampleItems,
      paymentMethod: 'Cash',
    );
    final preparing = orderService.updateStatus(placed, OrderStatus.preparing);
    final ready = orderService.updateStatus(preparing, OrderStatus.ready);
    final completed = orderService.markAsReceived(ready);

    // Cannot skip placed -> ready
    expect(
      () => orderService.updateStatus(placed, OrderStatus.ready),
      throwsStateError,
    );
    // Cannot move backward preparing -> placed or ready -> preparing
    expect(
      () => orderService.updateStatus(preparing, OrderStatus.placed),
      throwsStateError,
    );
    expect(
      () => orderService.updateStatus(ready, OrderStatus.preparing),
      throwsStateError,
    );
    // Cannot transition out of completed to any status
    for (final status in OrderStatus.values) {
      expect(
        () => orderService.updateStatus(completed, status),
        throwsStateError,
      );
    }
  });
}
