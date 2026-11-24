import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';

/// Throttles rapid invocation of user actions to prevent duplicate execution.
class ClickThrottler {
  final Duration duration;
  bool _isProcessing = false;
  Timer? _timer;

  ClickThrottler({this.duration = const Duration(milliseconds: 600)}) {
    if (duration <= Duration.zero) {
      throw ArgumentError.value(
        duration,
        'duration',
        'ClickThrottler duration must be strictly positive',
      );
    }
  }

  bool get isProcessing => _isProcessing;

  /// Runs [action] synchronously if not currently throttled.
  /// Starts cooldown timer in a `finally` block to guarantee unlock even on error.
  void run(VoidCallback action) {
    if (_isProcessing) return;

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
      _startCooldown();
    }
  }

  /// Runs [asyncAction] if not currently throttled.
  /// Starts cooldown timer in a `finally` block to guarantee unlock even on error.
  Future<void> runAsync(Future<void> Function() asyncAction) async {
    if (_isProcessing) return;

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
      _startCooldown();
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    _timer = Timer(duration, () {
      _isProcessing = false;
    });
  }

  void reset() {
    _timer?.cancel();
    _timer = null;
    _isProcessing = false;
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _isProcessing = false;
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
