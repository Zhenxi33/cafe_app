import 'package:cafe_app/data/mock_drinks.dart';
import 'package:cafe_app/main.dart';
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

  test('queued writes after a failed save are preserved in order', () async {
    final localStorage = LocalStorage();
    final state = CafeAppState(storage: localStorage);

    storage.failNextWrite = true;
    final first = state.toggleFavorite(MockDrinks.items[0].id);
    final second = state.toggleFavorite(MockDrinks.items[1].id);

    await expectLater(first, throwsA(isA<StorageException>()));
    await second;

    expect(state.favoriteDrinkIds, {MockDrinks.items[1].id});

    final reloaded = await localStorage.load();
    expect(reloaded, isNotNull);
    expect(reloaded!.favoriteDrinkIds, [MockDrinks.items[1].id]);
  });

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

    expect(find.text('[ RETRY ]'), findsOneWidget);
    expect(
      find.text('Your saved data could not be read. Nothing was deleted.'),
      findsOneWidget,
    );

    final prefs = SharedPreferencesAsync();
    expect(await prefs.getString(LocalStorage.storageKey), '{not valid json');

    await prefs.remove(LocalStorage.storageKey);
    await tester.tap(find.text('[ RETRY ]'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text('[ SKIP ONBOARDING ]'), findsOneWidget);
  });
}
