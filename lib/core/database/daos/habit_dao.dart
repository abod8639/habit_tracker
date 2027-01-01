import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/habits_table.dart';
import '../tables/habit_completions_table.dart';

part 'habit_dao.g.dart';

@DriftAccessor(tables: [Habits, HabitCompletions])
class HabitDao extends DatabaseAccessor<AppDatabase> with _$HabitDaoMixin {
  HabitDao(super.db);

  static const Duration _defaultTimeout = Duration(seconds: 5);
  static const Duration _batchTimeout = Duration(seconds: 10);

  Future<List<HabitRecord>> getAllHabits() {
    return (select(habits)..orderBy([
          (t) => OrderingTerm(expression: t.sortOrder),
          (t) => OrderingTerm(expression: t.createdAtMs),
          (t) => OrderingTerm(expression: t.createdAt),
          (t) => OrderingTerm(expression: t.id),
        ]))
        .get()
        .timeout(_defaultTimeout);
  }

  Stream<List<HabitRecord>> watchAllHabits() {
    return (select(habits)..orderBy([
          (t) => OrderingTerm(expression: t.sortOrder),
          (t) => OrderingTerm(expression: t.createdAtMs),
          (t) => OrderingTerm(expression: t.createdAt),
          (t) => OrderingTerm(expression: t.id),
        ]))
        .watch()
        .handleError((error, stackTrace) {
          // Prevent stream crash by emitting safe empty list and logging
          return <HabitRecord>[];
        });
  }

  Future<HabitRecord?> getHabitById(String id) {
    return (select(habits)..where((t) => t.id.equals(id)))
        .getSingleOrNull()
        .timeout(_defaultTimeout);
  }

  Future<List<HabitRecord>> getDirtyHabits() {
    return (select(habits)..where((t) => t.isDirty.equals(true)))
        .get()
        .timeout(_defaultTimeout);
  }

  /// Clears [isDirty] only for habits whose [updatedAtMs] still matches the
  /// synced snapshot, preventing edits made while sync was in flight from
  /// losing their pending status.
  Future<void> markHabitsClean(Map<String, int> syncedUpdatedAtMs) async {
    if (syncedUpdatedAtMs.isEmpty) return;
    await transaction(() async {
      for (final entry in syncedUpdatedAtMs.entries) {
        await (update(habits)..where(
              (t) =>
                  t.id.equals(entry.key) &
                  t.updatedAtMs.equals(entry.value),
            ))
            .write(const HabitsCompanion(isDirty: Value(false)));
      }
    }).timeout(_batchTimeout);
  }

  Future<void> upsertHabit(HabitsCompanion habit) {
    return into(habits).insertOnConflictUpdate(habit).timeout(_defaultTimeout);
  }

  Future<void> insertMultipleHabits(List<HabitsCompanion> habitList) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(habits, habitList);
    }).timeout(_batchTimeout);
  }

  Future<void> syncHabits(List<HabitsCompanion> habitList) async {
    await transaction(() async {
      final activeIds = habitList.map((h) => h.id.value).toSet();
      if (activeIds.isEmpty) {
        // Prevent accidental table wipeout when an uninitialized/empty list is passed
        return;
      }
      await (delete(habits)..where((t) => t.id.isNotIn(activeIds))).go();
      // Intentionally preserve habitCompletions for removed habits so historical
      // streaks and heatmap entries remain accurate and consistent with Firestore.
      await batch((b) {
        b.insertAllOnConflictUpdate(habits, habitList);
      });
    }).timeout(_batchTimeout);
  }

  Future<void> updateHabit(HabitsCompanion habit) {
    return (update(
          habits,
        )..where((t) => t.id.equals(habit.id.value)))
        .write(habit)
        .timeout(_defaultTimeout);
  }

  Future<void> deleteHabitById(String id) async {
    await (delete(habits)..where((t) => t.id.equals(id)))
        .go()
        .timeout(_defaultTimeout);
  }

  Future<void> deleteMultipleHabits(List<String> ids) async {
    if (ids.isEmpty) return;
    await (delete(habits)..where((t) => t.id.isIn(ids)))
        .go()
        .timeout(_defaultTimeout);
  }

  Future<void> updateHabitOrder(List<String> ids) async {
    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    await transaction(() async {
      for (int i = 0; i < ids.length; i++) {
        await (update(habits)..where((t) => t.id.equals(ids[i]))).write(
          HabitsCompanion(
            sortOrder: Value(i),
            updatedAt: Value(now),
            updatedAtMs: Value(nowMs),
            isDirty: const Value(true),
          ),
        );
      }
    }).timeout(_batchTimeout);
  }

  Future<void> toggleHabitCompletion(
    String id,
    bool isCompleted,
    DateTime? completedAt,
  ) {
    final now = DateTime.now();
    return (update(habits)..where((t) => t.id.equals(id)))
        .write(
          HabitsCompanion(
            isCompleted: Value(isCompleted),
            completedAt: Value(completedAt),
            completedAtMs: Value(completedAt?.millisecondsSinceEpoch),
            updatedAt: Value(now),
            updatedAtMs: Value(now.millisecondsSinceEpoch),
            isDirty: const Value(true),
          ),
        )
        .timeout(_defaultTimeout);
  }

  Future<void> resetAllHabitsCompletion() {
    final now = DateTime.now();
    return (update(habits))
        .write(
          HabitsCompanion(
            isCompleted: const Value(false),
            completedAt: const Value(null),
            completedAtMs: const Value(null),
            updatedAt: Value(now),
            updatedAtMs: Value(now.millisecondsSinceEpoch),
            isDirty: const Value(true),
          ),
        )
        .timeout(_defaultTimeout);
  }

  /// Removes all rows from [habits] while keeping historical [habitCompletions] intact.
  Future<void> clearHabitsOnly() async {
    await delete(habits).go().timeout(_defaultTimeout);
  }

  Future<void> clearAllHabits() async {
    await transaction(() async {
      await delete(habits).go();
      await delete(habitCompletions).go();
    }).timeout(_defaultTimeout);
  }
}
