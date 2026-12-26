import 'package:flutter/foundation.dart';

import '../model/cart_item.dart';
import '../model/drink.dart';
import '../model/order.dart';
import '../model/user_profile.dart';
import '../service/cart_service.dart';
import '../service/order_service.dart';
import '../storage/local_storage.dart';
import '../storage/write_queue.dart';

/// Central application state coordinator mirroring StudyMate's layered pattern.
///
/// Delegates domain logic to [CartService] and [OrderService], and persists
/// snapshots atomically through [LocalStorage] and [WriteQueue].
class CafeAppState extends ChangeNotifier {
  CafeAppState({
    CafeDataSnapshot? initialData,
    this.storage,
  }) : _data = initialData ?? const CafeDataSnapshot();

  final LocalStorage? storage;
  final WriteQueue _writes = WriteQueue();
  final CartService cartService = CartService();
  final OrderService orderService = OrderService();

  CafeDataSnapshot _data;

  bool get hasSeenOnboarding => _data.hasSeenOnboarding;
  bool get isLoggedIn => _data.isLoggedIn;
  UserProfile get profile => _data.profile;
  Set<String> get favoriteDrinkIds =>
      Set<String>.unmodifiable(_data.favoriteDrinkIds);
  List<CartItem> get cartItems => List<CartItem>.unmodifiable(_data.cartItems);
  List<CafeOrder> get orderHistory =>
      List<CafeOrder>.unmodifiable(_data.orderHistory);
  List<CafeOrder> get activeOrders => List<CafeOrder>.unmodifiable(
    _data.orderHistory.where((order) => order.status != OrderStatus.completed),
  );
  CafeOrder? get lastOrder =>
      _data.orderHistory.isEmpty ? null : _data.orderHistory.first;

  int get cartItemCount => cartService.itemCount(_data.cartItems);
  double get cartSubtotal => cartService.subtotal(_data.cartItems);
  bool get isCartEmpty => _data.cartItems.isEmpty;

  bool isFavorite(String drinkId) => _data.favoriteDrinkIds.contains(drinkId);

  Future<void> loadFromStorage() async {
    final localStorage = storage;
    if (localStorage == null) return;
    final loaded = await localStorage.load();
    if (loaded != null) {
      _data = loaded;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() {
    return _commit(
      (current) => CafeDataSnapshot(
        hasSeenOnboarding: true,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: current.cartItems,
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      ),
    );
  }

  Future<void> loginOrSignUp({
    required String name,
    required String email,
  }) {
    return _commit((current) {
      final updatedProfile = current.profile.copyWith(
        name: name.trim(),
        email: email.trim(),
      );
      return CafeDataSnapshot(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        profile: updatedProfile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: current.cartItems,
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
  }

  Future<void> updateProfile({required String name}) {
    return _commit((current) {
      final updatedProfile = current.profile.copyWith(name: name.trim());
      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: updatedProfile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: current.cartItems,
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
  }

  Future<void> logout() {
    return _commit(
      (current) => CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: false,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: current.cartItems,
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      ),
    );
  }

  Future<bool> toggleFavorite(String drinkId) async {
    var isNowFavorite = false;
    await _commit((current) {
      final updated = List<String>.from(current.favoriteDrinkIds);
      if (updated.contains(drinkId)) {
        updated.remove(drinkId);
        isNowFavorite = false;
      } else {
        updated.add(drinkId);
        isNowFavorite = true;
      }
      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: updated,
        cartItems: current.cartItems,
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
    return isNowFavorite;
  }

  Future<void> addToCart({
    required Drink drink,
    required String size,
    required String sugarLevel,
    required String iceLevel,
    List<String> addOns = const [],
    int quantity = 1,
  }) {
    return _commit((current) {
      final updatedCart = cartService.addItem(
        current.cartItems,
        drink: drink,
        size: size,
        sugarLevel: sugarLevel,
        iceLevel: iceLevel,
        addOns: addOns,
        quantity: quantity,
      );
      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: updatedCart,
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
  }

  Future<void> incrementCartItem(String itemId) {
    return _commit((current) {
      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: cartService.incrementQuantity(current.cartItems, itemId),
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
  }

  Future<void> decrementCartItem(String itemId) {
    return _commit((current) {
      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: cartService.decrementQuantity(current.cartItems, itemId),
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
  }

  Future<void> removeCartItem(String itemId) {
    return _commit((current) {
      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: cartService.removeItem(current.cartItems, itemId),
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
  }

  Future<void> clearCart() {
    return _commit(
      (current) => CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: const <CartItem>[],
        orderHistory: current.orderHistory,
        lastOrderNumber: current.lastOrderNumber,
      ),
    );
  }

  Future<CafeOrder> placeOrder({required String paymentMethod}) async {
    late CafeOrder placedOrder;
    await _commit((current) {
      final nextNumber = current.lastOrderNumber + 1;
      placedOrder = orderService.createOrder(
        orderNumber: nextNumber,
        items: current.cartItems,
        paymentMethod: paymentMethod,
      );

      final updatedHistory = [placedOrder, ...current.orderHistory];

      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: const <CartItem>[],
        orderHistory: updatedHistory,
        lastOrderNumber: nextNumber,
      );
    });
    return placedOrder;
  }

  Future<CafeOrder> updateOrderStatus(
    CafeOrder order,
    OrderStatus newStatus,
  ) async {
    final updated = orderService.updateStatus(order, newStatus);
    await _replaceOrder(updated);
    return updated;
  }

  Future<CafeOrder> markOrderAsReceived(CafeOrder order) async {
    final completed = orderService.markAsReceived(order);
    await _replaceOrder(completed);
    return completed;
  }

  Future<void> _replaceOrder(CafeOrder updatedOrder) {
    return _commit((current) {
      final history = List<CafeOrder>.from(current.orderHistory);
      final index = history.indexWhere((o) => o.id == updatedOrder.id);
      if (index >= 0) {
        history[index] = updatedOrder;
      } else {
        history.insert(0, updatedOrder);
      }
      return CafeDataSnapshot(
        hasSeenOnboarding: current.hasSeenOnboarding,
        isLoggedIn: current.isLoggedIn,
        profile: current.profile,
        favoriteDrinkIds: current.favoriteDrinkIds,
        cartItems: current.cartItems,
        orderHistory: history,
        lastOrderNumber: current.lastOrderNumber,
      );
    });
  }

  /// Validates [transform] on the current snapshot, persists via [LocalStorage]
  /// first, and only commits to in-memory state after storage succeeds.
  Future<void> _commit(
    CafeDataSnapshot Function(CafeDataSnapshot current) transform,
  ) {
    final localStorage = storage;
    if (localStorage == null) {
      _data = transform(_data);
      notifyListeners();
      return Future<void>.value();
    }

    return _writes.enqueue(() async {
      final candidate = transform(_data);
      await localStorage.save(candidate);
      _data = candidate;
      notifyListeners();
    });
  }
}
