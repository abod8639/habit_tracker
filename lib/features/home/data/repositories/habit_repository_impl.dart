import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_payload_processor.dart';
import 'package:habit_tracker/features/home/data/datasources/i_habit_local_data_source.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/data/models/habit_ordering_utils.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/domain/repositories/habit_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:habit_tracker/core/services/firestore_service.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_offline_vault_datasource.dart';
import '../models/date_time.dart';

class HabitRepositoryImpl implements HabitRepository {
  final IHabitLocalDataSource localDataSource;
  final FirestoreService firestoreService;
  final HabitOfflineVaultDataSource? vaultDataSource;

  HabitRepositoryImpl({
    required this.localDataSource,
    required this.firestoreService,
    this.vaultDataSource,
  });

  static const Duration _cloudTimeout = Duration(seconds: 15);
  final Set<String> _pendingDeletedIds = {};

  void _syncInBackground(
    Future<void> Function() task,
    String operation,
  ) {
    if (!firestoreService.isUserLoggedIn) return;
    unawaited(
      () async {
        try {
          await task().timeout(_cloudTimeout);
        } catch (e, stack) {
          AppLogger.warning(
            'Cloud sync error on $operation (saved locally as dirty): $e',
            tag: 'HabitRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }(),
    );
  }

  Future<void> _markClean(List<HabitModel> uploaded) async {
    final map = <String, int>{};
    for (final h in uploaded) {
      final ts = h.updatedAt?.millisecondsSinceEpoch;
      if (ts != null) {
        map[h.id] = ts;
      }
    }
    if (map.isNotEmpty) {
      await localDataSource.markHabitsClean(map);
    }
  }

  Future<void> _uploadDelta(List<HabitModel> changed, String operation) async {
    if (changed.isEmpty) return;
    // Never resurrect a habit deleted after this background write was scheduled.
    final filtered = changed
        .where((h) => !_pendingDeletedIds.contains(h.id))
        .toList();
    if (filtered.isEmpty) return;
    await firestoreService.uploadHabits(filtered);
    await _markClean(filtered);
  }

  bool _hasNonSequentialIndices(List<HabitModel> models) {
    for (int i = 0; i < models.length; i++) {
      if (models[i].index != i) return true;
    }
    return false;
  }

  /// Detects duplicate or non-sequential indices (e.g. legacy rows both at
  /// `index: 3`), sorts deterministically, and normalizes them to `0..n-1`.
  ({List<HabitModel> habits, List<HabitModel> changed}) _healIndicesIfNeeded(
    List<HabitModel> models, {
    required DateTime now,
  }) {
    if (!_hasNonSequentialIndices(models)) {
      return (habits: models, changed: const []);
    }
    final sorted = HabitOrderingUtils.sortDeterministically(models);
    return HabitOrderingUtils.normalizeIndices(
      sorted,
      updatedAtForChanged: now,
      markChangedDirty: true,
    );
  }

  List<HabitModel> _mergeDelta(
    List<HabitModel> primary,
    List<HabitModel> extra,
  ) {
    final map = <String, HabitModel>{};
    for (final h in extra) {
      map[h.id] = h;
    }
    for (final h in primary) {
      map[h.id] = h;
    }
    return map.values.toList();
  }

  @override
  Future<Either<Failure, List<HabitEntity>>> getHabits() async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.init();
      final models = await localDataSource.fetchHabitsFromDb();
      final healed = _healIndicesIfNeeded(
        models,
        now: HabitModel.normalizeTimestamp(DateTime.now()),
      );
      if (healed.changed.isNotEmpty) {
        await localDataSource.saveHabits(healed.habits);
        _syncInBackground(
          () => _uploadDelta(healed.changed, 'healIndicesOnLoad'),
          'healIndicesOnLoad',
        );
      }
      return await HabitPayloadProcessor.modelsToEntities(healed.habits);
    });
  }

  @override
  Future<Either<Failure, void>> addHabit(String name) async {
    return addMultipleHabits([name]);
  }

  @override
  Future<Either<Failure, void>> addMultipleHabits(List<String> names) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.init();
      final now = HabitModel.normalizeTimestamp(DateTime.now());
      final healedExisting = _healIndicesIfNeeded(
        List<HabitModel>.from(localDataSource.loadHabits()),
        now: now,
      );
      final models = List<HabitModel>.from(healedExisting.habits);

      final existingNames = models
          .map((m) => m.name.trim().toLowerCase())
          .toSet();
      final addedModels = <HabitModel>[];
      int nextIdx = HabitOrderingUtils.nextIndex(models);

      for (final name in names) {
        final trimmedName = name.trim();
        if (trimmedName.isEmpty) continue;

        final normalizedName = trimmedName.toLowerCase();
        if (existingNames.contains(normalizedName)) continue;
        existingNames.add(normalizedName);

        final newModel = HabitModel(
          id: HabitOrderingUtils.generateHabitId(now),
          name: trimmedName,
          isCompleted: false,
          createdAt: now,
          updatedAt: now,
          index: nextIdx++,
          isDirty: true,
          hasExactCreatedAt: true,
        );
        models.add(newModel);
        addedModels.add(newModel);
      }

      if (addedModels.isEmpty) return;

      await localDataSource.saveHabits(models);
      _cachedHeatmapData = null;

      final delta = _mergeDelta(addedModels, healedExisting.changed);
      _syncInBackground(
        () => _uploadDelta(delta, 'addMultipleHabits'),
        'addMultipleHabits',
      );
    });
  }

  @override
  Future<Either<Failure, void>> editHabit(String id, String newName) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.init();
      final models = List<HabitModel>.from(localDataSource.loadHabits());
      final index = models.indexWhere((m) => m.id == id);

      if (index != -1) {
        final now = HabitModel.normalizeTimestamp(DateTime.now());
        final m = models[index];
        final oldName = m.name;
        final updated = m.copyWith(
          name: newName,
          updatedAt: now,
          isDirty: true,
        );
        models[index] = updated;

        final healed = _healIndicesIfNeeded(models, now: now);
        await localDataSource.saveHabits(healed.habits);

        if (oldName != newName) {
          await localDataSource.renameHabitHistory(id, oldName, newName);
          _cachedHeatmapData = null;
        }

        final delta = _mergeDelta(healed.changed, [updated]);
        _syncInBackground(
          () => _uploadDelta(delta, 'editHabit'),
          'editHabit',
        );
      }
    });
  }

  @override
  Future<Either<Failure, void>> deleteHabit(String id) async {
    return deleteMultipleHabits([id]);
  }

  @override
  Future<Either<Failure, void>> deleteMultipleHabits(List<String> ids) async {
    return NetworkErrorHandler.guard(() async {
      if (ids.isEmpty) return;
      await localDataSource.init();

      final idSet = ids.toSet();
      _pendingDeletedIds.addAll(idSet);

      final models = List<HabitModel>.from(localDataSource.loadHabits());
      models.removeWhere((m) => idSet.contains(m.id));

      final now = HabitModel.normalizeTimestamp(DateTime.now());
      final reindexed = HabitOrderingUtils.normalizeIndices(
        models,
        updatedAtForChanged: now,
        markChangedDirty: true,
      );

      await localDataSource.saveHabits(reindexed.habits);
      _cachedHeatmapData = null;
      localDataSource.addLocalTombstones(ids);

      _syncInBackground(
        () async {
          await firestoreService.deleteHabits(ids, rethrowOnError: true);
          localDataSource.removeLocalTombstones(ids);
          _pendingDeletedIds.removeAll(idSet);
          if (reindexed.changed.isNotEmpty) {
            await _uploadDelta(reindexed.changed, 'deleteMultipleHabits');
          }
        },
        'deleteMultipleHabits',
      );
    });
  }

  @override
  Future<Either<Failure, void>> toggleHabit(String id, bool isCompleted) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.init();
      final models = List<HabitModel>.from(localDataSource.loadHabits());
      final index = models.indexWhere((m) => m.id == id);

      if (index != -1) {
        final m = models[index];
        final now = HabitModel.normalizeTimestamp(DateTime.now());
        final updated = m.copyWith(
          isCompleted: isCompleted,
          completedAt: isCompleted ? now : null,
          clearCompletedAt: !isCompleted,
          updatedAt: now,
          isDirty: true,
        );
        models[index] = updated;

        final healed = _healIndicesIfNeeded(models, now: now);
        await localDataSource.saveHabits(healed.habits);
        _cachedHeatmapData = null;
        await localDataSource.saveHabitCompletionHistory(
          m.id,
          isCompleted,
          habitName: m.name,
        );

        final todayStr = todaysDateFormatted();
        final completedCount = healed.habits.where((m) => m.isCompleted).length;
        final completionRate = healed.habits.isEmpty
            ? 0.0
            : completedCount / healed.habits.length;
        await localDataSource.saveHabitStrength(
          todayStr,
          completionRate.toString(),
        );
        localDataSource.markHistoryDateDirty(todayStr);

        final delta = _mergeDelta(healed.changed, [updated]);
        _syncInBackground(
          () async {
            await firestoreService.uploadHabitCompletion(
              m.id,
              todayStr,
              isCompleted,
              completionRate: completionRate.toString(),
              rethrowOnError: true,
            );
            await _uploadDelta(delta, 'toggleHabit');
          },
          'toggleHabit',
        );
      }
    });
  }

  @override
  Future<Either<Failure, void>> reorderHabits(
    int oldIndex,
    int newIndex,
  ) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.init();
      final models = List<HabitModel>.from(localDataSource.loadHabits());

      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final model = models.removeAt(oldIndex);
      models.insert(newIndex, model);

      final now = HabitModel.normalizeTimestamp(DateTime.now());
      final reindexed = HabitOrderingUtils.normalizeIndices(
        models,
        updatedAtForChanged: now,
        markChangedDirty: true,
      );

      await localDataSource.saveHabits(reindexed.habits);

      _syncInBackground(
        () => _uploadDelta(reindexed.changed, 'reorderHabits'),
        'reorderHabits',
      );
    });
  }

  Map<DateTime, int>? _cachedHeatmapData;

  @override
  void invalidateHeatmapCache() {
    _cachedHeatmapData = null;
  }

  @override
  Future<Either<Failure, Map<DateTime, int>>> getHeatmapData() async {
    return NetworkErrorHandler.guard(() async {
      final habits = localDataSource.loadHabits();
      final today = DateTime.now();
      final normalizedToday = DateTime(today.year, today.month, today.day);

      int todayStrength = 0;
      if (habits.isNotEmpty) {
        final completedCount = habits.where((h) => h.isCompleted).length;
        final completionRate = completedCount / habits.length;
        todayStrength = (completionRate * 10).toInt();
        if (todayStrength == 0 && completedCount > 0) todayStrength = 1;
      }

      if (_cachedHeatmapData != null) {
        final cached = Map<DateTime, int>.from(_cachedHeatmapData!);
        cached[normalizedToday] = todayStrength;
        return cached;
      }

      // 1. Get historical data directly from local storage
      final rawHeatmap = await localDataSource.getHeatmapData();

      // 2. Offload processing to background isolate
      final heatmapData = await HabitPayloadProcessor.processHeatmapData(
        rawHeatmap: rawHeatmap,
        habits: habits,
      );

      _cachedHeatmapData = Map<DateTime, int>.from(heatmapData);
      return heatmapData;
    });
  }

  @override
  Future<Either<Failure, void>> updateHabitOrder(List<String> ids) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.init();
      final models = localDataSource.loadHabits();
      final Map<String, HabitModel> modelMap = {for (var m in models) m.id: m};
      final List<HabitModel> orderedModels = [];

      for (final id in ids) {
        final m = modelMap[id];
        if (m != null) {
          orderedModels.add(m);
        }
      }

      final now = HabitModel.normalizeTimestamp(DateTime.now());
      final reindexed = HabitOrderingUtils.normalizeIndices(
        orderedModels,
        updatedAtForChanged: now,
        markChangedDirty: true,
      );

      await localDataSource.saveHabits(reindexed.habits);

      _syncInBackground(
        () => _uploadDelta(reindexed.changed, 'updateHabitOrder'),
        'updateHabitOrder',
      );
    });
  }

  @override
  bool isUserLoggedIn() {
    return firestoreService.isUserLoggedIn;
  }

  @override
  Future<Either<Failure, void>> updateHabitColor(
    String id,
    int colorValue,
  ) async {
    return updateMultipleHabitsColor([id], colorValue);
  }

  @override
  Future<Either<Failure, void>> updateMultipleHabitsColor(
    List<String> ids,
    int colorValue,
  ) async {
    return NetworkErrorHandler.guard(() async {
      if (ids.isEmpty) return;
      await localDataSource.init();

      final normalizedColor = HabitModel.normalizeColorValue(colorValue);
      final idSet = ids.toSet();
      final models = List<HabitModel>.from(localDataSource.loadHabits());
      final now = HabitModel.normalizeTimestamp(DateTime.now());
      final updatedModels = <HabitModel>[];

      for (int i = 0; i < models.length; i++) {
        final m = models[i];
        if (idSet.contains(m.id)) {
          final updated = m.copyWith(
            colorValue: normalizedColor,
            updatedAt: now,
            isDirty: true,
          );
          models[i] = updated;
          updatedModels.add(updated);
        }
      }

      if (updatedModels.isEmpty) {
        throw const CacheException('Habit not found');
      }

      final healed = _healIndicesIfNeeded(models, now: now);
      await localDataSource.saveHabits(healed.habits);

      final delta = _mergeDelta(healed.changed, updatedModels);
      _syncInBackground(
        () => _uploadDelta(delta, 'updateMultipleHabitsColor'),
        'updateMultipleHabitsColor',
      );
    });
  }

  @override
  List<String> getLocalTombstones() {
    return localDataSource.getLocalTombstones();
  }

  @override
  void removeLocalTombstones(List<String> acknowledgedIds) {
    localDataSource.removeLocalTombstones(acknowledgedIds);
  }

  @override
  void clearLocalTombstones() {
    localDataSource.clearLocalTombstones();
  }

  @override
  Future<Either<Failure, DateTime?>> getLastResetDate() async {
    return NetworkErrorHandler.guard(() async {
      return await localDataSource.getLastResetDate();
    });
  }

  @override
  Future<Either<Failure, void>> saveLastResetDate(DateTime date) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.saveLastResetDate(date);
    });
  }

  @override
  Future<Either<Failure, void>> resetHabitsCompletion() async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.init();
      final habits = await localDataSource.fetchHabitsFromDb();
      if (habits.isEmpty) return;

      final now = HabitModel.normalizeTimestamp(DateTime.now());
      final changed = <HabitModel>[];
      final resetHabits = habits.map((h) {
        if (!h.isCompleted && h.completedAt == null) {
          return h;
        }
        final updated = h.copyWith(
          isCompleted: false,
          clearCompletedAt: true,
          updatedAt: now,
          isDirty: true,
        );
        changed.add(updated);
        return updated;
      }).toList();

      if (changed.isEmpty) return;

      await localDataSource.saveHabits(resetHabits);
      _cachedHeatmapData = null;

      _syncInBackground(
        () => _uploadDelta(changed, 'resetHabitsCompletion'),
        'resetHabitsCompletion',
      );
    });
  }

  @override
  Future<Either<Failure, void>> incrementDayCount([int amount = 1]) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.incrementDayCount(amount);
    });
  }

  @override
  Future<Either<Failure, void>> saveHabitCompletionToHistory(
    String habitIdOrName,
    bool isCompleted,
    DateTime date, {
    String? habitName,
  }) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.saveHabitCompletionToHistory(
        habitIdOrName,
        isCompleted,
        date,
        habitName: habitName,
      );

      if (firestoreService.isUserLoggedIn) {
        final dateStr = convertDateTimeToString(date);
        _syncInBackground(
          () async {
            await firestoreService.uploadHabitCompletion(
              habitIdOrName,
              dateStr,
              isCompleted,
              rethrowOnError: true,
            );
            localDataSource.removeDirtyHistoryDates({dateStr});
          },
          'saveHabitCompletionToHistory',
        );
      }
    });
  }

  @override
  Future<Either<Failure, Map<String, int>>> getCompletionStatusForDate(
    DateTime date,
  ) async {
    return NetworkErrorHandler.guard(() async {
      return await localDataSource.getCompletionStatusForDate(date);
    });
  }

  @override
  Future<Either<Failure, Map<String, Map<DateTime, bool>>>> getHabitHistoryMap(
    int days,
  ) async {
    return NetworkErrorHandler.guard(() async {
      return await localDataSource.getHabitHistoryMap(days);
    });
  }

  @override
  String getStartDate() {
    return localDataSource.getStartDate();
  }

  @override
  Future<Either<Failure, void>> clearLocalData({
    String? earliestDateStr,
  }) async {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.clearAllData(earliestDateStr: earliestDateStr);
      _cachedHeatmapData = null;
    });
  }

  @override
  Future<Either<Failure, void>> backupToVault({String? userId}) async {
    return NetworkErrorHandler.guard(() async {
      String? authUid;
      try {
        if (firestoreService.isUserLoggedIn) {
          authUid = FirebaseAuth.instance.currentUser?.uid;
        }
      } catch (e, stack) {
        AppLogger.warning('Failed to query current user UID for vault backup', tag: 'HabitRepositoryImpl', error: e, stackTrace: stack);
      }

      final effectiveUid =
          userId ??
          authUid ??
          localDataSource.getLastUserId() ??
          'offline_user';

      final snapshot = await localDataSource.createSnapshot(
        userId: effectiveUid,
      );
      final vault = vaultDataSource ?? localDataSource.vaultDataSource;
      if (vault != null) {
        await vault.saveBackup(snapshot);
      }
    });
  }

  @override
  Future<Either<Failure, bool>> restoreFromVault({String? userId}) async {
    return NetworkErrorHandler.guard(() async {
      final vault = vaultDataSource ?? localDataSource.vaultDataSource;
      if (vault == null) return false;

      String? authUid;
      try {
        if (firestoreService.isUserLoggedIn) {
          authUid = FirebaseAuth.instance.currentUser?.uid;
        }
      } catch (e, stack) {
        AppLogger.warning('Failed to query current user UID for vault backup', tag: 'HabitRepositoryImpl', error: e, stackTrace: stack);
      }

      final effectiveUid = userId ?? authUid;

      final snapshot = effectiveUid != null
          ? vault.getBackup(effectiveUid)
          : vault.getLatestBackup();

      if (snapshot != null) {
        await localDataSource.restoreFromSnapshot(snapshot);
        _cachedHeatmapData = null;
        return true;
      }
      return false;
    });
  }

  @override
  Future<Either<Failure, bool>> hasPendingVaultData({String? userId}) async {
    return NetworkErrorHandler.guard(() async {
      final vault = vaultDataSource ?? localDataSource.vaultDataSource;
      if (vault == null) return false;
      return vault.hasUnsyncedBackup(userId: userId);
    });
  }

  @override
  Future<Either<Failure, void>> markVaultSynced({String? userId}) async {
    return NetworkErrorHandler.guard(() async {
      final vault = vaultDataSource ?? localDataSource.vaultDataSource;
      if (vault != null) {
        String? authUid;
        try {
          if (firestoreService.isUserLoggedIn) {
            authUid = FirebaseAuth.instance.currentUser?.uid;
          }
        } catch (e, stack) {
          AppLogger.warning('Failed to query current user UID for vault sync', tag: 'HabitRepositoryImpl', error: e, stackTrace: stack);
        }

        final effectiveUid =
            userId ??
            authUid ??
            localDataSource.getLastUserId() ??
            'offline_user';
        await vault.markBackupSynced(effectiveUid);
      }
    });
  }

  @override
  Future<Either<Failure, void>> clearVault({String? userId}) async {
    return NetworkErrorHandler.guard(() async {
      final vault = vaultDataSource ?? localDataSource.vaultDataSource;
      if (vault != null && userId != null) {
        await vault.clearBackup(userId);
      }
    });
  }
}
