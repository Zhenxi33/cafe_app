import '../model/cart_item.dart';
import '../model/order.dart';

class OrderService {
  CafeOrder createOrder({
    required int orderNumber,
    required List<CartItem> items,
    required String paymentMethod,
    DateTime? createdAt,
  }) {
    if (items.isEmpty) {
      throw ArgumentError('Cannot create an order with an empty cart.');
    }

    final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);

    return CafeOrder(
      id: '#$orderNumber',
      items: List<CartItem>.from(items),
      subtotal: subtotal,
      paymentMethod: paymentMethod,
      status: OrderStatus.placed,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  OrderStatus? nextSimulatedStatus(OrderStatus current) {
    switch (current) {
      case OrderStatus.placed:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.ready;
      case OrderStatus.ready:
      case OrderStatus.completed:
        return null;
    }
  }

  CafeOrder updateStatus(CafeOrder order, OrderStatus newStatus) {
    return order.copyWith(status: newStatus);
  }

  CafeOrder markAsReceived(CafeOrder order) {
    return order.copyWith(status: OrderStatus.completed);
  }
}
