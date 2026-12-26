import 'package:cafe_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('CafeApp displays Cafe Bliss splash and routes to Onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CafeApp(splashDelay: Duration(milliseconds: 50)),
    );

    expect(find.text('Cafe Bliss'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Craft Your\nPerfect Brew.'), findsOneWidget);
  });
}
