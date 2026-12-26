import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/cart_item.dart';
import '../model/order.dart';
import '../model/user_profile.dart';
import 'write_queue.dart';

/// Thrown when persisting data to local storage fails.
class StorageException implements Exception {
  final String message;
  final Object? cause;

  const StorageException(this.message, [this.cause]);

  @override
  String toString() => cause == null
      ? 'StorageException: $message'
      : 'StorageException: $message ($cause)';
}

/// Immutable snapshot of all persisted Cafe App data.
class CafeDataSnapshot {
  const CafeDataSnapshot({
    this.hasSeenOnboarding = false,
    this.isLoggedIn = false,
    this.profile = UserProfile.empty,
    this.favoriteDrinkIds = const <String>[],
    this.cartItems = const <CartItem>[],
    this.orderHistory = const <CafeOrder>[],
    this.lastOrderNumber = 1047,
  });

  final bool hasSeenOnboarding;
  final bool isLoggedIn;
  final UserProfile profile;
  final List<String> favoriteDrinkIds;
  final List<CartItem> cartItems;
  final List<CafeOrder> orderHistory;
  final int lastOrderNumber;

  Map<String, dynamic> toJson() => {
    'hasSeenOnboarding': hasSeenOnboarding,
    'isLoggedIn': isLoggedIn,
    'profile': profile.toJson(),
    'favoriteDrinkIds': favoriteDrinkIds,
    'cartItems': cartItems.map((e) => e.toJson()).toList(),
    'orderHistory': orderHistory.map((e) => e.toJson()).toList(),
    'lastOrderNumber': lastOrderNumber,
  };

  factory CafeDataSnapshot.fromJson(Map<String, dynamic> json) {
    return CafeDataSnapshot(
      hasSeenOnboarding: json['hasSeenOnboarding'] as bool? ?? false,
      isLoggedIn: json['isLoggedIn'] as bool? ?? false,
      profile: json['profile'] is Map<String, dynamic>
          ? UserProfile.fromJson(json['profile'] as Map<String, dynamic>)
          : UserProfile.empty,
      favoriteDrinkIds: (json['favoriteDrinkIds'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      cartItems: (json['cartItems'] as List<dynamic>? ?? const [])
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      orderHistory: (json['orderHistory'] as List<dynamic>? ?? const [])
          .map((e) => CafeOrder.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastOrderNumber: json['lastOrderNumber'] as int? ?? 1047,
    );
  }
}

/// Saves and restores Cafe App data as local JSON using [SharedPreferencesAsync]
/// and a [WriteQueue] so rapid saves execute in order without overwriting each
/// other.
class LocalStorage {
  static const String storageKey = 'cafe_app.data.v1';

  final SharedPreferencesAsync _preferences;
  final WriteQueue _writes;

  LocalStorage({SharedPreferencesAsync? preferences, WriteQueue? writeQueue})
    : _preferences = preferences ?? SharedPreferencesAsync(),
      _writes = writeQueue ?? WriteQueue();

  Future<void> save(CafeDataSnapshot snapshot) {
    final encoded = jsonEncode(snapshot.toJson());
    return _writes.enqueue(() async {
      try {
        await _preferences.setString(storageKey, encoded);
      } catch (error) {
        throw StorageException('Could not save Cafe App data.', error);
      }
    });
  }

  /// Returns `null` only on first launch when no key is stored.
  /// Corrupted JSON throws instead of silently deleting stored data.
  Future<CafeDataSnapshot?> load() async {
    final rawJson = await _preferences.getString(storageKey);
    if (rawJson == null) return null;

    final data = jsonDecode(rawJson) as Map<String, dynamic>;
    return CafeDataSnapshot.fromJson(data);
  }
}
