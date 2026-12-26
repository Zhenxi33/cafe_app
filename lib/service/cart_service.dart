import '../model/cart_item.dart';
import '../model/drink.dart';

class CartService {
  static const int maxItemQuantity = 99;

  List<CartItem> addItem(
    List<CartItem> items, {
    required Drink drink,
    required String size,
    required String sugarLevel,
    required String iceLevel,
    List<String> addOns = const [],
    int quantity = 1,
  }) {
    if (drink.id.trim().isEmpty) {
      throw ArgumentError('Drink id cannot be empty.');
    }
    if (drink.price < 0 || !drink.price.isFinite) {
      throw ArgumentError.value(
        drink.price,
        'drink.price',
        'Drink price must be non-negative and finite.',
      );
    }
    if (size.trim().isEmpty) {
      throw ArgumentError('Drink size cannot be empty.');
    }
    if (quantity <= 0 || quantity > maxItemQuantity) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Quantity must be between 1 and $maxItemQuantity.',
      );
    }

    final normalizedAddOns = addOns.toSet().toList()..sort();
    final key = CartItem.buildKey(
      drinkId: drink.id,
      size: size,
      sugarLevel: sugarLevel,
      iceLevel: iceLevel,
      addOns: normalizedAddOns,
    );

    final updated = List<CartItem>.from(items);
    final existingIndex = updated.indexWhere((item) => item.id == key);
    if (existingIndex >= 0) {
      final existing = updated[existingIndex];
      final nextQty = existing.quantity + quantity;
      if (nextQty > maxItemQuantity) {
        throw ArgumentError.value(
          nextQty,
          'quantity',
          'Item quantity cannot exceed $maxItemQuantity.',
        );
      }
      updated[existingIndex] = existing.copyWith(quantity: nextQty);
    } else {
      updated.add(
        CartItem(
          id: key,
          drink: drink,
          size: size,
          sugarLevel: sugarLevel,
          iceLevel: iceLevel,
          addOns: normalizedAddOns,
          quantity: quantity,
        ),
      );
    }
    return List<CartItem>.unmodifiable(updated);
  }

  List<CartItem> incrementQuantity(List<CartItem> items, String itemId) {
    final updated = List<CartItem>.from(items);
    final index = updated.indexWhere((item) => item.id == itemId);
    if (index < 0) return List<CartItem>.unmodifiable(updated);
    final nextQty = updated[index].quantity + 1;
    if (nextQty > maxItemQuantity) {
      throw ArgumentError.value(
        nextQty,
        'quantity',
        'Item quantity cannot exceed $maxItemQuantity.',
      );
    }
    updated[index] = updated[index].copyWith(quantity: nextQty);
    return List<CartItem>.unmodifiable(updated);
  }

  List<CartItem> decrementQuantity(List<CartItem> items, String itemId) {
    final updated = List<CartItem>.from(items);
    final index = updated.indexWhere((item) => item.id == itemId);
    if (index < 0) return List<CartItem>.unmodifiable(updated);
    if (updated[index].quantity <= 1) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity - 1,
      );
    }
    return List<CartItem>.unmodifiable(updated);
  }

  List<CartItem> removeItem(List<CartItem> items, String itemId) {
    return List<CartItem>.unmodifiable(
      items.where((item) => item.id != itemId),
    );
  }

  int itemCount(List<CartItem> items) =>
      items.fold(0, (sum, item) => sum + item.quantity);

  double subtotal(List<CartItem> items) => CartItem.roundCurrency(
    items.fold(0.0, (sum, item) => sum + item.totalPrice),
  );
}
