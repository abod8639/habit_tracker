import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import '../utils/app_logger.dart';
import 'package:habit_tracker/core/services/fcm_service.dart';
import 'package:habit_tracker/core/services/firestore_service.dart';
import 'package:habit_tracker/core/services/notification_service.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/features/home/data/facade/habit_facade_impl.dart';
import 'package:habit_tracker/features/setting/data/datasources/lang_storage.dart';
import 'package:habit_tracker/features/setting/data/datasources/settings_storage.dart';
import 'package:habit_tracker/features/theme/data/datasources/theme_storage.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Centralized application bootstrap and infrastructure initializer.
class AppInitializer {
  AppInitializer._();

  static FirestoreService? firestoreService;
  static late ThemeStorageService themeStorage;
  static late SettingsStorage settingsStorage;
  static late LangStorage langStorage;
  static late AppDatabase database;
  static late KeyValueStorage keyValueStorage;
  static NotificationService? notificationService;
  static FcmService? fcmService;

  /// Configures global framework and platform error handlers.
  static void setupGlobalErrorHandlers() {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      AppLogger.error(
        'Flutter framework error: ${details.exceptionAsString()}',
        tag: 'GlobalErrorHandler',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      AppLogger.error(
        'Platform asynchronous error: $error',
        tag: 'GlobalErrorHandler',
        error: error,
        stackTrace: stack,
      );
      return true; // Marked as handled
    };

    ErrorWidget.builder = (FlutterErrorDetails details) {
      if (kReleaseMode) {
        return const Material(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'An unexpected error occurred.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }
      return ErrorWidget(details.exception);
    };
  }

  /// Initializes SQLite database, key-value storage, environment variables,
  /// core infrastructure services, and localization.
  static Future<void> init({
    AppDatabase? customDatabase,
    FirestoreService? customFirestoreService,
    NotificationService? customNotificationService,
    FcmService? customFcmService,
    @visibleForTesting Future<void> Function()? onInitHook,
  }) async {
    setupGlobalErrorHandlers();

    try {
      if (onInitHook != null) {
        await onInitHook();
      }

      // 1. Initialize SQLite Drift Database
      database = customDatabase ?? AppDatabase();

      // 2. Initialize in-memory cached Key-Value storage backed by SQLite
      keyValueStorage = KeyValueStorage(database);
      await keyValueStorage.init();

      // 3. Initialize storage services
      themeStorage = ThemeStorageService(keyValueStorage);
      settingsStorage = SettingsStorage(keyValueStorage);
      langStorage = LangStorage(keyValueStorage);

      // 4. Register cross-feature contracts
      HabitFacadeImpl.register();

      // 5. Load Environment variables (checks .env then fallback assets/env)
      try {
        await dotenv.load(fileName: '.env');
      } catch (_) {
        try {
          await dotenv.load(fileName: 'assets/env');
        } catch (e, st) {
          AppLogger.info(
            '.env file not found or failed to load; using system environment variables: $e',
            tag: 'AppInitializer',
            error: e,
            stackTrace: st,
          );
        }
      }

      // 6. Initialize independent infrastructure services safely
      try {
        firestoreService = customFirestoreService ?? FirestoreService();
      } catch (e, st) {
        AppLogger.warning(
          'FirestoreService could not be initialized: $e',
          tag: 'AppInitializer',
          error: e,
          stackTrace: st,
        );
      }

      try {
        notificationService = customNotificationService ?? NotificationService();
      } catch (e, st) {
        AppLogger.warning(
          'NotificationService could not be initialized: $e',
          tag: 'AppInitializer',
          error: e,
          stackTrace: st,
        );
      }

      try {
        fcmService = customFcmService ?? FcmService();
      } catch (e, st) {
        AppLogger.warning(
          'FcmService could not be initialized: $e',
          tag: 'AppInitializer',
          error: e,
          stackTrace: st,
        );
      }

      // Launch async platform services in background without blocking runApp() or delaying first frame render
      unawaited(_initBackgroundServices());

      // 7. Initialize Localization so S.current is never null on startup or hot restart
      try {
        await initializeDateFormatting();
        final langCode = langStorage.getCurrentLanguage();
        Locale initialLocale;
        if (langCode == 'ar') {
          initialLocale = const Locale('ar');
        } else if (langCode == 'en') {
          initialLocale = const Locale('en');
        } else {
          final deviceLocale = PlatformDispatcher.instance.locale;
          initialLocale = deviceLocale.languageCode == 'ar'
              ? const Locale('ar')
              : const Locale('en');
        }
        await S.load(initialLocale);
      } catch (e, st) {
        AppLogger.warning(
          'Localization initialization error, attempting English fallback: $e',
          tag: 'AppInitializer',
          error: e,
          stackTrace: st,
        );
        try {
          await S.load(const Locale('en'));
        } catch (_) {
          // Graceful fallback: allow bootstrap to proceed even if S.load fails
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error(
        'FATAL initialization error: $e',
        tag: 'AppInitializer',
        error: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(
        UnknownException('FATAL initialization error: $e', e, stackTrace),
        stackTrace,
      );
    }
  }

  /// Initializes background services (Notifications, FCM) asynchronously
  /// without blocking the UI main thread during app bootstrap.
  static Future<void> _initBackgroundServices() async {
    try {
      await Future.wait([
        () async {
          try {
            await notificationService?.init();
          } catch (e, st) {
            AppLogger.warning(
              'NotificationService initialization error: $e',
              tag: 'AppInitializer',
              error: e,
              stackTrace: st,
            );
          }
        }(),
        () async {
          try {
            await fcmService?.init();
          } catch (e, st) {
            AppLogger.warning(
              'FcmService initialization error: $e',
              tag: 'AppInitializer',
              error: e,
              stackTrace: st,
            );
          }
        }(),
      ]);
    } catch (e, st) {
      AppLogger.warning(
        'Background services initialization error: $e',
        tag: 'AppInitializer',
        error: e,
        stackTrace: st,
      );
    }
  }
}
