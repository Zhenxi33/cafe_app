import 'dart:async';

import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/main.dart';
import 'package:cafe_app/model/order.dart';
import 'package:cafe_app/model/user_profile.dart';
import 'package:cafe_app/state/cafe_app_state.dart';
import 'package:cafe_app/storage/local_storage.dart';
import 'package:cafe_app/ui/screens/auth_screen.dart';
import 'package:cafe_app/ui/screens/cart_screen.dart';
import 'package:cafe_app/ui/screens/checkout_screen.dart';
import 'package:cafe_app/ui/screens/order_confirmation_screen.dart';
import 'package:cafe_app/ui/screens/orders_screen.dart';
import 'package:cafe_app/ui/screens/profile_settings_screen.dart';
import 'package:cafe_app/ui/theme/cafe_theme.dart';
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
      try {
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
            theme: CafeTheme.lightTheme,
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

        // Delay storage write during Place Order (after confirming dialog)
        final writeGate = Completer<void>();
        storage.delayNextWrite = writeGate;

        await tester.tap(find.text('Place Order • \$4.25'));
        await tester.pumpAndSettle();
        expect(find.text('Place Order'), findsOneWidget);

        // Cancel keeps user on Checkout without creating an order
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(state.orderHistory, isEmpty);

        // Confirm starts the delayed order write
        await tester.tap(find.text('Place Order • \$4.25'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm'));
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
      } finally {
        state.dispose();
      }
    },
  );

  testWidgets(
    'CheckoutScreen reacts to live state changes and recovers cleanly on write failure',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      addTearDown(state.dispose);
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
          theme: CafeTheme.lightTheme,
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
      await tester.tap(find.text('Confirm'));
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
    'OrdersScreen shows In Process and all Recent Orders without truncation',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      try {
        await state.signUp(
          name: 'Hem Eamsocheat',
          email: 'hem@cafeapp.app',
          password: 'secret123',
        );

        for (var i = 0; i < 8; i++) {
          await state.addToCart(
            drink: MockDrinks.items[i % MockDrinks.items.length],
            size: 'M',
            sugarLevel: '50%',
            iceLevel: 'Normal',
          );
          final order = await state.placeOrder(paymentMethod: 'Cash');
          // Mark first 6 orders as completed so Recent Orders exceeds 5 items,
          // leaving the latest 2 orders In Process.
          if (i < 6) {
            await state.markOrderAsReceived(order.id);
          }
        }
        expect(state.activeOrders, hasLength(2));
        expect(state.completedOrders, hasLength(6));

        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp(
            theme: CafeTheme.lightTheme,
            home: OrdersScreen(state: state),
          ),
        );
        await tester.pumpAndSettle();

        // Dedicated OrdersScreen displays both sections and all 6 recent orders
        expect(find.text('My Orders'), findsOneWidget);
        expect(find.text('In Process'), findsOneWidget);
        expect(find.text('Recent Orders'), findsOneWidget);
        expect(find.text('Order #1055 • 1 item'), findsOneWidget);

        final oldestOrder = find.text('Order #1048 • 1 item');
        await tester.ensureVisible(oldestOrder);
        await tester.pumpAndSettle();
        expect(oldestOrder, findsOneWidget);

        await tester.tap(oldestOrder);
        await tester.pumpAndSettle();
        expect(find.text('Order #1048'), findsOneWidget);
      } finally {
        state.dispose();
      }
    },
  );

  testWidgets(
    'OrdersScreen displays clean empty state when user has no orders yet',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      addTearDown(state.dispose);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: CafeTheme.lightTheme,
          home: OrdersScreen(state: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Orders'), findsOneWidget);
      expect(find.text('No orders yet'), findsOneWidget);
      expect(find.text('Browse Menu'), findsOneWidget);
    },
  );

  testWidgets(
    'Orders progress automatically to Ready in background even while on other screens',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const CafeApp(
          splashDelay: Duration(milliseconds: 20),
          orderStatusStepDuration: Duration(seconds: 5),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      // Sign up & place order
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Hem Eamsocheat',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'hem@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await tester.tap(find.text('Create Account').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Double Shot Flat White'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to Cart • \$4.25'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Cart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Proceed to Checkout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Place Order • \$4.25'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      // Leave OrderConfirmationScreen immediately before 5s timer ticks
      expect(find.text('Order #1048'), findsOneWidget);
      await tester.tap(find.text('Back to Home Menu'));
      await tester.pumpAndSettle();

      // Open My Orders screen -> starts at Placed (0%)
      await tester.tap(find.text('My Orders'));
      await tester.pumpAndSettle();
      expect(find.text('In Process'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);

      // Step 1 ticks while on OrdersScreen -> Preparing (70%)
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.text('70%'), findsOneWidget);

      // Return to Home Menu -> Step 2 ticks while on Home Menu -> Ready for Pickup
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.text('Order #1048 • Ready for Pickup'), findsOneWidget);
    },
  );

  testWidgets(
    'OrderConfirmationScreen shows 0% while Placed, 70% while Preparing, and 100% when Ready/Completed',
    (tester) async {
      final state = CafeAppState(
        storage: LocalStorage(),
        orderStatusStepDuration: const Duration(seconds: 5),
      );
      addTearDown(state.dispose);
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
          theme: CafeTheme.lightTheme,
          home: OrderConfirmationScreen(state: state, order: order),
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

      // Completed -> cancel keeps Ready, confirm completes order and stays 100%
      await tester.tap(find.text('Mark as Received'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('READY FOR PICKUP ☕'), findsOneWidget);

      await tester.tap(find.text('Mark as Received'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('ORDER COMPLETED ✓'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    },
  );

  testWidgets(
    'AuthScreen verifies local Sign Up password on Login and rejects wrong credentials',
    (tester) async {
      final localStorage = LocalStorage();
      final state = CafeAppState(storage: localStorage);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: CafeTheme.lightTheme,
          home: AuthScreen(state: state),
        ),
      );

      // Login before any Sign Up is rejected
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'hem@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.tap(find.text('Login').last);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No local account found on this device. Please Sign Up first.',
        ),
        findsOneWidget,
      );
      expect(state.isLoggedIn, isFalse);

      // Switching to Sign Up does NOT carry over email/password typed in Login
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(1))
            .controller
            ?.text,
        isEmpty,
      );
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(2))
            .controller
            ?.text,
        isEmpty,
      );
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Hem Eamsocheat',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'hem@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await tester.tap(find.text('Create Account').last);
      await tester.pumpAndSettle();

      expect(state.isLoggedIn, isTrue);
      expect(find.text('Hem 👋'), findsOneWidget);

      final rawStored = await SharedPreferencesAsync().getString(
        LocalStorage.storageKey,
      );
      expect(rawStored, isNotNull);
      expect(rawStored, isNot(contains('secret123')));

      // Logout and return to a freshly mounted AuthScreen
      await state.logout();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(
          theme: CafeTheme.lightTheme,
          home: AuthScreen(state: state),
        ),
      );
      await tester.pumpAndSettle();

      // Wrong password must NOT log in
      await tester.enterText(find.byType(TextFormField).at(1), 'wrong999');
      await tester.tap(find.text('Login').last);
      await tester.pumpAndSettle();

      expect(find.text('Incorrect email or password.'), findsOneWidget);
      expect(state.isLoggedIn, isFalse);
      expect(find.text('Welcome Back'), findsOneWidget);

      // Wrong email with correct password must NOT log in
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'other@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.tap(find.text('Login').last);
      await tester.pumpAndSettle();

      expect(find.text('Incorrect email or password.'), findsOneWidget);
      expect(state.isLoggedIn, isFalse);

      // Correct email (case-insensitive) + correct password logs in
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'HEM@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.tap(find.text('Login').last);
      await tester.pumpAndSettle();

      expect(state.isLoggedIn, isTrue);
      expect(find.text('Hem 👋'), findsOneWidget);
    },
  );

  testWidgets(
    'AuthScreen prompts legacy profile without saved password to Sign Up without losing data',
    (tester) async {
      final state = CafeAppState(
        storage: LocalStorage(),
        initialData: CafeDataSnapshot(
          hasSeenOnboarding: true,
          isLoggedIn: false,
          profile: const UserProfile(
            name: 'Hem Eamsocheat',
            email: 'hem@cafeapp.app',
          ),
          favoriteDrinkIds: [MockDrinks.items.first.id],
        ),
      );

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: CafeTheme.lightTheme,
          home: AuthScreen(state: state),
        ),
      );

      await tester.enterText(find.byType(TextFormField).at(1), 'anypass1');
      await tester.tap(find.text('Login').last);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No password is saved for this local account yet. Please Sign Up to set one.',
        ),
        findsOneWidget,
      );
      expect(state.isLoggedIn, isFalse);

      // Switching to Sign Up starts blank and sets the password while preserving saved favorites
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Hem Eamsocheat',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'hem@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'newpass1');
      await tester.tap(find.text('Create Account').last);
      await tester.pumpAndSettle();

      expect(state.isLoggedIn, isTrue);
      expect(state.favoriteDrinkIds, {MockDrinks.items.first.id});
    },
  );

  testWidgets(
    'Profile saves Sex, Phone Number, and Email with validation and keeps password login working',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      try {
        await state.signUp(
          name: 'Hem Eamsocheat',
          email: 'hem@cafeapp.app',
          password: 'secret123',
        );

        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp(
            theme: CafeTheme.lightTheme,
            home: ProfileSettingsScreen(state: state),
          ),
        );
        await tester.pumpAndSettle();

        // Invalid phone number is rejected
        await tester.enterText(find.byType(TextField).at(1), '123');
        await tester.ensureVisible(find.text('Save Changes'));
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();
        expect(
          find.text('Enter a valid phone number (at least 8 digits)'),
          findsOneWidget,
        );

        // Invalid email is rejected
        await tester.enterText(find.byType(TextField).at(1), '012 345 678');
        await tester.enterText(find.byType(TextField).at(2), 'not-an-email');
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();
        expect(find.text('Enter a valid email address'), findsOneWidget);

        // Valid Sex, Phone Number, and updated Email prompt confirmation
        await tester.tap(find.text('Female'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField).at(2),
          'updated@cafeapp.app',
        );
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();
        expect(find.text('Save your updated profile details?'), findsOneWidget);

        // Cancel leaves saved profile unchanged
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(state.profile.email, 'hem@cafeapp.app');

        // Confirm saves updated profile
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(state.profile.sex, 'Female');
        expect(state.profile.phone, '012 345 678');
        expect(state.profile.email, 'updated@cafeapp.app');

        // Updated email still authenticates with the saved local password
        await state.logout();
        await state.login(email: 'updated@cafeapp.app', password: 'secret123');
        expect(state.isLoggedIn, isTrue);
      } finally {
        state.dispose();
      }
    },
  );

  testWidgets(
    'CartScreen confirms before removing an item via close icon or decrementing from 1',
    (tester) async {
      final state = CafeAppState(storage: LocalStorage());
      try {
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
            theme: CafeTheme.lightTheme,
            home: CartScreen(state: state),
          ),
        );
        await tester.pumpAndSettle();

        // Tapping close icon opens Remove Item dialog; Cancel keeps item
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Remove Item'), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(state.cartItems, hasLength(1));

        // Decrementing quantity 1 -> 0 also asks confirmation; Confirm removes item
        await tester.tap(find.byIcon(Icons.remove_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Remove Item'), findsOneWidget);
        await tester.tap(find.text('Remove'));
        await tester.pumpAndSettle();

        expect(state.isCartEmpty, isTrue);
        expect(find.text('Your cart is empty'), findsOneWidget);
      } finally {
        state.dispose();
      }
    },
  );
}
