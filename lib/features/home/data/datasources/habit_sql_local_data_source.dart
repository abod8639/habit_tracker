import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_offline_vault_datasource.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_storage.dart';
import 'package:habit_tracker/features/home/data/datasources/i_habit_local_data_source.dart';
import 'package:habit_tracker/features/home/data/models/date_time.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/data/models/habit_vault_data.dart';
import 'package:habit_tracker/features/home/domain/utils/habit_date_utils.dart';

class HabitSqlLocalDataSource implements IHabitLocalDataSource {
  static const String _persistentTombstonesKey = 'PERSISTENT_HABIT_TOMBSTONES';
  static const String _dirtyHistoryDatesKey = 'DIRTY_HISTORY_DATES';
  final AppDatabase db;
  @override
  final HabitOfflineVaultDataSource? vaultDataSource;
  final List<String> _tombstones = [];
  final Set<String> _dirtyHistoryDates = {};
  String? _lastUserId;
  String _cachedStartDate = todaysDateFormatted();
  bool _hasPersistedStartDate = false;

  HabitSqlLocalDataSource(this.db, {this.vaultDataSource}) {
    // Initial async warm-up of memory cache
    init();
  }

  bool _isInitialized = false;
  Future<void>? _initFuture;
  List<HabitModel> _cachedHabits = [];

  @override
  Future<void> init() async {
    if (_isInitialized) return;
    return _initFuture ??= _doInit();
  }

  Future<void> _doInit() async {
    await fetchHabitsFromDb();
    final startDay = await db.habitHistoryDao.getMetadata(
      HabitStorage.startDayKey,
    );
    if (startDay != null && startDay.length == 8) {
      _cachedStartDate = startDay;
      _hasPersistedStartDate = true;
    }

    try {
      final storedTombstones = await db.habitHistoryDao.getMetadata(
        _persistentTombstonesKey,
      );
      if (storedTombstones != null && storedTombstones.isNotEmpty) {
        final decoded = jsonDecode(storedTombstones);
        if (decoded is List) {
          _tombstones
            ..clear()
            ..addAll(decoded.map((e) => e.toString()).toSet());
        }
      }
    } catch (e, stack) {
      AppLogger.warning('Failed to load persistent tombstones from database', tag: 'HabitSqlLocalDataSource', error: e, stackTrace: stack);
    }

    try {
      final storedDirtyDates = await db.habitHistoryDao.getMetadata(
        _dirtyHistoryDatesKey,
      );
      if (storedDirtyDates != null && storedDirtyDates.isNotEmpty) {
        final decoded = jsonDecode(storedDirtyDates);
        if (decoded is List) {
          _dirtyHistoryDates
            ..clear()
            ..addAll(decoded.map((e) => e.toString()));
        }
      }
    } catch (e, stack) {
      AppLogger.warning('Failed to load dirty history dates from database', tag: 'HabitSqlLocalDataSource', error: e, stackTrace: stack);
    }

    _isInitialized = true;
  }

  @override
  Future<List<HabitModel>> fetchHabitsFromDb() async {
    final records = await db.habitDao.getAllHabits();
    final now = DateTime.now();
    final List<HabitModel> models = [];
    final List<String> staleHabitIdsToFix = [];

    for (final r in records) {
      final createdAt = r.createdAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(r.createdAtMs!)
          : HabitModel.normalizeTimestamp(r.createdAt);
      final updatedAt = r.updatedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(r.updatedAtMs!)
          : (r.updatedAt != null
                ? HabitModel.normalizeTimestamp(r.updatedAt!)
                : null);
      bool isCompleted = r.isCompleted;
      DateTime? completedAt = r.completedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(r.completedAtMs!)
          : (r.completedAt != null
                ? HabitModel.normalizeTimestamp(r.completedAt!)
                : null);

      if (isCompleted) {
        final wasCompletedToday = (completedAt != null &&
                HabitDateUtils.isSameDay(completedAt, now)) ||
            (completedAt == null &&
                updatedAt != null &&
                HabitDateUtils.isSameDay(updatedAt, now));
        if (!wasCompletedToday) {
          isCompleted = false;
          completedAt = null;
          staleHabitIdsToFix.add(r.id);
        }
      }

      models.add(
        HabitModel(
          id: r.id,
          name: r.name,
          isCompleted: isCompleted,
          createdAt: createdAt,
          completedAt: completedAt,
          colorValue: HabitModel.normalizeColorValue(r.colorValue),
          index: r.sortOrder,
          updatedAt: updatedAt,
          isDirty: r.isDirty,
          hasExactCreatedAt: r.createdAtMs != null,
        ),
      );
    }

    _cachedHabits = models;

    // Background self-healing of SQLite database rows for stale completions
    if (staleHabitIdsToFix.isNotEmpty) {
      unawaited(_selfHealStaleRecords(staleHabitIdsToFix));
    }

    return List<HabitModel>.from(_cachedHabits);
  }

  Future<void> _selfHealStaleRecords(List<String> staleIds) async {
    try {
      await db.batch((b) {
        for (final id in staleIds) {
          b.update(
            db.habits,
            const HabitsCompanion(
              isCompleted: Value(false),
              completedAt: Value(null),
              completedAtMs: Value(null),
            ),
            where: (t) => t.id.equals(id),
          );
        }
      });
    } catch (e, stack) {
      AppLogger.warning('Failed to self-heal stale habit records in DB', tag: 'HabitSqlLocalDataSource', error: e, stackTrace: stack);
    }
  }

  @override
  List<HabitModel> loadHabits() {
    return List<HabitModel>.from(_cachedHabits);
  }

  HabitsCompanion _modelToCompanion(HabitModel m, int sortOrder) {
    final normalizedCreatedAt = HabitModel.normalizeTimestamp(m.createdAt);
    final normalizedUpdatedAt = HabitModel.normalizeTimestamp(
      m.updatedAt ?? DateTime.now(),
    );
    final normalizedCompletedAt = m.completedAt != null
        ? HabitModel.normalizeTimestamp(m.completedAt!)
        : null;

    return HabitsCompanion(
      id: Value(m.id),
      name: Value(m.name),
      isCompleted: Value(m.isCompleted),
      createdAt: Value(normalizedCreatedAt),
      createdAtMs: Value(
        m.hasExactCreatedAt ? normalizedCreatedAt.millisecondsSinceEpoch : null,
      ),
      completedAt: Value(normalizedCompletedAt),
      completedAtMs: Value(normalizedCompletedAt?.millisecondsSinceEpoch),
      colorValue: Value(HabitModel.normalizeColorValue(m.colorValue)),
      sortOrder: Value(m.index ?? sortOrder),
      updatedAt: Value(normalizedUpdatedAt),
      updatedAtMs: Value(normalizedUpdatedAt.millisecondsSinceEpoch),
      isDirty: Value(m.isDirty),
    );
  }

  @override
  Future<void> saveHabits(List<HabitModel> habits) async {
    if (habits.isEmpty) {
      // Preserve historical habitCompletions so deleted habits do not corrupt
      // heatmap/streak history.
      await db.habitDao.clearHabitsOnly();
      _cachedHabits = [];
      return;
    }

    final companions = habits.asMap().entries.map((e) {
      return _modelToCompanion(e.value, e.key);
    }).toList();

    await db.habitDao.syncHabits(companions);
    _cachedHabits = List.from(habits);
  }

  @override
  Future<void> markHabitsClean(Map<String, int> syncedUpdatedAtMs) async {
    if (syncedUpdatedAtMs.isEmpty) return;
    await db.habitDao.markHabitsClean(syncedUpdatedAtMs);
    for (int i = 0; i < _cachedHabits.length; i++) {
      final h = _cachedHabits[i];
      final syncedTs = syncedUpdatedAtMs[h.id];
      if (syncedTs != null &&
          h.updatedAt?.millisecondsSinceEpoch == syncedTs) {
        _cachedHabits[i] = h.copyWith(isDirty: false);
      }
    }
  }

  @override
  Future<void> saveHabitCompletionHistory(
    String habitId,
    bool isCompleted, {
    String? habitName,
  }) async {
    final String today = todaysDateFormatted();
    await db.habitHistoryDao.recordCompletion(habitId, today, isCompleted);
    markHistoryDateDirty(today);
  }

  @override
  Future<void> renameHabitHistory(
    String habitId,
    String oldName,
    String newName,
  ) async {
    final habit = await db.habitDao.getHabitById(habitId);
    if (habit != null) {
      final now = HabitModel.normalizeTimestamp(DateTime.now());
      await db.habitDao.updateHabit(
        HabitsCompanion(
          id: Value(habitId),
          name: Value(newName),
          updatedAt: Value(now),
          updatedAtMs: Value(now.millisecondsSinceEpoch),
          isDirty: const Value(true),
        ),
      );
      await fetchHabitsFromDb();
    }
  }

  @override
  Future<void> saveHabitStrength(String dateStr, String strength) async {
    await db.habitHistoryDao.setMetadata(
      '${HabitStorage.habitStrengthPrefix}_$dateStr',
      strength,
    );
  }

  @override
  Future<Map<DateTime, int>> getHeatmapData() async {
    final heatmap = await db.habitHistoryDao.getHeatmapData();
    final metaStrengths = await db.habitHistoryDao.getAllStrengthMetadata();
    for (final entry in metaStrengths.entries) {
      final dateStr = entry.key;
      if (dateStr.length == 8) {
        try {
          final yyyy = int.parse(dateStr.substring(0, 4));
          final mm = int.parse(dateStr.substring(4, 6));
          final dd = int.parse(dateStr.substring(6, 8));
          final date = DateTime(yyyy, mm, dd);
          final rate = double.tryParse(entry.value) ?? 0.0;
          int strength = (rate * 10).toInt();
          if (strength == 0 && rate > 0) strength = 1;
          if (!heatmap.containsKey(date) ||
              (heatmap[date] == 0 && strength > 0)) {
            heatmap[date] = strength;
          }
        } catch (e) {
          AppLogger.warning('Skipping malformed heatmap date entry: ${entry.key}', tag: 'HabitSqlLocalDataSource', error: e);
        }
      }
    }
    return heatmap;
  }

  @override
  Future<Map<String, String>> getAllHabitStrengths() async {
    final heatmap = await getHeatmapData();
    final result = heatmap.map(
      (k, v) => MapEntry(convertDateTimeToString(k), (v / 10).toString()),
    );
    final metaStrengths = await db.habitHistoryDao.getAllStrengthMetadata();
    for (final entry in metaStrengths.entries) {
      if (!result.containsKey(entry.key)) {
        result[entry.key] = entry.value;
      }
    }
    return result;
  }

  @override
  Future<Map<String, Map<DateTime, bool>>> getHabitHistoryMap(int days) async {
    return await db.habitHistoryDao.getHabitHistoryMap(days);
  }

  @override
  Future<Map<String, Map<String, bool>>> getAllHabitCompletions() async {
    return await db.habitHistoryDao.getAllCompletionsGroupedByDate();
  }

  @override
  Future<void> saveAllHabitCompletions(
    Map<String, Map<String, bool>> completions,
  ) async {
    await db.habitHistoryDao.saveBulkCompletions(completions);
  }

  @override
  Future<Map<String, int>> getCompletionStatusForDate(DateTime date) async {
    final dateStr = convertDateTimeToString(date);
    return await db.habitHistoryDao.getCompletionStatusForDate(dateStr);
  }

  @override
  Future<DateTime?> getLastResetDate() async {
    final val = await db.habitHistoryDao.getMetadata(
      HabitStorage.lastResetDateKey,
    );
    return val != null ? DateTime.tryParse(val) : null;
  }

  @override
  Future<void> saveLastResetDate(DateTime date) async {
    await db.habitHistoryDao.setMetadata(
      HabitStorage.lastResetDateKey,
      date.toIso8601String(),
    );
  }

  @override
  void updateStartDate(String date) {
    if (date.length != 8) return;
    _cachedStartDate = date;
    _hasPersistedStartDate = true;
    db.habitHistoryDao.setMetadata(HabitStorage.startDayKey, date);
  }

  @override
  bool hasPersistedStartDate() => _hasPersistedStartDate;

  @override
  Future<void> saveAllHabitStrengths(Map<String, String> strengths) async {
    if (strengths.isEmpty) return;
    await db.batch((b) {
      for (var entry in strengths.entries) {
        b.insert(
          db.appMetadata,
          AppMetadataCompanion(
            key: Value('${HabitStorage.habitStrengthPrefix}_${entry.key}'),
            value: Value(entry.value),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  @override
  String getStartDate() {
    return _cachedStartDate;
  }

  @override
  Future<void> incrementDayCount([int amount = 1]) async {
    final val = await db.habitHistoryDao.getMetadata(HabitStorage.dayCountKey);
    final count = int.tryParse(val ?? '1') ?? 1;
    await db.habitHistoryDao.setMetadata(
      HabitStorage.dayCountKey,
      (count + amount).toString(),
    );
  }

  @override
  Future<void> saveHabitCompletionToHistory(
    String habitIdOrName,
    bool isCompleted,
    DateTime date, {
    String? habitName,
  }) async {
    final dateStr = convertDateTimeToString(date);
    await db.habitHistoryDao.recordCompletion(
      habitIdOrName,
      dateStr,
      isCompleted,
    );
    markHistoryDateDirty(dateStr);
  }

  @override
  List<String> getLocalTombstones() => List.unmodifiable(_tombstones);

  @override
  void addLocalTombstones(List<String> ids) {
    final existing = _tombstones.toSet();
    bool changed = false;
    for (final id in ids) {
      if (existing.add(id)) {
        _tombstones.add(id);
        changed = true;
      }
    }
    if (changed) {
      _persistTombstones();
    }
  }

  @override
  void removeLocalTombstones(List<String> acknowledgedIds) {
    if (acknowledgedIds.isEmpty) return;
    final ackSet = acknowledgedIds.toSet();
    final before = _tombstones.length;
    _tombstones.removeWhere(ackSet.contains);
    if (_tombstones.length != before) {
      _persistTombstones();
    }
  }

  @override
  void clearLocalTombstones() {
    _tombstones.clear();
    _persistTombstones();
  }

  Future<void> _persistTombstones() async {
    try {
      await db.habitHistoryDao.setMetadata(
        _persistentTombstonesKey,
        jsonEncode(_tombstones),
      );
    } catch (e, stack) {
      AppLogger.warning('Failed to persist tombstones to database', tag: 'HabitSqlLocalDataSource', error: e, stackTrace: stack);
    }
  }

  @override
  Set<String> getDirtyHistoryDates() => Set.unmodifiable(_dirtyHistoryDates);

  @override
  void markHistoryDateDirty(String dateStr) {
    if (dateStr.length != 8) return;
    if (_dirtyHistoryDates.add(dateStr)) {
      _persistDirtyHistoryDates();
    }
  }

  @override
  void removeDirtyHistoryDates(Set<String> acknowledgedDates) {
    if (acknowledgedDates.isEmpty) return;
    final before = _dirtyHistoryDates.length;
    _dirtyHistoryDates.removeAll(acknowledgedDates);
    if (_dirtyHistoryDates.length != before) {
      _persistDirtyHistoryDates();
    }
  }

  Future<void> _persistDirtyHistoryDates() async {
    try {
      await db.habitHistoryDao.setMetadata(
        _dirtyHistoryDatesKey,
        jsonEncode(_dirtyHistoryDates.toList()),
      );
    } catch (e, stack) {
      AppLogger.warning('Failed to persist dirty history dates to database', tag: 'HabitSqlLocalDataSource', error: e, stackTrace: stack);
    }
  }

  @override
  String? getLastUserId() => _lastUserId;

  void setLastUserId(String? userId) {
    _lastUserId = userId;
  }

  @override
  Future<void> clearAllData({
    String? earliestDateStr,
    bool backupBeforeClear = false,
    String? userId,
  }) async {
    if (backupBeforeClear && vaultDataSource != null) {
      final uid = userId ?? _lastUserId;
      if (uid != null && uid.isNotEmpty) {
        final snapshot = await createSnapshot(userId: uid);
        await vaultDataSource!.saveBackup(snapshot);
      }
    }
    await db.habitDao.clearAllHabits();
    await db.habitHistoryDao.clearAllHistory();
    await db.habitHistoryDao.setMetadata(HabitStorage.startDayKey, '');
    _cachedHabits.clear();
    _dirtyHistoryDates.clear();
    await _persistDirtyHistoryDates();
    _cachedStartDate = todaysDateFormatted();
    _hasPersistedStartDate = false;
    clearLocalTombstones();
  }

  @override
  Future<HabitVaultData> createSnapshot({required String userId}) async {
    final habits = await fetchHabitsFromDb();
    final strengths = await getAllHabitStrengths();
    final lastReset = await getLastResetDate();
    final dayCountStr = await db.habitHistoryDao.getMetadata(
      HabitStorage.dayCountKey,
    );

    return HabitVaultData(
      userId: userId,
      habits: List<HabitModel>.from(habits),
      habitStrengths: Map<String, String>.from(strengths),
      startDay: getStartDate(),
      dayCount: int.tryParse(dayCountStr ?? '1') ?? 1,
      lastResetDate: lastReset?.toIso8601String(),
      tombstones: List<String>.from(getLocalTombstones()),
      backedUpAt: DateTime.now(),
      isSynced: false,
    );
  }

  @override
  Future<void> restoreFromSnapshot(HabitVaultData snapshot) async {
    await clearAllData();
    if (snapshot.habits.isNotEmpty) {
      await saveHabits(snapshot.habits);
    }
    if (snapshot.habitStrengths.isNotEmpty) {
      await saveAllHabitStrengths(snapshot.habitStrengths);
    }
    if (snapshot.startDay.isNotEmpty) {
      updateStartDate(snapshot.startDay);
    }
    await db.habitHistoryDao.setMetadata(
      HabitStorage.dayCountKey,
      snapshot.dayCount.toString(),
    );
    if (snapshot.lastResetDate != null) {
      final parsedDate = DateTime.tryParse(snapshot.lastResetDate!);
      if (parsedDate != null) {
        await saveLastResetDate(parsedDate);
      }
    }
    if (snapshot.tombstones.isNotEmpty) {
      addLocalTombstones(snapshot.tombstones);
    }
  }
}
