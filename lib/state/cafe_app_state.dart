import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/cart_item.dart';
import '../model/drink.dart';
import '../model/order.dart';
import '../model/user_profile.dart';
import '../service/cart_service.dart';
import '../service/order_service.dart';
import '../storage/local_storage.dart';
import '../storage/write_queue.dart';

/// Thrown when local demo authentication fails (e.g. missing account or wrong
/// email/password).
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}

/// Central application state coordinator mirroring StudyMate's layered pattern.
///
/// Delegates domain logic to [CartService] and [OrderService], and persists
/// snapshots atomically through [LocalStorage] and [WriteQueue].
class CafeAppState extends ChangeNotifier {
  CafeAppState({
    CafeDataSnapshot? initialData,
    this.storage,
    this.orderStatusStepDuration = const Duration(seconds: 4),
  }) : _data = initialData ?? CafeDataSnapshot();

  final LocalStorage? storage;

  /// Interval between simulated order preparation steps
  /// (`Placed -> Preparing -> Ready`). Default is 4 seconds per step (~8s total).
  final Duration orderStatusStepDuration;

  final WriteQueue _writes = WriteQueue();
  final CartService cartService = CartService();
  final OrderService orderService = OrderService();
  final Map<String, Timer> _orderTimers = {};
  final Set<String> _advancingOrderIds = {};
  bool _isDisposed = false;

  CafeDataSnapshot _data;

  bool get hasSeenOnboarding => _data.hasSeenOnboarding;
  bool get isLoggedIn => _data.isLoggedIn;
  UserProfile get profile => _data.profile;
  Set<String> get favoriteDrinkIds =>
      Set<String>.unmodifiable(_data.favoriteDrinkIds);
  List<CartItem> get cartItems => _data.cartItems;
  List<CafeOrder> get orderHistory => _data.orderHistory;
  List<CafeOrder> get activeOrders => List<CafeOrder>.unmodifiable(
    _data.orderHistory.where((order) => order.status != OrderStatus.completed),
  );
  List<CafeOrder> get completedOrders => List<CafeOrder>.unmodifiable(
    _data.orderHistory.where((order) => order.status == OrderStatus.completed),
  );
  CafeOrder? get lastOrder =>
      _data.orderHistory.isEmpty ? null : _data.orderHistory.first;

  int get cartItemCount => cartService.itemCount(_data.cartItems);
  double get cartSubtotal => cartService.subtotal(_data.cartItems);
  bool get isCartEmpty => _data.cartItems.isEmpty;

  bool isFavorite(String drinkId) => _data.favoriteDrinkIds.contains(drinkId);

  CafeOrder? findOrderById(String orderId) {
    for (final order in _data.orderHistory) {
      if (order.id == orderId) return order;
    }
    return null;
  }

  Future<void> loadFromStorage() async {
    final localStorage = storage;
    if (localStorage == null) return;
    final loaded = await localStorage.load();
    if (loaded != null) {
      _data = loaded;
      _syncActiveOrderTimers();
      notifyListeners();
    }
  }

  /// Ensures background simulated progression is active for [orderId] while it
  /// is still in `Placed` or `Preparing`, regardless of which screen is open.
  void ensureOrderProgressRunning(String orderId) {
    final order = findOrderById(orderId);
    if (order != null) {
      _scheduleOrderTimer(order);
    }
  }

  void _syncActiveOrderTimers() {
    if (_isDisposed) return;
    for (final order in _data.orderHistory) {
      if (order.status == OrderStatus.placed ||
          order.status == OrderStatus.preparing) {
        _scheduleOrderTimer(order);
      } else {
        _cancelOrderTimer(order.id);
      }
    }
  }

  void _scheduleOrderTimer(CafeOrder order) {
    if (_isDisposed) return;
    if (order.status == OrderStatus.ready ||
        order.status == OrderStatus.completed) {
      _cancelOrderTimer(order.id);
      return;
    }
    if (_orderTimers.containsKey(order.id)) return;

    _orderTimers[order.id] = Timer.periodic(orderStatusStepDuration, (_) {
      _handleOrderTimerTick(order.id);
    });
  }

  Future<void> _handleOrderTimerTick(String orderId) async {
    if (_isDisposed || _advancingOrderIds.contains(orderId)) return;

    final current = findOrderById(orderId);
    if (current == null ||
        current.status == OrderStatus.ready ||
        current.status == OrderStatus.completed) {
      _cancelOrderTimer(orderId);
      return;
    }

    _advancingOrderIds.add(orderId);
    try {
      final updated = await advanceSimulatedOrder(orderId);
      if (updated == null ||
          updated.status == OrderStatus.ready ||
          updated.status == OrderStatus.completed) {
        _cancelOrderTimer(orderId);
      }
    } catch (_) {
      // Stop timer on persistence error rather than looping repeated failures.
      _cancelOrderTimer(orderId);
    } finally {
      _advancingOrderIds.remove(orderId);
    }
  }

  void _cancelOrderTimer(String orderId) {
    _orderTimers.remove(orderId)?.cancel();
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final timer in _orderTimers.values) {
      timer.cancel();
    }
    _orderTimers.clear();
    super.dispose();
  }

  Future<void> completeOnboarding() {
    return _commit((current) => current.copyWith(hasSeenOnboarding: true));
  }

  /// Registers (or updates) the single local demo account on this device and
  /// stores a local password digest so subsequent logins verify credentials.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.length < 2) {
      return Future<void>.error(
        const AuthException('Please enter a name with at least 2 characters.'),
      );
    }
    if (trimmedEmail.isEmpty) {
      return Future<void>.error(
        const AuthException('Please enter a valid email address.'),
      );
    }
    if (password.length < 6) {
      return Future<void>.error(
        const AuthException('Password must be at least 6 characters.'),
      );
    }

    final passwordHash = UserProfile.hashDemoPassword(password);
    return _commit((current) {
      final updatedProfile = current.profile.copyWith(
        name: trimmedName,
        email: trimmedEmail,
        passwordHash: passwordHash,
      );
      return current.copyWith(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        profile: updatedProfile,
      );
    });
  }

  /// Verifies [email] and [password] against the saved local demo account.
  ///
  /// Throws [AuthException] if no local account exists or credentials do not
  /// match.
  Future<void> login({required String email, required String password}) {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      return Future<void>.error(
        const AuthException('Please enter a valid email address.'),
      );
    }
    if (password.length < 6) {
      return Future<void>.error(
        const AuthException('Password must be at least 6 characters.'),
      );
    }

    return _commit((current) {
      final saved = current.profile;
      if (saved.email.trim().isEmpty) {
        throw const AuthException(
          'No local account found on this device. Please Sign Up first.',
        );
      }
      if (saved.passwordHash.isEmpty) {
        throw const AuthException(
          'No password is saved for this local account yet. Please Sign Up to set one.',
        );
      }
      if (!saved.matchesCredentials(email: trimmedEmail, password: password)) {
        throw const AuthException('Incorrect email or password.');
      }

      return current.copyWith(hasSeenOnboarding: true, isLoggedIn: true);
    });
  }

  Future<void> updateProfile({
    required String name,
    String? email,
    String? sex,
    String? phone,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      return Future<void>.error(
        ArgumentError('Name must be at least 2 characters.'),
      );
    }
    final trimmedEmail = email?.trim();
    if (trimmedEmail != null && trimmedEmail.isEmpty) {
      return Future<void>.error(ArgumentError('Email cannot be empty.'));
    }
    return _commit(
      (current) => current.copyWith(
        profile: current.profile.copyWith(
          name: trimmedName,
          email: trimmedEmail,
          sex: sex?.trim(),
          phone: phone?.trim(),
        ),
      ),
    );
  }

  Future<void> logout() {
    return _commit((current) => current.copyWith(isLoggedIn: false));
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
      return current.copyWith(favoriteDrinkIds: updated);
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
      return current.copyWith(cartItems: updatedCart);
    });
  }

  Future<void> incrementCartItem(String itemId) {
    return _commit(
      (current) => current.copyWith(
        cartItems: cartService.incrementQuantity(current.cartItems, itemId),
      ),
    );
  }

  Future<void> decrementCartItem(String itemId) {
    return _commit(
      (current) => current.copyWith(
        cartItems: cartService.decrementQuantity(current.cartItems, itemId),
      ),
    );
  }

  Future<void> removeCartItem(String itemId) {
    return _commit(
      (current) => current.copyWith(
        cartItems: cartService.removeItem(current.cartItems, itemId),
      ),
    );
  }

  Future<void> clearCart() {
    return _commit(
      (current) => current.copyWith(cartItems: const <CartItem>[]),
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
      return current.copyWith(
        cartItems: const <CartItem>[],
        orderHistory: updatedHistory,
        lastOrderNumber: nextNumber,
      );
    });
    _scheduleOrderTimer(placedOrder);
    return placedOrder;
  }

  /// Advances a simulated active order one step (`placed -> preparing -> ready`)
  /// inside the serialized write queue.
  ///
  /// Safely returns the current order without writing if the order is already
  /// `ready` or `completed`, guaranteeing an in-flight timer tick can never
  /// overwrite a completed order.
  Future<CafeOrder?> advanceSimulatedOrder(String orderId) async {
    CafeOrder? result;
    await _commit((current) {
      final index = current.orderHistory.indexWhere((o) => o.id == orderId);
      if (index < 0) return current;

      final existing = current.orderHistory[index];
      final next = orderService.nextSimulatedStatus(existing.status);
      if (next == null) {
        result = existing;
        return current;
      }

      final updated = orderService.updateStatus(existing, next);
      result = updated;
      final history = List<CafeOrder>.from(current.orderHistory);
      history[index] = updated;
      return current.copyWith(orderHistory: history);
    }, skipPersistIfUnchanged: true);
    return result;
  }

  /// Transitions the order identified by [orderId] to [newStatus] after
  /// validating the rule against the latest persisted status.
  Future<CafeOrder> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) async {
    late CafeOrder updatedOrder;
    await _commit((current) {
      final index = current.orderHistory.indexWhere((o) => o.id == orderId);
      if (index < 0) {
        throw StateError('Order $orderId not found.');
      }

      final existing = current.orderHistory[index];
      updatedOrder = orderService.updateStatus(existing, newStatus);
      final history = List<CafeOrder>.from(current.orderHistory);
      history[index] = updatedOrder;
      return current.copyWith(orderHistory: history);
    });
    if (updatedOrder.status == OrderStatus.ready ||
        updatedOrder.status == OrderStatus.completed) {
      _cancelOrderTimer(orderId);
    }
    return updatedOrder;
  }

  /// Marks [orderId] as received (`OrderStatus.completed`). Idempotent if
  /// already completed.
  Future<CafeOrder> markOrderAsReceived(String orderId) async {
    _cancelOrderTimer(orderId);
    late CafeOrder completedOrder;
    await _commit((current) {
      final index = current.orderHistory.indexWhere((o) => o.id == orderId);
      if (index < 0) {
        throw StateError('Order $orderId not found.');
      }

      final existing = current.orderHistory[index];
      if (existing.status == OrderStatus.completed) {
        completedOrder = existing;
        return current;
      }

      completedOrder = orderService.markAsReceived(existing);
      final history = List<CafeOrder>.from(current.orderHistory);
      history[index] = completedOrder;
      return current.copyWith(orderHistory: history);
    }, skipPersistIfUnchanged: true);
    return completedOrder;
  }

  /// Validates [transform] on the current snapshot, persists via [LocalStorage]
  /// first, and only commits to in-memory state after storage succeeds.
  Future<void> _commit(
    CafeDataSnapshot Function(CafeDataSnapshot current) transform, {
    bool skipPersistIfUnchanged = false,
  }) {
    final localStorage = storage;
    if (localStorage == null) {
      return Future<void>.sync(() {
        final candidate = transform(_data);
        if (!identical(candidate, _data)) {
          _data = candidate;
          notifyListeners();
        }
      });
    }

    return _writes.enqueue(() async {
      final candidate = transform(_data);
      if (skipPersistIfUnchanged && identical(candidate, _data)) {
        return;
      }
      await localStorage.save(candidate);
      _data = candidate;
      if (!_isDisposed) {
        notifyListeners();
      }
    });
  }
}
