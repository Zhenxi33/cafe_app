import 'dart:async';

import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/model/order.dart';
import 'package:cafe_app/state/cafe_app_state.dart';
import 'package:cafe_app/storage/local_storage.dart';
import 'package:cafe_app/ui/screens/checkout_screen.dart';
import 'package:cafe_app/ui/screens/order_confirmation_screen.dart';
import 'package:cafe_app/ui/screens/profile_settings_screen.dart';
import 'package:cafe_app/ui/theme/brutalist_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

final class _ControllableStorage extends InMemorySharedPreferencesAsync {
  _ControllableStorage() : super.empty();

  Completer<void>? delayNextWrite;
  bool failNextWrite = false;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    final pending = delayNextWrite;
    if (pending != null) {
      delayNextWrite = null;
      await pending.future;
    }
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('Simulated storage write failure');
    }
    return super.setString(key, value, options);
  }
}

void main() {
  late _ControllableStorage storage;

  setUp(() {
    storage = _ControllableStorage();
    SharedPreferencesAsyncPlatform.instance = storage;
  });

  testWidgets(
    'CheckoutScreen blocks back navigation and duplicate taps while placing order',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      await state.addToCart(
        drink: MockDrinks.items.first,
        size: 'M',
        sugarLevel: '50%',
        iceLevel: 'Normal',
      );

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: BrutalistTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CheckoutScreen(state: state),
                      ),
                    );
                  },
                  child: const Text('Open Checkout'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Checkout'));
      await tester.pumpAndSettle();
      expect(find.text('Checkout Summary'), findsOneWidget);

      // Delay storage write during Place Order
      final writeGate = Completer<void>();
      storage.delayNextWrite = writeGate;

      await tester.tap(find.text('Place Order • \$4.25'));
      await tester.pump();

      // Button switches to Placing Order... and blocks duplicate taps
      expect(find.text('Placing Order...'), findsOneWidget);
      await tester.tap(find.text('Placing Order...'));
      await tester.pump();

      // PopScope blocks system Back while order write is in progress
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Checkout Summary'), findsOneWidget);

      // Complete storage write -> navigates to Order Confirmation with exactly 1 order
      writeGate.complete();
      await tester.pumpAndSettle();

      expect(find.text('Order #1048'), findsOneWidget);
      expect(state.orderHistory, hasLength(1));
      expect(state.isCartEmpty, isTrue);

      // AppBar back arrow pops cleanly back to Home (first route), not empty Cart
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Open Checkout'), findsOneWidget);
    },
  );

  testWidgets(
    'CheckoutScreen reacts to live state changes and recovers cleanly on write failure',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      await state.addToCart(
        drink: MockDrinks.items.first,
        size: 'S',
        sugarLevel: '50%',
        iceLevel: 'Normal',
      );

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: BrutalistTheme.lightTheme,
          home: CheckoutScreen(state: state),
        ),
      );

      expect(find.text('Place Order • \$3.75'), findsOneWidget);

      // Live state update via ListenableBuilder updates total automatically
      await state.addToCart(
        drink: MockDrinks.items.first,
        size: 'S',
        sugarLevel: '50%',
        iceLevel: 'Normal',
      );
      await tester.pumpAndSettle();
      expect(find.text('Place Order • \$7.50'), findsOneWidget);

      // Failed write preserves cart, keeps user on Checkout, and allows retry
      storage.failNextWrite = true;
      await tester.tap(find.text('Place Order • \$7.50'));
      await tester.pumpAndSettle();

      expect(find.text('Checkout Summary'), findsOneWidget);
      expect(
        find.text('Could not save your order. Please try again.'),
        findsOneWidget,
      );
      expect(state.cartItemCount, 2);
      expect(state.orderHistory, isEmpty);

      // Clearing cart reactively shows empty summary and disables Place Order
      await state.clearCart();
      await tester.pumpAndSettle();
      expect(find.text('Your cart is currently empty.'), findsOneWidget);
      await tester.tap(find.text('Place Order • \$0.00'));
      await tester.pumpAndSettle();
      expect(state.orderHistory, isEmpty);
    },
  );

  testWidgets(
    'ProfileSettingsScreen displays all orders without truncating past 5 items',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      await state.loginOrSignUp(
        name: 'Hem Eamsocheat',
        email: 'hem@cafebliss.app',
      );

      for (var i = 0; i < 7; i++) {
        await state.addToCart(
          drink: MockDrinks.items[i % MockDrinks.items.length],
          size: 'M',
          sugarLevel: '50%',
          iceLevel: 'Normal',
        );
        await state.placeOrder(paymentMethod: 'Cash');
      }
      expect(state.orderHistory, hasLength(7));

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: BrutalistTheme.lightTheme,
          home: ProfileSettingsScreen(state: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('7'), findsOneWidget);
      // Latest (#1054) and oldest (#1048) orders are both present in the list
      expect(find.text('Order #1054 • 1 items'), findsOneWidget);
      final oldestOrder = find.text('Order #1048 • 1 items');
      await tester.ensureVisible(oldestOrder);
      await tester.pumpAndSettle();
      expect(oldestOrder, findsOneWidget);

      await tester.tap(oldestOrder);
      await tester.pumpAndSettle();
      expect(find.text('Order #1048'), findsOneWidget);
    },
  );

  testWidgets(
    'OrderConfirmationScreen shows 0% while Placed, 70% while Preparing, and 100% when Ready/Completed',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      await state.addToCart(
        drink: MockDrinks.items.first,
        size: 'M',
        sugarLevel: '50%',
        iceLevel: 'Normal',
      );
      final order = await state.placeOrder(paymentMethod: 'Cash');

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: BrutalistTheme.lightTheme,
          home: OrderConfirmationScreen(
            state: state,
            order: order,
            statusStepDuration: const Duration(seconds: 5),
          ),
        ),
      );

      // Placed -> 0% (not 35%)
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('35%'), findsNothing);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.0,
      );

      // Preparing -> 70%
      await state.updateOrderStatus(order.id, OrderStatus.preparing);
      await tester.pumpAndSettle();
      expect(find.text('70%'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.70,
      );

      // Ready -> 100%
      await state.updateOrderStatus(order.id, OrderStatus.ready);
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        1.0,
      );

      // Completed -> stays 100%
      await tester.tap(find.text('Mark as Received'));
      await tester.pumpAndSettle();
      expect(find.text('ORDER COMPLETED ✓'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    },
  );
}
