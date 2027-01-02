import 'dart:async';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/services/firestore_service.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_sql_local_data_source.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/data/models/habit_ordering_utils.dart';
import 'package:habit_tracker/features/home/data/repositories/habit_repository_impl.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_state.dart';
import 'package:habit_tracker/features/profile/data/models/badge_model.dart';
import 'package:habit_tracker/features/profile/domain/entities/badge_entity.dart';
import 'package:habit_tracker/features/setting/data/datasources/setting_local_datasource.dart';
import 'package:habit_tracker/features/setting/data/datasources/setting_remote_datasource.dart';
import 'package:habit_tracker/features/setting/data/repositories/setting_repository_impl.dart';

class _RecordingFirestoreService implements FirestoreService {
  final bool loggedIn;
  final List<List<HabitModel>> uploadedBatches = [];
  final List<List<String>> deletedBatches = [];
  final List<Map<String, dynamic>> completionUploads = [];
  bool failDelete = false;
  bool failCompletion = false;

  _RecordingFirestoreService({this.loggedIn = true});

  @override
  bool get isUserLoggedIn => loggedIn;

  @override
  Future<void> uploadHabits(
    List<HabitModel> habits, {
    String? startDay,
    Map<String, DateTime>? createdAtOverrides,
    bool hasExistingUserDoc = true,
    bool forceUpdateDisplayName = false,
  }) async {
    uploadedBatches.add(List<HabitModel>.from(habits));
  }

  @override
  Future<void> deleteHabits(
    List<String> habitIds, {
    bool rethrowOnError = false,
  }) async {
    deletedBatches.add(List<String>.from(habitIds));
    if (failDelete && rethrowOnError) {
      throw Exception('Simulated delete failure');
    }
  }

  @override
  Future<void> uploadHabitCompletion(
    String habitId,
    String date,
    bool isCompleted, {
    String? completionRate,
    bool rethrowOnError = false,
  }) async {
    completionUploads.add({
      'habitId': habitId,
      'date': date,
      'isCompleted': isCompleted,
      'completionRate': completionRate,
    });
    if (failCompletion && rethrowOnError) {
      throw Exception('Simulated completion upload failure');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubSettingLocalDataSource implements SettingLocalDataSource {
  @override
  String? getCustomGeminiApiKey() => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ControlledSettingRemoteDataSource implements SettingRemoteDataSource {
  final Completer<HabitSyncResult> syncCompleter;
  int syncCalls = 0;
  String? lastReceivedStartDay;
  List<String>? lastReceivedTombstones;
  Set<String>? lastDirtyDates;

  _ControlledSettingRemoteDataSource(this.syncCompleter);

  @override
  bool get isUserLoggedIn => true;

  @override
  Future<HabitSyncResult> syncHabitsWithResult(
    List<HabitModel> localHabits, {
    List<String>? localTombstones,
    String? localStartDay,
  }) {
    syncCalls++;
    lastReceivedStartDay = localStartDay;
    lastReceivedTombstones = localTombstones;
    return syncCompleter.future;
  }

  @override
  Future<HabitHistoryCloudBundle> syncHabitHistoryWithCompletions({
    required Map<String, String> localRates,
    required Map<String, Map<String, bool>> localCompletions,
    Set<String> dirtyDates = const {},
  }) async {
    lastDirtyDates = Set<String>.from(dirtyDates);
    return HabitHistoryCloudBundle(
      rates: localRates,
      completions: localCompletions,
      acknowledgedDates: dirtyDates,
    );
  }

  @override
  Future<String?> downloadCustomApiKey() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late HabitSqlLocalDataSource localDs;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    localDs = HabitSqlLocalDataSource(db);
    await localDs.init();
  });

  tearDown(() async {
    await db.close();
  });

  group('Firebase Sync Integrity & Long-Term Durability', () {
    test('preserves exact millisecond precision in createdAt/updatedAt/completedAt', () async {
      final now = DateTime.now();
      final createdAt = DateTime(now.year, now.month, now.day, 0, 10, 11, 411);
      final updatedAt = DateTime(now.year, now.month, now.day, 0, 20, 22, 789);
      final completedAt = DateTime(now.year, now.month, now.day, 0, 15, 33, 123);

      await localDs.saveHabits([
        HabitModel(
          id: 'h_ms',
          name: 'Precision Test',
          isCompleted: true,
          createdAt: createdAt,
          completedAt: completedAt,
          updatedAt: updatedAt,
          index: 0,
          isDirty: true,
          hasExactCreatedAt: true,
        ),
      ]);

      final reloaded = await localDs.fetchHabitsFromDb();
      expect(reloaded.length, 1);
      expect(reloaded.first.createdAt.millisecondsSinceEpoch, createdAt.millisecondsSinceEpoch);
      expect(reloaded.first.updatedAt?.millisecondsSinceEpoch, updatedAt.millisecondsSinceEpoch);
      expect(reloaded.first.completedAt?.millisecondsSinceEpoch, completedAt.millisecondsSinceEpoch);
      expect(reloaded.first.isDirty, isTrue);
      expect(reloaded.first.hasExactCreatedAt, isTrue);
    });

    test('markHabitsClean does not clear newer edits made during sync', () async {
      final t1 = DateTime.fromMillisecondsSinceEpoch(1700000001000);
      final t2 = DateTime.fromMillisecondsSinceEpoch(1700000002500);

      await localDs.saveHabits([
        HabitModel(
          id: 'h1',
          name: 'Edited Twice',
          isCompleted: false,
          createdAt: t1,
          updatedAt: t2,
          index: 0,
          isDirty: true,
        ),
      ]);

      // Attempt to mark clean using stale timestamp t1
      await localDs.markHabitsClean({'h1': t1.millisecondsSinceEpoch});
      var reloaded = await localDs.fetchHabitsFromDb();
      expect(reloaded.first.isDirty, isTrue);

      // Mark clean with matching timestamp t2
      await localDs.markHabitsClean({'h1': t2.millisecondsSinceEpoch});
      reloaded = await localDs.fetchHabitsFromDb();
      expect(reloaded.first.isDirty, isFalse);
    });

    test('duplicate sortOrder (all 3) sorts deterministically by (sortOrder, createdAtMs, id)', () async {
      final oct = DateTime(2026, 10, 9, 15, 48, 55, 100);
      final dec = DateTime(2026, 12, 19, 17, 45, 47, 200);
      final jan = DateTime(2027, 1, 1, 2, 32, 44, 300);

      await localDs.saveHabits([
        HabitModel(id: 'h_jan', name: 'Leg Raises 3 x 5', isCompleted: false, createdAt: jan, index: 3),
        HabitModel(id: 'h_oct', name: 'Hydration', isCompleted: false, createdAt: oct, index: 3),
        HabitModel(id: 'h_dec', name: 'Lemon Juice', isCompleted: false, createdAt: dec, index: 3),
      ]);

      final fetched = await localDs.fetchHabitsFromDb();
      expect(fetched.map((h) => h.id).toList(), ['h_oct', 'h_dec', 'h_jan']);

      final normalized = HabitOrderingUtils.normalizeIndices(fetched);
      expect(normalized.habits.map((h) => h.index).toList(), [0, 1, 2]);
      expect(normalized.changed.length, 3);
    });

    test('add, delete, reorder maintain unique sequential indices and upload only deltas', () async {
      final firestore = _RecordingFirestoreService(loggedIn: true);
      final repo = HabitRepositoryImpl(
        localDataSource: localDs,
        firestoreService: firestore,
      );

      await repo.addMultipleHabits(['A', 'B', 'C', 'D']);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      var habits = await localDs.fetchHabitsFromDb();
      expect(habits.map((h) => h.index).toList(), [0, 1, 2, 3]);
      expect(habits.map((h) => h.id).toSet().length, 4);

      firestore.uploadedBatches.clear();

      // Edit only habit B -> should upload only 1 habit
      final habitB = habits.firstWhere((h) => h.name == 'B');
      await repo.editHabit(habitB.id, 'B Updated');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(firestore.uploadedBatches.length, 1);
      expect(firestore.uploadedBatches.first.map((h) => h.id).toList(), [habitB.id]);

      firestore.uploadedBatches.clear();

      // Delete habit B -> remaining habits re-indexed 0, 1, 2 and only C & D uploaded
      await repo.deleteHabit(habitB.id);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      habits = await localDs.fetchHabitsFromDb();
      expect(habits.map((h) => h.index).toList(), [0, 1, 2]);
      expect(habits.map((h) => h.name).toList(), ['A', 'C', 'D']);
      expect(firestore.deletedBatches.first, [habitB.id]);
      expect(firestore.uploadedBatches.first.map((h) => h.name).toList(), ['C', 'D']);

      // Adding a new habit gets index 3, never colliding
      await repo.addHabit('E');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      habits = await localDs.fetchHabitsFromDb();
      expect(habits.map((h) => h.index).toList(), [0, 1, 2, 3]);
    });

    test('deleting a habit preserves historical habit_completions for heatmap/streaks', () async {
      final firestore = _RecordingFirestoreService(loggedIn: false);
      final repo = HabitRepositoryImpl(
        localDataSource: localDs,
        firestoreService: firestore,
      );

      await repo.addHabit('Read');
      final habit = (await localDs.fetchHabitsFromDb()).first;
      final pastDate = DateTime(2026, 12, 20);
      await repo.saveHabitCompletionToHistory(habit.id, true, pastDate);

      await repo.deleteHabit(habit.id);
      expect(await localDs.fetchHabitsFromDb(), isEmpty);

      final heatmap = await localDs.getHeatmapData();
      expect(heatmap[DateTime(2026, 12, 20)], 10);
    });

    test('snapshot-safe tombstones and dirty history dates only clear acknowledged entries', () async {
      localDs.addLocalTombstones(['h1', 'h2']);
      localDs.removeLocalTombstones(['h1']);
      expect(localDs.getLocalTombstones(), ['h2']);

      localDs.markHistoryDateDirty('20261231');
      localDs.markHistoryDateDirty('20270101');
      localDs.removeDirtyHistoryDates({'20261231'});
      expect(localDs.getDirtyHistoryDates(), {'20270101'});
    });

    test('resolveEarliestStartDay and HabitState.getStartDay self-heal stale today startDay', () {
      final oct = DateTime(2026, 10, 9);
      final dec = DateTime(2026, 12, 19);
      final jan = DateTime(2027, 1, 1);

      final resolved = HabitOrderingUtils.resolveEarliestStartDay(
        dateKeys: ['20270101', null, 'invalid'],
        habits: [
          HabitModel(id: '1', name: 'H1', isCompleted: false, createdAt: dec),
          HabitModel(id: '2', name: 'H2', isCompleted: false, createdAt: oct),
          HabitModel(id: '3', name: 'H3', isCompleted: false, createdAt: jan),
        ],
      );
      expect(resolved, '20261009');

      final state = HabitState(
        habits: [
          HabitEntity(id: '2', name: 'H2', isCompleted: false, createdAt: oct),
        ],
      );
      expect(state.getStartDay('20270101'), '20261009');
    });

    test('hasSameCloudContent ignores updatedAt/isDirty and detects field edits', () {
      final base = HabitModel(
        id: 'h1',
        name: 'Water',
        isCompleted: false,
        createdAt: DateTime(2026, 10, 9, 12, 0, 0, 123),
        updatedAt: DateTime(2026, 10, 9, 12, 0, 0, 123),
        colorValue: null,
        index: 0,
        isDirty: false,
      );
      final sameDiffMeta = base.copyWith(
        updatedAt: DateTime(2027, 1, 1),
        isDirty: true,
      );
      final diffIndex = base.copyWith(index: 2);
      final diffColor = base.copyWith(colorValue: 0xFF4CAF50);

      expect(base.hasSameCloudContent(sameDiffMeta), isTrue);
      expect(base.hasSameCloudContent(diffIndex), isFalse);
      expect(base.hasSameCloudContent(diffColor), isFalse);
    });

    test('SettingRepositoryImpl uses single-flight lock and preserves in-flight deletions', () async {
      final now = HabitModel.normalizeTimestamp(DateTime(2026, 10, 9, 10, 0, 0, 500));
      await localDs.saveHabits([
        HabitModel(id: 'h1', name: 'Keep', isCompleted: false, createdAt: now, updatedAt: now, index: 0),
        HabitModel(id: 'h2', name: 'DeleteDuringSync', isCompleted: false, createdAt: now, updatedAt: now, index: 1),
      ]);
      localDs.markHistoryDateDirty('20261231');

      final completer = Completer<HabitSyncResult>();
      final remote = _ControlledSettingRemoteDataSource(completer);
      final repo = SettingRepositoryImpl(
        localDataSource: _StubSettingLocalDataSource(),
        remoteDataSource: remote,
        habitLocalDataSource: localDs,
      );

      // Launch two concurrent sync calls -> must coalesce into 1 remote call
      final f1 = repo.syncHabits(const []);
      final f2 = repo.syncHabits(const []);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(remote.syncCalls, 1);
      // Unpersisted default startDay must NOT be sent as localStartDay
      expect(remote.lastReceivedStartDay, isNull);

      // Delete h2 while sync is still in flight
      localDs.addLocalTombstones(['h2']);

      completer.complete(
        HabitSyncResult(
          mergedHabits: [
            HabitModel(id: 'h1', name: 'Keep', isCompleted: false, createdAt: now, updatedAt: now, index: 0),
            HabitModel(id: 'h2', name: 'DeleteDuringSync', isCompleted: false, createdAt: now, updatedAt: now, index: 1),
          ],
          resolvedStartDay: '20261009',
        ),
      );

      final res1 = await f1;
      final res2 = await f2;
      expect(res1.isRight(), isTrue);
      expect(res2.isRight(), isTrue);

      // h2 must NOT resurrect locally, and its tombstone must stay queued
      final saved = await localDs.fetchHabitsFromDb();
      expect(saved.map((h) => h.id).toList(), ['h1']);
      expect(localDs.getLocalTombstones(), ['h2']);
      expect(localDs.getStartDate(), '20261009');
      expect(remote.lastDirtyDates, {'20261231'});
      expect(localDs.getDirtyHistoryDates(), isEmpty);
    });

    test('BadgeModel.toFirestoreUnlockMap requires unlockedAt and normalizes milliseconds', () {
      const locked = BadgeModel(
        id: 'streak_7',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.common,
        targetValue: 7,
        currentValue: 2,
        isUnlocked: false,
      );
      expect(() => locked.toFirestoreUnlockMap(), throwsStateError);

      final unlocked = BadgeModel(
        id: 'streak_7',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.common,
        targetValue: 7,
        currentValue: 7,
        isUnlocked: true,
        unlockedAt: DateTime.fromMicrosecondsSinceEpoch(1798763564411999),
      );
      final map = unlocked.toFirestoreUnlockMap();
      expect(map['unlockedAt'].millisecondsSinceEpoch, 1798763564411);
    });

    test('toggleHabit self-heals legacy duplicate index:3 habits and uploads normalized indices', () async {
      final firestore = _RecordingFirestoreService(loggedIn: true);
      final repo = HabitRepositoryImpl(
        localDataSource: localDs,
        firestoreService: firestore,
      );

      final dec = DateTime(2026, 12, 19, 17, 45, 47);
      final jan = DateTime(2027, 1, 1, 2, 32, 44);
      await localDs.saveHabits([
        HabitModel(id: 'lemon', name: 'Lemon Juice', isCompleted: false, createdAt: dec, index: 3),
        HabitModel(id: 'legs', name: 'Leg Raises 3 x 5', isCompleted: false, createdAt: jan, index: 3),
      ]);

      await repo.toggleHabit('lemon', true);
      await Future<void>.delayed(const Duration(milliseconds: 25));

      final after = await localDs.fetchHabitsFromDb();
      expect(after.map((h) => h.id).toList(), ['lemon', 'legs']);
      expect(after.map((h) => h.index).toList(), [0, 1]);
      expect(after.firstWhere((h) => h.id == 'lemon').isCompleted, isTrue);

      // Delta upload must include BOTH healed habits with sequential indices 0 & 1
      expect(firestore.uploadedBatches.length, 1);
      final uploadedById = {for (final h in firestore.uploadedBatches.first) h.id: h};
      expect(uploadedById['lemon']?.index, 0);
      expect(uploadedById['lemon']?.isCompleted, isTrue);
      expect(uploadedById['legs']?.index, 1);
    });

    test('getHabits self-heals legacy Workout(1) + Lemon(3) + Legs(3) to 0, 1, 2', () async {
      final firestore = _RecordingFirestoreService(loggedIn: true);
      final repo = HabitRepositoryImpl(
        localDataSource: localDs,
        firestoreService: firestore,
      );

      await localDs.saveHabits([
        HabitModel(id: 'workout', name: 'Workout', isCompleted: false, createdAt: DateTime(2026, 10, 13), index: 1),
        HabitModel(id: 'lemon', name: 'Lemon Juice', isCompleted: false, createdAt: DateTime(2026, 12, 19), index: 3),
        HabitModel(id: 'legs', name: 'Leg Raises 3 x 5', isCompleted: false, createdAt: DateTime(2027, 1, 1), index: 3),
      ]);

      final result = await repo.getHabits();
      await Future<void>.delayed(const Duration(milliseconds: 25));

      final entities = result.getOrElse(() => []);
      expect(entities.map((h) => h.id).toList(), ['workout', 'lemon', 'legs']);
      expect(entities.map((h) => h.index).toList(), [0, 1, 2]);
      expect(firestore.uploadedBatches.isNotEmpty, isTrue);
    });
  });
}
