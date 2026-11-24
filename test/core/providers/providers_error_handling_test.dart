import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/providers/app_provider_observer.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/providers/time_validation_provider.dart';
import 'package:habit_tracker/core/services/time_validation_service.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';

class _FakeFailingTimeValidationService implements TimeValidationService {
  @override
  Future<TimeValidationResult> validateTime() async {
    throw Exception('Simulated NTP network timeout');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppProviderObserver', () {
    test('providerDidFail handles provider error gracefully', () {
      const observer = AppProviderObserver();
      final container = ProviderContainer(observers: [observer]);
      addTearDown(container.dispose);

      final failingProvider = Provider<int>((ref) {
        throw StateError('Simulated provider failure');
      });

      expect(() => container.read(failingProvider), throwsA(isA<ProviderException>()));
    });
  });

  group('TimeValidationNotifier Error Handling', () {
    test('recovers gracefully to safe untampered state when service throws', () async {
      final container = ProviderContainer(
        overrides: [
          timeValidationServiceProvider.overrideWithValue(
            _FakeFailingTimeValidationService(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(timeValidationNotifierProvider.notifier);
      final result = await notifier.validate();

      expect(result.isTampered, isFalse);

      final state = container.read(timeValidationNotifierProvider);
      expect(state.isValidating, isFalse);
      expect(state.isTampered, isFalse);
      expect(state.reason, contains('Simulated NTP network timeout'));
    });

    test('respects disposal safety without throwing StateError', () async {
      final container = ProviderContainer(
        overrides: [
          timeValidationServiceProvider.overrideWithValue(
            _FakeFailingTimeValidationService(),
          ),
        ],
      );

      final notifier = container.read(timeValidationNotifierProvider.notifier);
      container.dispose();

      // Calling validate after disposal should safely return without throwing
      final result = await notifier.validate();
      expect(result.isTampered, isFalse);
    });
  });

  group('Core Fallback Providers', () {
    test('fallback providers initialize without crashing', () {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          keyValueStorageProvider.overrideWithValue(KeyValueStorage(db)),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      expect(container.read(keyValueStorageProvider), isNotNull);
      expect(container.read(themeStorageServiceProvider), isNotNull);
      expect(container.read(settingsStorageServiceProvider), isNotNull);
      expect(container.read(langStorageServiceProvider), isNotNull);
    });

    test('httpClientProvider creates client and registers onDispose', () {
      final container = ProviderContainer();
      final client = container.read(httpClientProvider);
      expect(client, isNotNull);
      expect(() => container.dispose(), returnsNormally);
    });
  });
}
