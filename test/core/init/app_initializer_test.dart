import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/contracts/habit_facade_contract.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/init/app_initializer.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FlutterExceptionHandler? originalFlutterError;
  late ErrorWidgetBuilder originalErrorWidgetBuilder;

  setUp(() {
    originalFlutterError = FlutterError.onError;
    originalErrorWidgetBuilder = ErrorWidget.builder;
  });

  tearDown(() {
    FlutterError.onError = originalFlutterError;
    ErrorWidget.builder = originalErrorWidgetBuilder;
    resetHabitFacadeFactoryForTesting();
  });

  group('AppInitializer Global Error Handlers', () {
    test('setupGlobalErrorHandlers configures framework error hooks', () {
      AppInitializer.setupGlobalErrorHandlers();

      expect(FlutterError.onError, isNotNull);
      expect(PlatformDispatcher.instance.onError, isNotNull);
      expect(ErrorWidget.builder, isNotNull);
    });

    test('PlatformDispatcher.instance.onError handles uncaught errors gracefully', () {
      AppInitializer.setupGlobalErrorHandlers();

      final handled = PlatformDispatcher.instance.onError!(
        Exception('Uncaught platform error'),
        StackTrace.current,
      );

      expect(handled, isTrue);
    });

    test('ErrorWidget.builder returns non-null fallback widget', () {
      AppInitializer.setupGlobalErrorHandlers();

      final widget = ErrorWidget.builder(
        FlutterErrorDetails(
          exception: Exception('Widget build exploded'),
          stack: StackTrace.current,
        ),
      );

      expect(widget, isNotNull);
    });
  });

  group('AppInitializer.init', () {
    test('initializes database and storage singletons', () async {
      final memDb = AppDatabase(NativeDatabase.memory());

      await AppInitializer.init(customDatabase: memDb);

      expect(AppInitializer.database, isNotNull);
      expect(AppInitializer.keyValueStorage, isNotNull);
      expect(AppInitializer.themeStorage, isNotNull);
      expect(AppInitializer.settingsStorage, isNotNull);
      expect(AppInitializer.langStorage, isNotNull);

      await memDb.close();
    });

    test('throws UnknownException on fatal initialization failure', () async {
      final memDb = AppDatabase(NativeDatabase.memory());

      expect(
        () => AppInitializer.init(
          customDatabase: memDb,
          onInitHook: () async => throw StateError('Simulated crash during init'),
        ),
        throwsA(isA<UnknownException>()),
      );

      await memDb.close();
    });
  });
}
