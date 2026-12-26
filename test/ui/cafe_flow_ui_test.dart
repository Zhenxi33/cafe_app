import 'package:cafe_app/main.dart';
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

Future<void> _startApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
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
        'dara@cafebliss.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await _tap(tester, 'Create Account');

      // Home Menu
      expect(find.text('Dara 👋'), findsOneWidget);

      // Open Profile & verify pickup-only UI
      await _tap(tester, 'Profile');
      expect(find.text('Profile & Settings'), findsOneWidget);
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
      expect(find.text('Cafe Bliss Pickup Counter'), findsOneWidget);

      // Place pickup order (Cash only)
      expect(find.text('Cash'), findsOneWidget);
      await _tap(tester, 'Place Order • \$4.25');

      // Order Confirmation -> Mark as Received
      expect(find.text('Order #1048'), findsOneWidget);
      await _tap(tester, 'Mark as Received');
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

      await _tap(tester, 'Profile');
      expect(find.text('Order #1048 • 1 items'), findsOneWidget);

      // Logout confirmation dialog: cancel keeps user on profile, confirm logs out
      await _tap(tester, 'Log Out');
      expect(
        find.text('Are you sure you want to log out of this account?'),
        findsOneWidget,
      );
      await _tap(tester, 'Cancel');
      expect(find.text('Profile & Settings'), findsOneWidget);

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
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'hem@cafebliss.app',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await _tap(tester, 'Create Account');

    // Place first order (#1048) and return to menu without marking received
    await _tap(tester, 'Double Shot Flat White');
    await _tap(tester, 'Add to Cart • \$4.25');
    await _tap(tester, 'View Cart');
    await _tap(tester, 'Proceed to Checkout');
    await _tap(tester, 'Place Order • \$4.25');
    expect(find.text('Order #1048'), findsOneWidget);
    await _tap(tester, 'Back to Home Menu');

    // Place second order (#1049) while #1048 is still active
    await _tap(tester, 'Caramel Macchiato');
    await _tap(tester, 'Add to Cart • \$4.75');
    await _tap(tester, 'View Cart');
    await _tap(tester, 'Proceed to Checkout');
    await _tap(tester, 'Place Order • \$4.75');
    expect(find.text('Order #1049'), findsOneWidget);
    await _tap(tester, 'Back to Home Menu');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();

    // Home banner shows "2 Active Orders" and lets user pick either order
    expect(find.text('2 Active Orders'), findsOneWidget);
    await _tap(tester, '2 Active Orders');
    expect(find.text('Active Orders (2)'), findsOneWidget);
    expect(find.text('Order #1048 • 1 items'), findsOneWidget);
    expect(find.text('Order #1049 • 1 items'), findsOneWidget);

    await _tap(tester, 'Order #1048 • 1 items');
    expect(find.text('Order #1048'), findsOneWidget);
  });
}
