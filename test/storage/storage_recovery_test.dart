import 'dart:convert';

import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/main.dart';
import 'package:cafe_app/model/order.dart';
import 'package:cafe_app/state/cafe_app_state.dart';
import 'package:cafe_app/storage/local_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

final class _TestStorage extends InMemorySharedPreferencesAsync {
  _TestStorage() : super.empty();
  _TestStorage.withData(super.data) : super.withData();

  bool failNextRead = false;
  bool failNextWrite = false;

  @override
  Future<String?> getString(
    String key,
    SharedPreferencesOptions options,
  ) async {
    if (failNextRead) {
      failNextRead = false;
      throw StateError('Storage read failed');
    }
    return super.getString(key, options);
  }

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('Storage write failed');
    }
    return super.setString(key, value, options);
  }
}

void main() {
  late _TestStorage storage;

  setUp(() {
    storage = _TestStorage();
    SharedPreferencesAsyncPlatform.instance = storage;
  });

  test(
    'initial launch returns null and full snapshot saves and reloads',
    () async {
      final localStorage = LocalStorage();
      expect(await localStorage.load(), isNull);

      final state = CafeAppState(storage: localStorage);
      addTearDown(state.dispose);
      await state.signUp(
        name: 'Hem Eamsocheat',
        email: 'hem@cafeapp.app',
        password: 'secret123',
      );
      await state.toggleFavorite(MockDrinks.items[0].id);
      await state.addToCart(
        drink: MockDrinks.items[0],
        size: 'M',
        sugarLevel: '50%',
        iceLevel: 'Normal',
      );
      final placed = await state.placeOrder(paymentMethod: 'Cash');

      final reloaded = await localStorage.load();
      expect(reloaded, isNotNull);
      expect(reloaded!.schemaVersion, CafeDataSnapshot.currentSchemaVersion);
      expect(reloaded.isLoggedIn, isTrue);
      expect(reloaded.profile.name, 'Hem Eamsocheat');
      expect(reloaded.favoriteDrinkIds, [MockDrinks.items[0].id]);
      expect(reloaded.cartItems, isEmpty);
      expect(reloaded.orderHistory, [placed]);
      expect(reloaded.lastOrderNumber, 1048);
    },
  );

  test('backward-compatible v1 JSON without schemaVersion loads and keeps highest order number', () async {
    final legacyPayload = jsonEncode({
      'hasSeenOnboarding': true,
      'isLoggedIn': true,
      'profile': {'name': 'Hem', 'email': 'hem@cafeapp.app'},
      'favoriteDrinkIds': ['esp_01'],
      'cartItems': <dynamic>[],
      'orderHistory': [
        {
          'id': '#1055',
          'items': [
            {
              'id': 'esp_01|M|50%|Normal|',
              'drink': MockDrinks.items.first.toJson(),
              'size': 'M',
              'sugarLevel': '50%',
              'iceLevel': 'Normal',
              'addOns': <dynamic>[],
              'quantity': 1,
            },
          ],
          'subtotal': 4.25,
          'paymentMethod': 'Cash',
          'status': 'ready',
          'createdAt': '2026-12-26T10:00:00.000',
        },
      ],
      'lastOrderNumber': 1048, // intentionally lower than #1055 in history
    });

    storage = _TestStorage.withData({LocalStorage.storageKey: legacyPayload});
    SharedPreferencesAsyncPlatform.instance = storage;

    final loaded = await LocalStorage().load();
    expect(loaded, isNotNull);
    expect(loaded!.lastOrderNumber, 1055);
    expect(loaded.orderHistory.single.status, OrderStatus.ready);
  });

  test('queued writes after a failed save are preserved in order', () async {
    final localStorage = LocalStorage();
    final state = CafeAppState(storage: localStorage);

    storage.failNextWrite = true;
    final first = state.toggleFavorite(MockDrinks.items[0].id);
    final second = state.toggleFavorite(MockDrinks.items[1].id);
    final third = state.toggleFavorite(MockDrinks.items[2].id);

    await expectLater(first, throwsA(isA<StorageException>()));
    await Future.wait([second, third]);

    expect(state.favoriteDrinkIds, {
      MockDrinks.items[1].id,
      MockDrinks.items[2].id,
    });

    final reloaded = await localStorage.load();
    expect(reloaded, isNotNull);
    expect(reloaded!.favoriteDrinkIds, [
      MockDrinks.items[1].id,
      MockDrinks.items[2].id,
    ]);
  });

  test('advanceSimulatedOrder never overwrites a completed order', () async {
    final localStorage = LocalStorage();
    final state = CafeAppState(storage: localStorage);
    addTearDown(state.dispose);
    await state.addToCart(
      drink: MockDrinks.items.first,
      size: 'M',
      sugarLevel: '50%',
      iceLevel: 'Normal',
    );
    final order = await state.placeOrder(paymentMethod: 'Cash');

    // Queue mark-as-received followed by a stale timer advance
    final markFuture = state.markOrderAsReceived(order.id);
    final staleAdvanceFuture = state.advanceSimulatedOrder(order.id);

    final completed = await markFuture;
    final afterStaleTick = await staleAdvanceFuture;

    expect(completed.status, OrderStatus.completed);
    expect(afterStaleTick?.status, OrderStatus.completed);
    expect(state.findOrderById(order.id)?.status, OrderStatus.completed);

    final reloaded = await localStorage.load();
    expect(reloaded!.orderHistory.single.status, OrderStatus.completed);
  });

  test(
    'rejects non-object JSON and unknown schema versions as FormatException',
    () async {
      storage = _TestStorage.withData({
        LocalStorage.storageKey: '["not-a-map"]',
      });
      SharedPreferencesAsyncPlatform.instance = storage;
      await expectLater(LocalStorage().load(), throwsFormatException);

      storage = _TestStorage.withData({
        LocalStorage.storageKey: jsonEncode({'schemaVersion': 99}),
      });
      SharedPreferencesAsyncPlatform.instance = storage;
      await expectLater(LocalStorage().load(), throwsFormatException);
    },
  );

  testWidgets('corrupted JSON shows Retry and never deletes stored data', (
    tester,
  ) async {
    storage = _TestStorage.withData({
      LocalStorage.storageKey: '{not valid json',
    });
    SharedPreferencesAsyncPlatform.instance = storage;

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const CafeApp(splashDelay: Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(
      find.text('Your saved data could not be read. Nothing was deleted.'),
      findsOneWidget,
    );

    final prefs = SharedPreferencesAsync();
    expect(await prefs.getString(LocalStorage.storageKey), '{not valid json');

    await prefs.remove(LocalStorage.storageKey);
    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('transient read failure recovers cleanly when tapping Retry', (
    tester,
  ) async {
    storage.failNextRead = true;

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const CafeApp(splashDelay: Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load your saved data.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
  });
}
