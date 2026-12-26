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
      await _tap(tester, '[ SKIP ONBOARDING ]');
      await _tap(tester, 'SIGN UP');
      await tester.enterText(find.byType(TextFormField).at(0), 'Dara Sok');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'dara@cafebliss.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await _tap(tester, '[ CREATE ACCOUNT ]');

      // Home Menu
      expect(find.text('HEY DARA!'), findsOneWidget);

      // Open Profile & verify no Dark Mode, no Clear Cache, and no Delivery Address
      await _tap(tester, 'PROFILE');
      expect(find.text('DARK MODE'), findsNothing);
      expect(find.text('CLEAR LOCAL CACHE'), findsNothing);
      expect(find.text('DELIVERY ADDRESS'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open a drink, favorite it, and add to cart
      await _tap(tester, 'Double Shot Flat White');
      await tester.tap(find.byIcon(Icons.favorite_border_sharp));
      await tester.pumpAndSettle();
      await _tap(tester, '[ ADD TO CART • \$4.25 ]');

      // Go to Cart -> Checkout (pickup only)
      await _tap(tester, 'VIEW CART');
      expect(find.text('SHOPPING CART'), findsOneWidget);
      await _tap(tester, '[ PROCEED TO CHECKOUT ]');
      expect(find.text('CAFE BLISS PICKUP COUNTER'), findsOneWidget);

      // Place pickup order
      await _tap(tester, '[ PLACE ORDER • \$4.25 ]');

      // Order Confirmation -> Mark as Received
      expect(find.text('[ ORDER #1048 ]'), findsOneWidget);
      await _tap(tester, '[ MARK AS RECEIVED ]');
      expect(find.text('[ ORDER RECEIVED & COMPLETED ]'), findsOneWidget);

      // Restart app and confirm persisted login, favorites, and order
      await _restartApp(tester);
      expect(find.text('HEY DARA!'), findsOneWidget);

      await _tap(tester, 'SAVED');
      expect(find.text('Double Shot Flat White'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await _tap(tester, 'PROFILE');
      expect(find.text('ORDER #1048 • 1 ITEMS'), findsOneWidget);

      // Logout confirmation dialog: cancel keeps user on profile, confirm logs out
      await _tap(tester, '[ LOG OUT ]');
      expect(
        find.text('Are you sure you want to log out of this account?'),
        findsOneWidget,
      );
      await _tap(tester, '[ CANCEL ]');
      expect(find.text('PROFILE & SETTINGS'), findsOneWidget);

      await _tap(tester, '[ LOG OUT ]');
      await _tap(tester, '[ LOG OUT ]');
      expect(find.text('MEMBER LOGIN'), findsOneWidget);
    },
  );
}
