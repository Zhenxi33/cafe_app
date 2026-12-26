import '../model/cart_item.dart';
import '../model/order.dart';

class OrderService {
  CafeOrder createOrder({
    required int orderNumber,
    required List<CartItem> items,
    required String paymentMethod,
    DateTime? createdAt,
  }) {
    if (orderNumber <= 0) {
      throw ArgumentError.value(
        orderNumber,
        'orderNumber',
        'Order number must be positive.',
      );
    }
    if (items.isEmpty) {
      throw ArgumentError('Cannot create an order with an empty cart.');
    }
    final trimmedPayment = paymentMethod.trim();
    if (trimmedPayment.isEmpty) {
      throw ArgumentError('Payment method cannot be empty.');
    }

    for (final item in items) {
      if (item.quantity <= 0) {
        throw ArgumentError('Order contains an item with invalid quantity.');
      }
    }

    final subtotal = CartItem.roundCurrency(
      items.fold(0.0, (sum, item) => sum + item.totalPrice),
    );

    return CafeOrder(
      id: '#$orderNumber',
      items: List<CartItem>.from(items),
      subtotal: subtotal,
      paymentMethod: trimmedPayment,
      status: OrderStatus.placed,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  /// Validates allowed order-status transitions:
  /// - `placed -> preparing`
  /// - `preparing -> ready`
  /// - `placed / preparing / ready -> completed` (user confirms pickup)
  ///
  /// Rejects backward transitions, skipping `placed -> ready`, and any
  /// transition out of `completed`.
  bool canTransition(OrderStatus from, OrderStatus to) {
    if (from == OrderStatus.completed) return false;
    if (to == OrderStatus.completed) return true;
    switch (from) {
      case OrderStatus.placed:
        return to == OrderStatus.preparing;
      case OrderStatus.preparing:
        return to == OrderStatus.ready;
      case OrderStatus.ready:
      case OrderStatus.completed:
        return false;
    }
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
    if (!canTransition(order.status, newStatus)) {
      throw StateError(
        'Invalid order status transition from ${order.status.name} to ${newStatus.name}.',
      );
    }
    return order.copyWith(status: newStatus);
  }

  CafeOrder markAsReceived(CafeOrder order) {
    if (order.status == OrderStatus.completed) {
      return order;
    }
    return updateStatus(order, OrderStatus.completed);
  }
}
