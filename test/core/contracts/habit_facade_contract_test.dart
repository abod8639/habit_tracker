import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/contracts/habit_facade_contract.dart';
import '../error/error_test_helpers.dart';

class FakeHabitFacade implements IHabitFacade {
  @override
  Future<List<HabitSummaryDto>> getHabitsSummary() async => [];

  @override
  Future<HabitContextDto> getHabitContext() async => const HabitContextDto(
        habits: [],
        streak: 0,
        bestStreak: 0,
      );

  @override
  Future<void> addHabits(List<String> names, {List<Color>? colors}) async {}

  @override
  Future<List<String>> getExistingHabitNames() async => [];

  @override
  Future<bool> addSingleHabit(String name) async => true;

  @override
  Future<HabitSummaryDto?> findHabitByName(String name) async => null;

  @override
  Future<bool> toggleHabitByName(String name, {bool? isCompleted}) async => true;

  @override
  Future<bool> editHabitByName(String oldName, String newName) async => true;

  @override
  Future<bool> deleteHabitByName(String name) async => true;

  @override
  Future<Map<String, dynamic>> getHabitPerformanceAnalytics({int days = 30}) async => {};
}

void main() {
  group('HabitSummaryDto & HabitContextDto Equatable', () {
    test('HabitSummaryDto equality works', () {
      const dto1 = HabitSummaryDto(
        id: '1',
        name: 'Exercise',
        isCompleted: true,
        color: Color(0xFF123456),
      );
      const dto2 = HabitSummaryDto(
        id: '1',
        name: 'Exercise',
        isCompleted: true,
        color: Color(0xFF123456),
      );
      expect(dto1, equals(dto2));
    });

    test('HabitContextDto equality works', () {
      const ctx1 = HabitContextDto(
        habits: [],
        streak: 5,
        bestStreak: 10,
      );
      const ctx2 = HabitContextDto(
        habits: [],
        streak: 5,
        bestStreak: 10,
      );
      expect(ctx1, equals(ctx2));
    });
  });

  group('habitFacadeProvider DI resolution', () {
    tearDown(() {
      resetHabitFacadeFactoryForTesting();
    });

    test('Throws StateError when factory is not registered', () {
      resetHabitFacadeFactoryForTesting();
      final container = createTestContainer();
      expect(
        () => container.read(habitFacadeProvider),
        throwsA(
          predicate(
            (e) => e.toString().contains('Bad state: IHabitFacade has not been registered'),
            'contains Bad state message',
          ),
        ),
      );
    });

    test('Resolves registered IHabitFacade instance', () {
      final fake = FakeHabitFacade();
      registerHabitFacadeFactory((ref) => fake);

      final container = createTestContainer();
      final resolved = container.read(habitFacadeProvider);
      expect(resolved, equals(fake));
    });
  });
}
