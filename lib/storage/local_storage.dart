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
  static const int currentSchemaVersion = 1;
  static const int initialOrderNumberSeed = 1047;

  CafeDataSnapshot({
    this.schemaVersion = currentSchemaVersion,
    this.hasSeenOnboarding = false,
    this.isLoggedIn = false,
    this.profile = UserProfile.empty,
    List<String> favoriteDrinkIds = const <String>[],
    List<CartItem> cartItems = const <CartItem>[],
    List<CafeOrder> orderHistory = const <CafeOrder>[],
    int lastOrderNumber = initialOrderNumberSeed,
  }) : favoriteDrinkIds = List<String>.unmodifiable(favoriteDrinkIds.toSet()),
       cartItems = List<CartItem>.unmodifiable(cartItems),
       orderHistory = List<CafeOrder>.unmodifiable(orderHistory),
       lastOrderNumber = _resolveHighestOrderNumber(
         lastOrderNumber,
         orderHistory,
       );

  final int schemaVersion;
  final bool hasSeenOnboarding;
  final bool isLoggedIn;
  final UserProfile profile;
  final List<String> favoriteDrinkIds;
  final List<CartItem> cartItems;
  final List<CafeOrder> orderHistory;
  final int lastOrderNumber;

  static int _resolveHighestOrderNumber(int seed, List<CafeOrder> orders) {
    var highest = seed < initialOrderNumberSeed ? initialOrderNumberSeed : seed;
    for (final order in orders) {
      final number = order.numericId;
      if (number != null && number > highest) {
        highest = number;
      }
    }
    return highest;
  }

  CafeDataSnapshot copyWith({
    int? schemaVersion,
    bool? hasSeenOnboarding,
    bool? isLoggedIn,
    UserProfile? profile,
    List<String>? favoriteDrinkIds,
    List<CartItem>? cartItems,
    List<CafeOrder>? orderHistory,
    int? lastOrderNumber,
  }) {
    return CafeDataSnapshot(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      profile: profile ?? this.profile,
      favoriteDrinkIds: favoriteDrinkIds ?? this.favoriteDrinkIds,
      cartItems: cartItems ?? this.cartItems,
      orderHistory: orderHistory ?? this.orderHistory,
      lastOrderNumber: lastOrderNumber ?? this.lastOrderNumber,
    );
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'hasSeenOnboarding': hasSeenOnboarding,
    'isLoggedIn': isLoggedIn,
    'profile': profile.toJson(),
    'favoriteDrinkIds': favoriteDrinkIds,
    'cartItems': cartItems.map((e) => e.toJson()).toList(),
    'orderHistory': orderHistory.map((e) => e.toJson()).toList(),
    'lastOrderNumber': lastOrderNumber,
  };

  factory CafeDataSnapshot.fromJson(Map<String, dynamic> json) {
    final rawVersion = json['schemaVersion'];
    final schemaVersion = rawVersion ?? currentSchemaVersion;
    if (schemaVersion is! int ||
        schemaVersion < 1 ||
        schemaVersion > currentSchemaVersion) {
      throw FormatException('Unsupported storage schemaVersion: $rawVersion');
    }

    final rawOnboarding = json['hasSeenOnboarding'];
    if (rawOnboarding != null && rawOnboarding is! bool) {
      throw const FormatException('Invalid hasSeenOnboarding flag.');
    }

    final rawLoggedIn = json['isLoggedIn'];
    if (rawLoggedIn != null && rawLoggedIn is! bool) {
      throw const FormatException('Invalid isLoggedIn flag.');
    }

    final rawProfile = json['profile'];
    final UserProfile profile;
    if (rawProfile == null) {
      profile = UserProfile.empty;
    } else if (rawProfile is Map<String, dynamic>) {
      profile = UserProfile.fromJson(rawProfile);
    } else {
      throw const FormatException('Invalid profile payload.');
    }

    final rawFavorites = json['favoriteDrinkIds'];
    final favorites = <String>[];
    if (rawFavorites != null) {
      if (rawFavorites is! List<dynamic>) {
        throw const FormatException('Invalid favoriteDrinkIds payload.');
      }
      for (final id in rawFavorites) {
        if (id is! String || id.trim().isEmpty) {
          throw const FormatException('Invalid favorite drink id.');
        }
        favorites.add(id);
      }
    }

    final rawCart = json['cartItems'];
    final cartItems = <CartItem>[];
    if (rawCart != null) {
      if (rawCart is! List<dynamic>) {
        throw const FormatException('Invalid cartItems payload.');
      }
      for (final item in rawCart) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid cart item entry.');
        }
        cartItems.add(CartItem.fromJson(item));
      }
    }

    final rawOrders = json['orderHistory'];
    final orderHistory = <CafeOrder>[];
    if (rawOrders != null) {
      if (rawOrders is! List<dynamic>) {
        throw const FormatException('Invalid orderHistory payload.');
      }
      for (final order in rawOrders) {
        if (order is! Map<String, dynamic>) {
          throw const FormatException('Invalid order entry.');
        }
        orderHistory.add(CafeOrder.fromJson(order));
      }
    }

    final rawOrderNumber = json['lastOrderNumber'];
    if (rawOrderNumber != null &&
        (rawOrderNumber is! int || rawOrderNumber < 0)) {
      throw const FormatException('Invalid lastOrderNumber value.');
    }

    return CafeDataSnapshot(
      schemaVersion: schemaVersion,
      hasSeenOnboarding: rawOnboarding as bool? ?? false,
      isLoggedIn: rawLoggedIn as bool? ?? false,
      profile: profile,
      favoriteDrinkIds: favorites,
      cartItems: cartItems,
      orderHistory: orderHistory,
      lastOrderNumber: rawOrderNumber as int? ?? initialOrderNumberSeed,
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
  ///
  /// Corrupted JSON or invalid schema payloads throw [FormatException] instead
  /// of silently deleting stored user data.
  Future<CafeDataSnapshot?> load() async {
    final rawJson = await _preferences.getString(storageKey);
    if (rawJson == null) return null;

    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Root storage payload must be a JSON object.',
      );
    }
    return CafeDataSnapshot.fromJson(decoded);
  }
}
