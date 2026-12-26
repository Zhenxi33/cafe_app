import '../model/cart_item.dart';
import '../model/drink.dart';

class CartService {
  List<CartItem> addItem(
    List<CartItem> items, {
    required Drink drink,
    required String size,
    required String sugarLevel,
    required String iceLevel,
    List<String> addOns = const [],
    int quantity = 1,
  }) {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be positive');
    }

    final key = CartItem.buildKey(
      drinkId: drink.id,
      size: size,
      sugarLevel: sugarLevel,
      iceLevel: iceLevel,
      addOns: addOns,
    );

    final updated = List<CartItem>.from(items);
    final existingIndex = updated.indexWhere((item) => item.id == key);
    if (existingIndex >= 0) {
      final existing = updated[existingIndex];
      updated[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      updated.add(
        CartItem(
          id: key,
          drink: drink,
          size: size,
          sugarLevel: sugarLevel,
          iceLevel: iceLevel,
          addOns: List<String>.from(addOns),
          quantity: quantity,
        ),
      );
    }
    return updated;
  }

  List<CartItem> incrementQuantity(List<CartItem> items, String itemId) {
    final updated = List<CartItem>.from(items);
    final index = updated.indexWhere((item) => item.id == itemId);
    if (index < 0) return updated;
    updated[index] = updated[index].copyWith(
      quantity: updated[index].quantity + 1,
    );
    return updated;
  }

  List<CartItem> decrementQuantity(List<CartItem> items, String itemId) {
    final updated = List<CartItem>.from(items);
    final index = updated.indexWhere((item) => item.id == itemId);
    if (index < 0) return updated;
    if (updated[index].quantity <= 1) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity - 1,
      );
    }
    return updated;
  }

  List<CartItem> removeItem(List<CartItem> items, String itemId) {
    return items.where((item) => item.id != itemId).toList();
  }

  int itemCount(List<CartItem> items) =>
      items.fold(0, (sum, item) => sum + item.quantity);

  double subtotal(List<CartItem> items) =>
      items.fold(0.0, (sum, item) => sum + item.totalPrice);
}
