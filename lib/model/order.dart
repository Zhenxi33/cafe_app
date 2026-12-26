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
        return 'Brewing & Crafting';
      case OrderStatus.ready:
        return 'Ready at Counter';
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
    return OrderStatus.placed;
  }
}

class CafeOrder {
  const CafeOrder({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final List<CartItem> items;
  final double subtotal;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;

  double get total => subtotal;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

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
    'subtotal': subtotal,
    'paymentMethod': paymentMethod,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CafeOrder.fromJson(Map<String, dynamic> json) => CafeOrder(
    id: json['id'] as String,
    items: (json['items'] as List<dynamic>)
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    subtotal: (json['subtotal'] as num).toDouble(),
    paymentMethod: json['paymentMethod'] as String,
    status: OrderStatus.fromName(json['status'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
