import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Centralized, structured logging utility across the application.
/// Replaces arbitrary debugPrint and silent swallow catches with contextual,
/// leveled logging that preserves tags, errors, and stack traces.
enum AppLogLevel { debug, info, warning, error }

class AppLogger {
  AppLogger._();

  /// Logs detailed debugging information, active only during development.
  static void debug(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(AppLogLevel.debug, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Logs informational events (e.g. initialization milestones, successful syncs).
  static void info(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(AppLogLevel.info, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Logs recoverable anomalies, degraded fallbacks, or non-fatal exceptions.
  static void warning(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(AppLogLevel.warning, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Logs critical errors, unhandled exceptions, and fatal operations.
  static void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(AppLogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  static void _log(
    AppLogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    try {
      if (!kDebugMode && level == AppLogLevel.debug) return;

      final name = tag != null ? 'HabitTracker.$tag' : 'HabitTracker';
      final int developerLevel = switch (level) {
        AppLogLevel.debug => 500,
        AppLogLevel.info => 800,
        AppLogLevel.warning => 900,
        AppLogLevel.error => 1000,
      };

      final prefix = switch (level) {
        AppLogLevel.debug => '🔍 [DEBUG]',
        AppLogLevel.info => 'ℹ️ [INFO]',
        AppLogLevel.warning => '⚠️ [WARNING]',
        AppLogLevel.error => '❌ [ERROR]',
      };

      final formattedTag = tag != null ? '[$tag] ' : '';
      final fullMessage = '$prefix $formattedTag$message';

      developer.log(
        fullMessage,
        name: name,
        level: developerLevel,
        error: error,
        stackTrace: stackTrace,
      );

      if (kDebugMode) {
        debugPrint(fullMessage);
        if (error != null) {
          debugPrint('   ↳ Error: $error');
        }
        if (stackTrace != null && (level == AppLogLevel.error || level == AppLogLevel.warning)) {
          debugPrint('   ↳ StackTrace: $stackTrace');
        }
      }
    } catch (_) {
      // Diagnostic logging itself must never throw or disrupt application flow
    }
  }
}
