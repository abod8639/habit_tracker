import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_sql_local_data_source.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/domain/utils/habit_date_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HabitDateUtils Tests', () {
    test('isSameDay correctly identifies same vs different calendar days', () {
      final date1 = DateTime(2026, 11, 24, 8, 30);
      final date2 = DateTime(2026, 11, 24, 23, 45);
      final date3 = DateTime(2026, 11, 23, 23, 45);

      expect(HabitDateUtils.isSameDay(date1, date2), true);
      expect(HabitDateUtils.isSameDay(date1, date3), false);
    });

    test('shouldResetHabits returns true for past days and false for today', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 2);
      final yesterday = today.subtract(const Duration(days: 1));

      expect(HabitDateUtils.shouldResetHabits(yesterday), true);
      expect(HabitDateUtils.shouldResetHabits(today), false);
      expect(HabitDateUtils.shouldResetHabits(null), true);
    });
  });

  group('HabitSqlLocalDataSource Self-Healing & Daily Reset Tests', () {
    late AppDatabase db;
    late HabitSqlLocalDataSource dataSource;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dataSource = HabitSqlLocalDataSource(db);
      await dataSource.init();
    });

    tearDown(() async {
      await db.close();
    });

    test('fetchHabitsFromDb self-heals habits completed yesterday to false', () async {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));

      final staleHabit = HabitModel(
        id: 'h_stale',
        name: 'Stale Habit',
        isCompleted: true,
        createdAt: yesterday,
        completedAt: yesterday,
        colorValue: 1234,
        index: 0,
        updatedAt: yesterday,
      );

      final freshHabit = HabitModel(
        id: 'h_fresh',
        name: 'Fresh Habit',
        isCompleted: true,
        createdAt: now,
        completedAt: now,
        colorValue: 5678,
        index: 1,
        updatedAt: now,
      );

      // Save directly to database companions without self-healing
      await db.habitDao.syncHabits([
        HabitsCompanion(
          id: Value(staleHabit.id),
          name: Value(staleHabit.name),
          isCompleted: const Value(true),
          createdAt: Value(staleHabit.createdAt),
          completedAt: Value(staleHabit.completedAt),
          colorValue: Value(staleHabit.colorValue),
          sortOrder: const Value(0),
          updatedAt: Value(staleHabit.updatedAt),
        ),
        HabitsCompanion(
          id: Value(freshHabit.id),
          name: Value(freshHabit.name),
          isCompleted: const Value(true),
          createdAt: Value(freshHabit.createdAt),
          completedAt: Value(freshHabit.completedAt),
          colorValue: Value(freshHabit.colorValue),
          sortOrder: const Value(1),
          updatedAt: Value(freshHabit.updatedAt),
        ),
      ]);

      // fetchHabitsFromDb should sanitize staleHabit to isCompleted: false
      final habits = await dataSource.fetchHabitsFromDb();

      final fetchedStale = habits.firstWhere((h) => h.id == 'h_stale');
      final fetchedFresh = habits.firstWhere((h) => h.id == 'h_fresh');

      expect(fetchedStale.isCompleted, false);
      expect(fetchedStale.completedAt, isNull);

      expect(fetchedFresh.isCompleted, true);
      expect(fetchedFresh.completedAt, isNotNull);
    });

    test('saveHabits does not inadvertently poison today history table', () async {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));

      final habit = HabitModel(
        id: 'h1',
        name: 'Test Habit',
        isCompleted: true,
        createdAt: yesterday,
        completedAt: yesterday,
        colorValue: 100,
        index: 0,
        updatedAt: yesterday,
      );

      await dataSource.saveHabits([habit]);

      // Verify that habit_completions for today does NOT have h1 marked as completed
      final statusMap = await dataSource.getCompletionStatusForDate(now);
      expect(statusMap['h1'], isNull);
    });

    test('saveBulkCompletions auto-heals foreign key constraint and allows inserting completions for deleted habits', () async {
      // 1. Simulate a legacy SQLite table where habit_completions has a foreign key to habits
      await db.customStatement('PRAGMA foreign_keys = OFF;');
      await db.customStatement('DROP TABLE IF EXISTS habit_completions;');
      await db.customStatement('''
        CREATE TABLE habit_completions (
          habit_id TEXT NOT NULL REFERENCES habits (id) ON DELETE CASCADE,
          date_str TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 1,
          PRIMARY KEY (habit_id, date_str)
        );
      ''');
      await db.customStatement('PRAGMA foreign_keys = ON;');

      // 2. Try inserting a completion for a non-existent habit id (exact error from user: 1795496326883858_702244217_4)
      const nonExistentHabitId = '1795496326883858_702244217_4';
      await db.habitHistoryDao.saveBulkCompletions({
        '20261124': {nonExistentHabitId: true},
      });

      // 3. Verify it was auto-healed and successfully recorded
      final result = await db.habitHistoryDao.getAllCompletionsGroupedByDate();
      expect(result['20261124']?[nonExistentHabitId], true);

      // Verify foreign key constraint is gone from habit_completions
      final fkList = await db.customSelect('PRAGMA foreign_key_list(habit_completions);').get();
      expect(fkList.isEmpty, true);
    });
  });
}
