import 'package:flutter/foundation.dart';

import 'cart_item.dart';

enum OrderStatus {
  placed,
  preparing,
  ready,
  completed;

  String get label {
    switch (this) {
      case OrderStatus.placed:
        return 'Placed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.completed:
        return 'Completed';
    }
  }

  String get displayStep {
    switch (this) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.preparing:
        return 'Brewing & Preparing';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.completed:
        return 'Received & Completed';
    }
  }

  static OrderStatus fromName(String value) {
    for (final status in OrderStatus.values) {
      if (status.name == value || status.label == value) {
        return status;
      }
    }
    throw FormatException('Unknown order status: $value');
  }
}

class CafeOrder {
  CafeOrder({
    required this.id,
    required List<CartItem> items,
    required this.subtotal,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  }) : assert(items.isNotEmpty, 'CafeOrder must contain at least one item'),
       assert(subtotal >= 0, 'CafeOrder subtotal cannot be negative'),
       items = List<CartItem>.unmodifiable(items);

  final String id;
  final List<CartItem> items;
  final double subtotal;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;

  double get total => CartItem.roundCurrency(subtotal);

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  int? get numericId {
    if (!id.startsWith('#')) return null;
    return int.tryParse(id.substring(1));
  }

  CafeOrder copyWith({
    String? id,
    List<CartItem>? items,
    double? subtotal,
    String? paymentMethod,
    OrderStatus? status,
    DateTime? createdAt,
  }) {
    return CafeOrder(
      id: id ?? this.id,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((e) => e.toJson()).toList(),
    'subtotal': total,
    'paymentMethod': paymentMethod,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CafeOrder.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final rawItems = json['items'];
    final rawSubtotal = json['subtotal'];
    final paymentMethod = json['paymentMethod'];
    final rawStatus = json['status'];
    final rawCreatedAt = json['createdAt'];

    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('Invalid or missing order id.');
    }
    if (rawItems is! List<dynamic> || rawItems.isEmpty) {
      throw const FormatException('Order items must be a non-empty list.');
    }
    final parsedItems = <CartItem>[];
    for (final entry in rawItems) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Invalid order item entry.');
      }
      parsedItems.add(CartItem.fromJson(entry));
    }

    if (rawSubtotal is! num || rawSubtotal < 0 || !rawSubtotal.isFinite) {
      throw const FormatException('Invalid order subtotal.');
    }
    if (paymentMethod is! String || paymentMethod.trim().isEmpty) {
      throw const FormatException('Invalid order payment method.');
    }
    if (rawStatus is! String) {
      throw const FormatException('Invalid order status.');
    }
    if (rawCreatedAt is! String) {
      throw const FormatException('Invalid order timestamp.');
    }

    return CafeOrder(
      id: id,
      items: parsedItems,
      subtotal: CartItem.roundCurrency(rawSubtotal.toDouble()),
      paymentMethod: paymentMethod,
      status: OrderStatus.fromName(rawStatus),
      createdAt: DateTime.parse(rawCreatedAt),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CafeOrder &&
          id == other.id &&
          listEquals(items, other.items) &&
          subtotal == other.subtotal &&
          paymentMethod == other.paymentMethod &&
          status == other.status &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    Object.hashAll(items),
    subtotal,
    paymentMethod,
    status,
    createdAt,
  );
}
