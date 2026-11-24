import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/events/app_event_bus.dart';
import '../error/error_test_helpers.dart';

void main() {
  late AppEventBus bus;

  setUp(() {
    bus = AppEventBus();
  });

  tearDown(() async {
    await bus.dispose();
  });

  group('AppEventBus dispatch and listening', () {
    test('Fires and receives typed events', () async {
      final received = <HabitCreatedEvent>[];
      final sub = bus.on<HabitCreatedEvent>().listen(received.add);

      bus.fire(HabitCreatedEvent(habitId: '1', habitName: 'Exercise'));
      await Future.delayed(const Duration(milliseconds: 10));

      expect(received.length, equals(1));
      expect(received.first.habitId, equals('1'));
      expect(received.first.habitName, equals('Exercise'));
      await sub.cancel();
    });

    test('Filters out non-matching event types in on<T>()', () async {
      final received = <HabitDeletedEvent>[];
      final sub = bus.on<HabitDeletedEvent>().listen(received.add);

      bus.fire(HabitCreatedEvent(habitId: '1', habitName: 'Meditation'));
      await Future.delayed(const Duration(milliseconds: 10));

      expect(received, isEmpty);
      await sub.cancel();
    });
  });

  group('AppEventBus error handling & isolation', () {
    test('listenSafe catches and isolates subscriber error without crashing stream', () async {
      Object? capturedError;
      StackTrace? capturedStackTrace;
      int successfulCalls = 0;

      final sub = bus.listenSafe<HabitCreatedEvent>(
        (event) {
          if (event.habitId == 'failing') {
            throw Exception('Subscriber failed processing');
          }
          successfulCalls++;
        },
        onError: (error, stackTrace) {
          capturedError = error;
          capturedStackTrace = stackTrace;
        },
      );

      bus.fire(HabitCreatedEvent(habitId: 'failing', habitName: 'Bad Habit'));
      await Future.delayed(const Duration(milliseconds: 10));

      expect(capturedError, isNotNull);
      expect(capturedError.toString(), contains('Subscriber failed processing'));
      expect(capturedStackTrace, isNotNull);

      // Verify the stream is still alive and processes subsequent events
      bus.fire(HabitCreatedEvent(habitId: 'ok', habitName: 'Good Habit'));
      await Future.delayed(const Duration(milliseconds: 10));

      expect(successfulCalls, equals(1));
      await sub.cancel();
    });

    test('Firing on disposed bus does not throw StateError', () async {
      await bus.dispose();
      expect(bus.isClosed, isTrue);

      expect(
        () => bus.fire(HabitCreatedEvent(habitId: '1', habitName: 'Reading')),
        returnsNormally,
      );
      expect(
        () => bus.fireError(Exception('Late error')),
        returnsNormally,
      );
    });

    test('appEventBusProvider disposes bus when container is disposed', () {
      final container = createTestContainer();
      final busInstance = container.read(appEventBusProvider);
      expect(busInstance.isClosed, isFalse);

      container.dispose();
      expect(busInstance.isClosed, isTrue);
    });
  });
}
