import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';

/// Base class for all cross-feature decoupled events.
abstract class AppEvent extends Equatable {
  final DateTime timestamp;
  AppEvent([DateTime? timestamp]) : timestamp = timestamp ?? DateTime.now();

  @override
  List<Object?> get props => [timestamp];

  @override
  String toString() => '$runtimeType(timestamp: $timestamp)';
}

/// Event dispatched when a habit is added or created.
class HabitCreatedEvent extends AppEvent {
  final String habitId;
  final String habitName;

  HabitCreatedEvent({required this.habitId, required this.habitName});

  @override
  List<Object?> get props => [habitId, habitName, timestamp];
}

/// Event dispatched when multiple habits are created in batch (e.g. from Plan Generator).
class HabitsBatchCreatedEvent extends AppEvent {
  final List<String> habitNames;

  HabitsBatchCreatedEvent({required this.habitNames});

  @override
  List<Object?> get props => [habitNames, timestamp];
}

/// Event dispatched when a habit is toggled (completed/uncompleted).
class HabitToggledEvent extends AppEvent {
  final String habitId;
  final bool isCompleted;
  final DateTime date;

  HabitToggledEvent({
    required this.habitId,
    required this.isCompleted,
    required this.date,
  });

  @override
  List<Object?> get props => [habitId, isCompleted, date, timestamp];
}

/// Event dispatched when a habit is modified (name, color, order).
class HabitUpdatedEvent extends AppEvent {
  final String habitId;
  final String? newName;

  HabitUpdatedEvent({required this.habitId, this.newName});

  @override
  List<Object?> get props => [habitId, newName, timestamp];
}

/// Event dispatched when a habit is removed.
class HabitDeletedEvent extends AppEvent {
  final String habitId;

  HabitDeletedEvent({required this.habitId});

  @override
  List<Object?> get props => [habitId, timestamp];
}

/// Event dispatched when cloud/local sync is requested.
class HabitsSyncRequestedEvent extends AppEvent {}

/// Decoupled, asynchronous event broker enabling features to interact
/// in an isolated, non-blocking manner without direct compile-time coupling.
/// Isolates subscriber failures and guards stream controller lifecycle.
class AppEventBus {
  final StreamController<AppEvent> _controller;

  AppEventBus({bool sync = false})
      : _controller = StreamController<AppEvent>.broadcast(sync: sync);

  /// Whether the underlying event stream controller is closed.
  bool get isClosed => _controller.isClosed;

  /// Dispatches an event to all interested subscribers asynchronously.
  void fire(AppEvent event) {
    if (_controller.isClosed) {
      AppLogger.warning(
        'Attempted to fire event ($event) on closed AppEventBus',
        tag: 'AppEventBus',
      );
      return;
    }
    _controller.add(event);
  }

  /// Dispatches an error event across the bus with preserved stack trace.
  void fireError(Object error, [StackTrace? stackTrace]) {
    if (_controller.isClosed) {
      AppLogger.warning(
        'Attempted to fire error on closed AppEventBus: $error',
        tag: 'AppEventBus',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    _controller.addError(error, stackTrace);
  }

  /// Listens to events of type [T].
  Stream<T> on<T extends AppEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  /// Safely listens to events of type [T], isolating subscriber exceptions
  /// so that an error in [onData] does not crash other subscribers or the bus.
  StreamSubscription<T> listenSafe<T extends AppEvent>(
    void Function(T event) onData, {
    void Function(Object error, StackTrace stackTrace)? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return on<T>().listen(
      (event) {
        try {
          onData(event);
        } catch (e, st) {
          AppLogger.error(
            'Unhandled error in AppEventBus subscriber for $T: $e',
            tag: 'AppEventBus',
            error: e,
            stackTrace: st,
          );
          onError?.call(e, st);
        }
      },
      onError: (Object error, StackTrace st) {
        AppLogger.error(
          'Stream error in AppEventBus for $T: $error',
          tag: 'AppEventBus',
          error: error,
          stackTrace: st,
        );
        onError?.call(error, st);
      },
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  /// Disposes of the underlying event stream controller safely.
  Future<void> dispose() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}

/// Global provider for the application event bus.
final appEventBusProvider = Provider<AppEventBus>((ref) {
  final bus = AppEventBus();
  ref.onDispose(() => bus.dispose());
  return bus;
});
