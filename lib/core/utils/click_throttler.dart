import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';

/// Throttles rapid invocation of user actions to prevent duplicate execution.
///
/// Uses timestamp comparison rather than long-lived [Timer]s so widgets
/// disposed immediately after a tap never leave pending timers behind.
class ClickThrottler {
  final Duration duration;
  bool _isProcessing = false;
  DateTime? _lastExecutedAt;

  ClickThrottler({this.duration = const Duration(milliseconds: 600)}) {
    if (duration <= Duration.zero) {
      throw ArgumentError.value(
        duration,
        'duration',
        'ClickThrottler duration must be strictly positive',
      );
    }
  }

  bool get isProcessing {
    if (_isProcessing) return true;
    final last = _lastExecutedAt;
    if (last == null) return false;
    return DateTime.now().difference(last) < duration;
  }

  /// Runs [action] synchronously if not currently throttled.
  void run(VoidCallback action) {
    if (isProcessing) return;

    _isProcessing = true;
    try {
      action();
    } catch (e, st) {
      AppLogger.error(
        'Error occurred in throttled action: $e',
        tag: 'ClickThrottler',
        error: e,
        stackTrace: st,
      );
      rethrow;
    } finally {
      _lastExecutedAt = DateTime.now();
      _isProcessing = false;
    }
  }

  /// Runs [asyncAction] if not currently in-flight or within cooldown.
  Future<void> runAsync(Future<void> Function() asyncAction) async {
    if (isProcessing) return;

    _isProcessing = true;
    try {
      await asyncAction();
    } catch (e, st) {
      AppLogger.error(
        'Error occurred in throttled async action: $e',
        tag: 'ClickThrottler',
        error: e,
        stackTrace: st,
      );
      rethrow;
    } finally {
      _lastExecutedAt = DateTime.now();
      _isProcessing = false;
    }
  }

  void reset() {
    _lastExecutedAt = null;
    _isProcessing = false;
  }

  void dispose() {
    reset();
  }
}

extension ClickThrottlerExtension on VoidCallback {
  VoidCallback throttle([
    Duration duration = const Duration(milliseconds: 600),
  ]) {
    final throttler = ClickThrottler(duration: duration);
    return () => throttler.run(this);
  }
}

extension AsyncClickThrottlerExtension on Future<void> Function() {
  Future<void> Function() throttleAsync([
    Duration duration = const Duration(milliseconds: 600),
  ]) {
    final throttler = ClickThrottler(duration: duration);
    return () => throttler.runAsync(this);
  }
}
