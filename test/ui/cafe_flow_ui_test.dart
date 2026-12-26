import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/main.dart';
import 'package:cafe_app/state/cafe_app_state.dart';
import 'package:cafe_app/storage/local_storage.dart';
import 'package:cafe_app/ui/screens/order_confirmation_screen.dart';
import 'package:cafe_app/ui/theme/cafe_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _startApp(
  WidgetTester tester, {
  Size surfaceSize = const Size(390, 844),
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    const CafeApp(splashDelay: Duration(milliseconds: 20)),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

Future<void> _restartApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    const CafeApp(splashDelay: Duration(milliseconds: 20)),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets(
    'full pickup ordering flow, confirmation dialogs, and persistence across restart',
    (tester) async {
      await _startApp(tester);

      // Onboarding -> Auth
      await _tap(tester, 'Skip');
      await _tap(tester, 'Sign Up');
      await tester.enterText(find.byType(TextFormField).at(0), 'Dara Sok');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'dara@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await _tap(tester, 'Create Account');

      // Home Menu
      expect(find.text('Dara 👋'), findsOneWidget);

      // Open Profile & verify pickup-only UI
      await _tap(tester, 'Profile');
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Profile & Settings'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open a drink, favorite it, and add to cart
      await _tap(tester, 'Double Shot Flat White');
      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();
      await _tap(tester, 'Add to Cart • \$4.25');

      // Go to Cart -> Checkout (pickup only)
      await _tap(tester, 'View Cart');
      expect(find.text('Shopping Cart'), findsOneWidget);
      await _tap(tester, 'Proceed to Checkout');
      expect(find.text('Cafe App Pickup Counter'), findsOneWidget);

      // Place pickup order (Cash only) with confirmation dialog
      expect(find.text('Cash'), findsOneWidget);
      await _tap(tester, 'Place Order • \$4.25');
      await _tap(tester, 'Confirm');

      // Order Confirmation -> Mark as Received with confirmation dialog
      expect(find.text('Order #1048'), findsOneWidget);
      await _tap(tester, 'Mark as Received');
      await _tap(tester, 'Confirm');
      expect(find.text('Order Received & Completed'), findsOneWidget);

      // Restart app and confirm cart is empty while login, favorites, and order persist
      await _restartApp(tester);
      expect(find.text('Dara 👋'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Your cart is empty'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await _tap(tester, 'Favorites');
      expect(find.text('Double Shot Flat White'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await _tap(tester, 'My Orders');
      expect(find.text('Recent Orders'), findsOneWidget);
      expect(find.text('Order #1048 • 1 item'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await _tap(tester, 'Profile');
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Orders'), findsNothing);

      // Logout confirmation dialog: cancel keeps user on profile, confirm logs out
      await _tap(tester, 'Log Out');
      expect(
        find.text('Are you sure you want to log out of this account?'),
        findsOneWidget,
      );
      await _tap(tester, 'Cancel');
      expect(find.text('Profile'), findsOneWidget);

      await _tap(tester, 'Log Out');
      await _tap(tester, 'Log Out');
      expect(find.text('Welcome Back'), findsOneWidget);
    },
  );

  testWidgets('user can place a second order while the first is still active', (
    tester,
  ) async {
    await _startApp(tester);
    await _tap(tester, 'Skip');
    await _tap(tester, 'Sign Up');
    await tester.enterText(find.byType(TextFormField).at(0), 'Hem Eamsocheat');
    await tester.enterText(find.byType(TextFormField).at(1), 'hem@cafeapp.app');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await _tap(tester, 'Create Account');

    // Place first order (#1048) and return to menu without marking received
    await _tap(tester, 'Double Shot Flat White');
    await _tap(tester, 'Add to Cart • \$4.25');
    await _tap(tester, 'View Cart');
    await _tap(tester, 'Proceed to Checkout');
    await _tap(tester, 'Place Order • \$4.25');
    await _tap(tester, 'Confirm');
    expect(find.text('Order #1048'), findsOneWidget);
    await _tap(tester, 'Back to Home Menu');

    // Place second order (#1049) while #1048 is still active
    await _tap(tester, 'Caramel Macchiato');
    await _tap(tester, 'Add to Cart • \$4.75');
    await _tap(tester, 'View Cart');
    await _tap(tester, 'Proceed to Checkout');
    await _tap(tester, 'Place Order • \$4.75');
    await _tap(tester, 'Confirm');
    expect(find.text('Order #1049'), findsOneWidget);
    await _tap(tester, 'Back to Home Menu');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();

    // Home banner shows "2 Active Orders" and opens My Orders screen
    expect(find.text('2 Active Orders'), findsOneWidget);
    await _tap(tester, '2 Active Orders');
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('In Process'), findsOneWidget);
    expect(find.text('Order #1048 • 1 item'), findsOneWidget);
    expect(find.text('Order #1049 • 1 item'), findsOneWidget);

    await _tap(tester, 'Order #1048 • 1 item');
    expect(find.text('Order #1048'), findsOneWidget);
  });

  testWidgets(
    'auth validation, search/category filters, customization, cart clear, and profile edit work',
    (tester) async {
      await _startApp(tester);
      await _tap(tester, 'Skip');
      await _tap(tester, 'Sign Up');

      // Submit invalid form
      await tester.enterText(find.byType(TextFormField).at(0), 'A');
      await tester.enterText(find.byType(TextFormField).at(1), 'invalid@');
      await tester.enterText(find.byType(TextFormField).at(2), '123');
      await _tap(tester, 'Create Account');

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );

      // Submit valid credentials
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Hem Eamsocheat',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'hem@cafeapp.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await _tap(tester, 'Create Account');

      // Scroll category strip into view on 390px width and filter by Matcha
      await tester.drag(find.byType(ListView).first, const Offset(-200, 0));
      await tester.pumpAndSettle();
      await _tap(tester, 'Matcha');
      expect(find.text('Ceremonial Uji Matcha'), findsOneWidget);
      expect(find.text('Double Shot Flat White'), findsNothing);

      // Search inside Matcha
      await tester.enterText(find.byType(TextField), 'Strawberry');
      await tester.pumpAndSettle();
      expect(find.text('Strawberry Matcha Cloud'), findsOneWidget);
      expect(find.text('Ceremonial Uji Matcha'), findsNothing);

      // Open drink, customize Size L (+$1.00) + Oat Milk (+$0.50) + Qty 2
      await _tap(tester, 'Strawberry Matcha Cloud');
      await _tap(tester, 'L (+\$1.00)');
      await _tap(tester, '25%');
      await _tap(tester, 'Less Ice');
      await _tap(tester, 'Oat Milk');
      await tester.ensureVisible(find.byIcon(Icons.add_rounded));
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      // ($5.10 + $1.00 + $0.50) * 2 = $13.20
      await _tap(tester, 'Add to Cart • \$13.20');
      await _tap(tester, 'View Cart');
      expect(find.text('\$13.20'), findsWidgets);

      // Clear cart with confirmation dialog
      await _tap(tester, 'Clear');
      expect(
        find.text('Remove all items from your shopping cart?'),
        findsOneWidget,
      );
      await _tap(tester, 'Clear');
      expect(find.text('Your cart is empty'), findsOneWidget);
      await _tap(tester, 'Browse Menu');

      // Edit profile account details and confirm persistence across restart
      await _tap(tester, 'Profile');
      await tester.enterText(find.byType(TextField).at(0), 'Socheat Hem');
      await _tap(tester, 'Male');
      await tester.enterText(find.byType(TextField).at(1), '012 345 678');
      await tester.enterText(
        find.byType(TextField).at(2),
        'socheat@cafeapp.app',
      );
      await _tap(tester, 'Save Changes');
      await _tap(tester, 'Save');
      await _restartApp(tester);
      expect(find.text('Socheat 👋'), findsOneWidget);
      await _tap(tester, 'Profile');
      expect(find.text('socheat@cafeapp.app'), findsWidgets);
      expect(find.text('012 345 678'), findsOneWidget);
    },
  );

  testWidgets('order tracking timer progresses Placed -> Preparing -> Ready', (
    tester,
  ) async {
    final state = CafeAppState(
      storage: LocalStorage(),
      orderStatusStepDuration: const Duration(seconds: 1),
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

    expect(find.text('ORDER RECEIVED ☕'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('PREPARING YOUR ORDER ☕'), findsOneWidget);
    expect(find.text('70%'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('READY FOR PICKUP ☕'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await _tap(tester, 'Mark as Received');
    await _tap(tester, 'Confirm');
    expect(find.text('ORDER COMPLETED ✓'), findsOneWidget);
  });

  testWidgets('wide web desktop layout renders Home Menu without overflow', (
    tester,
  ) async {
    await _startApp(tester, surfaceSize: const Size(1280, 800));
    await _tap(tester, 'Skip');
    await _tap(tester, 'Sign Up');
    await tester.enterText(find.byType(TextFormField).at(0), 'Hem Eamsocheat');
    await tester.enterText(find.byType(TextFormField).at(1), 'hem@cafeapp.app');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await _tap(tester, 'Create Account');

    expect(find.text('Hem 👋'), findsOneWidget);
    expect(find.text('Featured Items'), findsOneWidget);
    expect(find.text('Double Shot Flat White'), findsOneWidget);
  });
}
