import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/services/time_validation_service.dart';
import '../utils/app_logger.dart';

/// State of date and time validation
class TimeValidationState extends Equatable {
  final bool isValidating;
  final bool isTampered;
  final String? reason;
  final DateTime? deviceTime;
  final DateTime? trustedTime;

  const TimeValidationState({
    this.isValidating = false,
    this.isTampered = false,
    this.reason,
    this.deviceTime,
    this.trustedTime,
  });

  TimeValidationState copyWith({
    bool? isValidating,
    bool? isTampered,
    String? reason,
    DateTime? deviceTime,
    DateTime? trustedTime,
  }) {
    return TimeValidationState(
      isValidating: isValidating ?? this.isValidating,
      isTampered: isTampered ?? this.isTampered,
      reason: reason ?? this.reason,
      deviceTime: deviceTime ?? this.deviceTime,
      trustedTime: trustedTime ?? this.trustedTime,
    );
  }

  @override
  List<Object?> get props => [
    isValidating,
    isTampered,
    reason,
    deviceTime,
    trustedTime,
  ];
}

/// Service provider for TimeValidationService
final timeValidationServiceProvider = Provider<TimeValidationService>((ref) {
  final storage = ref.watch(keyValueStorageProvider);
  final db = ref.watch(appDatabaseProvider);
  return TimeValidationService(
    storage: storage,
    db: db,
  );
});

/// Riverpod notifier managing time validation state
class TimeValidationNotifier extends Notifier<TimeValidationState> {
  bool _disposed = false;

  @override
  TimeValidationState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
    });

    // Trigger full async validation asynchronously upon initialization
    Future.microtask(() async {
      try {
        await validate();
      } catch (e, st) {
        AppLogger.warning(
          'Initial background time validation failed: $e',
          tag: 'TimeValidationNotifier',
          error: e,
          stackTrace: st,
        );
      }
    });

    return TimeValidationState(
      isValidating: true,
      isTampered: false,
      deviceTime: DateTime.now(),
    );
  }

  /// Re-runs the validation check and updates the state.
  Future<TimeValidationResult> validate() async {
    if (_disposed) {
      return TimeValidationResult.valid(deviceTime: DateTime.now());
    }
    state = state.copyWith(isValidating: true);

    try {
      final service = ref.read(timeValidationServiceProvider);
      final result = await service.validateTime();

      if (!_disposed) {
        state = state.copyWith(
          isValidating: false,
          isTampered: result.isTampered,
          reason: result.reason,
          deviceTime: result.deviceTime,
          trustedTime: result.trustedTime,
        );
      }

      return result;
    } catch (e, st) {
      AppLogger.warning(
        'Time validation encountered unexpected error, falling back to valid state: $e',
        tag: 'TimeValidationNotifier',
        error: e,
        stackTrace: st,
      );
      if (!_disposed) {
        state = state.copyWith(
          isValidating: false,
          isTampered: false,
          reason: 'Time validation error: $e',
        );
      }
      return TimeValidationResult.valid(deviceTime: DateTime.now());
    }
  }
}

final timeValidationNotifierProvider =
    NotifierProvider<TimeValidationNotifier, TimeValidationState>(
      TimeValidationNotifier.new,
    );
