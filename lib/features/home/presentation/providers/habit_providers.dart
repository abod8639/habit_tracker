import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_offline_vault_datasource.dart';
import 'package:habit_tracker/features/home/data/models/date_time.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/data/repositories/habit_repository_impl.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/features/home/domain/usecases/add_habit_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/add_multiple_habits_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/clear_local_habits_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/delete_habit_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/delete_multiple_habits_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/edit_habit_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/get_completion_status_for_date_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/get_habits_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/get_heatmap_data_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/get_start_date_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/increment_day_count_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/is_user_logged_in_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/reorder_habits_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/reset_daily_habits_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/toggle_habit_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/update_habit_color_usecase.dart';
import 'package:habit_tracker/features/home/domain/usecases/update_habit_order_usecase.dart';
import 'habit_state.dart';

import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_sql_local_data_source.dart';
import 'package:habit_tracker/features/home/data/datasources/i_habit_local_data_source.dart';
import 'package:habit_tracker/features/setting/presentation/providers/setting_providers.dart';

// Data Sources
final habitVaultDataSourceProvider = Provider<HabitOfflineVaultDataSource>((
  ref,
) {
  final storage = ref.watch(keyValueStorageProvider);
  return HabitOfflineVaultDataSource(storage);
});

final habitSqlLocalDataSourceProvider = Provider<HabitSqlLocalDataSource>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  final vaultDataSource = ref.watch(habitVaultDataSourceProvider);
  return HabitSqlLocalDataSource(db, vaultDataSource: vaultDataSource);
});

final habitLocalDataSourceProvider = Provider<IHabitLocalDataSource>((ref) {
  return ref.watch(habitSqlLocalDataSourceProvider);
});

// Repository
final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  final localDataSource = ref.watch(habitLocalDataSourceProvider);
  final firestoreService = ref.watch(firestoreServiceProvider);
  final vaultDataSource = ref.watch(habitVaultDataSourceProvider);
  return HabitRepositoryImpl(
    localDataSource: localDataSource,
    firestoreService: firestoreService,
    vaultDataSource: vaultDataSource,
  );
});

// Use Cases
final getHabitsUseCaseProvider = Provider<GetHabitsUseCase>((ref) {
  return GetHabitsUseCase(ref.watch(habitRepositoryProvider));
});

final addHabitUseCaseProvider = Provider<AddHabitUseCase>((ref) {
  return AddHabitUseCase(ref.watch(habitRepositoryProvider));
});

final addMultipleHabitsUseCaseProvider = Provider<AddMultipleHabitsUseCase>((
  ref,
) {
  return AddMultipleHabitsUseCase(ref.watch(habitRepositoryProvider));
});

final editHabitUseCaseProvider = Provider<EditHabitUseCase>((ref) {
  return EditHabitUseCase(ref.watch(habitRepositoryProvider));
});

final deleteHabitUseCaseProvider = Provider<DeleteHabitUseCase>((ref) {
  return DeleteHabitUseCase(ref.watch(habitRepositoryProvider));
});

final deleteMultipleHabitsUseCaseProvider =
    Provider<DeleteMultipleHabitsUseCase>((ref) {
      return DeleteMultipleHabitsUseCase(ref.watch(habitRepositoryProvider));
    });

final toggleHabitUseCaseProvider = Provider<ToggleHabitUseCase>((ref) {
  return ToggleHabitUseCase(ref.watch(habitRepositoryProvider));
});

final reorderHabitsUseCaseProvider = Provider<ReorderHabitsUseCase>((ref) {
  return ReorderHabitsUseCase(ref.watch(habitRepositoryProvider));
});

final getHeatmapDataUseCaseProvider = Provider<GetHeatmapDataUseCase>((ref) {
  return GetHeatmapDataUseCase(ref.watch(habitRepositoryProvider));
});

final isUserLoggedInUseCaseProvider = Provider<IsUserLoggedInUseCase>((ref) {
  return IsUserLoggedInUseCase(ref.watch(habitRepositoryProvider));
});

final updateHabitColorUseCaseProvider = Provider<UpdateHabitColorUseCase>((
  ref,
) {
  return UpdateHabitColorUseCase(
    repository: ref.watch(habitRepositoryProvider),
  );
});

final updateHabitOrderUseCaseProvider = Provider<UpdateHabitOrderUseCase>((
  ref,
) {
  return UpdateHabitOrderUseCase(
    repository: ref.watch(habitRepositoryProvider),
  );
});

final resetDailyHabitsUseCaseProvider = Provider<ResetDailyHabitsUseCase>((
  ref,
) {
  return ResetDailyHabitsUseCase(ref.watch(habitRepositoryProvider));
});

final getCompletionStatusForDateUseCaseProvider =
    Provider<GetCompletionStatusForDateUseCase>((ref) {
      return GetCompletionStatusForDateUseCase(
        ref.watch(habitRepositoryProvider),
      );
    });

final getStartDateUseCaseProvider = Provider<GetStartDateUseCase>((ref) {
  return GetStartDateUseCase(ref.watch(habitRepositoryProvider));
});

final incrementDayCountUseCaseProvider = Provider<IncrementDayCountUseCase>((
  ref,
) {
  return IncrementDayCountUseCase(ref.watch(habitRepositoryProvider));
});

final clearLocalHabitsUseCaseProvider = Provider<ClearLocalHabitsUseCase>((
  ref,
) {
  return ClearLocalHabitsUseCase(ref.watch(habitRepositoryProvider));
});

// Habit Notifier
class HabitNotifier extends Notifier<HabitState> {
  Timer? _midnightTimer;
  Timer? _periodicCheckTimer;
  AppLifecycleListener? _lifecycleListener;
  Future<bool>? _resettingFuture;

  @override
  HabitState build() {
    _cleanupTimers();

    _scheduleMidnightTimer();

    _periodicCheckTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => checkAndResetDailyHabits(),
    );

    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        checkAndResetDailyHabits();
        _scheduleMidnightTimer();
      },
    );

    ref.onDispose(() {
      _cleanupTimers();
    });

    Future.microtask(() => _initialize());

    return const HabitState();
  }

  void _cleanupTimers() {
    _midnightTimer?.cancel();
    _midnightTimer = null;
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = null;
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
  }

  void _scheduleMidnightTimer() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final durationToMidnight =
        nextMidnight.difference(now) + const Duration(milliseconds: 500);

    _midnightTimer = Timer(durationToMidnight, () async {
      await checkAndResetDailyHabits();
      _scheduleMidnightTimer();
    });
  }

  Future<void> retry() => _initialize();

  void clearActiveFailure() {
    state = state.copyWith(clearActiveFailure: true, errorMessage: '');
  }

  Future<void> _initialize() async {
    try {
      state = state.copyWith(
        isLoading: true,
        errorMessage: '',
        clearActiveFailure: true,
      );
      await _executeDailyReset();
      if (!ref.mounted) return;

      await Future.wait([
        _loadHabits(),
        _loadLocalHeatmap(),
      ]);
      if (!ref.mounted) return;

      _updateHomeWidget();
      state = state.copyWith(isInitialized: true, isLoading: false);

      // Sync remote heatmap in background so weak/offline networks never block UI display.
      unawaited(_loadRemoteHeatmap());
    } catch (e, stack) {
      if (!ref.mounted) return;
      final failure = NetworkErrorHandler.handle(e, stack);
      state = state.copyWith(
        isLoading: false,
        activeFailure: failure,
        errorMessage: failure.toMessage(),
      );
    }
  }

  Future<void> _loadHabits() async {
    final getHabits = ref.read(getHabitsUseCaseProvider);
    final result = await getHabits();
    if (!ref.mounted) return;
    result.fold(
      (failure) {
        if (!ref.mounted) return;
        state = state.copyWith(
          activeFailure: failure,
          errorMessage: failure.toMessage(),
        );
      },
      (loaded) {
        if (!ref.mounted) return;
        state = state.copyWith(habits: loaded, clearActiveFailure: true);
        _syncNotifications();
      },
    );
  }

  void _syncNotifications() {
    try {
      if (!ref.mounted) return;
      final totalCount = state.habits.length;
      final remainingCount = state.habits.where((h) => !h.isCompleted).length;
      ref.read(notificationNotifierProvider.notifier).syncWithHabits(
        remainingCount: remainingCount,
        totalCount: totalCount,
      );
    } catch (e, stack) {
      AppLogger.warning(
        'HabitNotifier: Skipping notification sync: $e',
        tag: 'HabitNotifier',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> _loadLocalHeatmap() async {
    final getHeatmap = ref.read(getHeatmapDataUseCaseProvider);
    final result = await getHeatmap();
    if (!ref.mounted) return;
    result.fold(
      (failure) {
        if (ref.mounted) {
          state = state.copyWith(
            activeFailure: failure,
            errorMessage: failure.toMessage(),
          );
        }
      },
      (data) {
        if (ref.mounted) {
          state = state.copyWith(localHeatmapDateSet: data);
        }
      },
    );
  }

  Future<void> _loadRemoteHeatmap() async {
    final firestore = ref.read(firestoreServiceProvider);
    if (!firestore.isUserLoggedIn) return;

    try {
      final remoteData = await firestore.downloadHabitHistory().timeout(
        const Duration(seconds: 5),
      );
      if (!ref.mounted) return;
      final Map<DateTime, int> parsed = {};

      for (var entry in remoteData.entries) {
        if (entry.key.length == 8) {
          final yyyy = int.parse(entry.key.substring(0, 4));
          final mm = int.parse(entry.key.substring(4, 6));
          final dd = int.parse(entry.key.substring(6, 8));
          final strength = double.tryParse(entry.value) ?? 0.0;
          int parsedStrength = (strength * 10).toInt();
          if (parsedStrength == 0 && strength > 0) {
            parsedStrength = 1;
          }
          parsed[DateTime(yyyy, mm, dd)] = parsedStrength;
        }
      }
      if (!ref.mounted) return;
      state = state.copyWith(remoteHeatmapDateSet: parsed);
      _updateHomeWidget();
    } catch (e, stack) {
      AppLogger.warning('Failed to sync remote heatmap into state', tag: 'HabitNotifier', error: e, stackTrace: stack);
    }
  }

  Future<bool> _executeDailyReset() async {
    if (_resettingFuture != null) {
      return await _resettingFuture!;
    }

    final completer = Completer<bool>();
    _resettingFuture = completer.future;

    try {
      final resetUseCase = ref.read(resetDailyHabitsUseCaseProvider);
      final result = await resetUseCase();
      final didReset = result.fold((_) => false, (v) => v);
      if (!completer.isCompleted) completer.complete(didReset);
      return didReset;
    } catch (e) {
      if (!completer.isCompleted) completer.complete(false);
      return false;
    } finally {
      _resettingFuture = null;
    }
  }

  Future<void> checkAndResetDailyHabits() async {
    final didReset = await _executeDailyReset();
    if (didReset && ref.mounted) {
      await refreshData();
    }
  }

  Future<void> refreshData() async {
    await Future.wait([
      _loadHabits(),
      _loadLocalHeatmap(),
    ]);
    if (!ref.mounted) return;
    _updateHomeWidget();
    unawaited(_loadRemoteHeatmap());
  }

  Future<void> addHabit(String name) async {
    if (name.trim().isEmpty) return;
    final addUseCase = ref.read(addHabitUseCaseProvider);
    final result = await addUseCase(name);
    if (!ref.mounted) return;
    await result.fold(
      (failure) async => state = state.copyWith(
        activeFailure: failure,
        errorMessage: failure.toMessage(),
      ),
      (_) async => await refreshData(),
    );
  }

  Future<bool> addMultipleHabits(List<String> names) async {
    if (names.isEmpty) return false;
    final addUseCase = ref.read(addMultipleHabitsUseCaseProvider);
    final result = await addUseCase(names);
    if (!ref.mounted) return false;
    return result.fold(
      (failure) {
        state = state.copyWith(
          activeFailure: failure,
          errorMessage: failure.toMessage(),
        );
        return false;
      },
      (_) async {
        await refreshData();
        return true;
      },
    );
  }

  Future<void> editHabit(String id, String newName) async {
    final trimmedName = newName.trim();
    if (trimmedName.isEmpty) return;

    final currentHabits = List<HabitEntity>.from(state.habits);
    final index = currentHabits.indexWhere((h) => h.id == id);
    if (index == -1) return;

    final oldHabit = currentHabits[index];
    if (oldHabit.name == trimmedName) return;

    currentHabits[index] = oldHabit.copyWith(name: trimmedName);
    state = state.copyWith(habits: currentHabits);

    final editUseCase = ref.read(editHabitUseCaseProvider);
    final result = await editUseCase(id, trimmedName);
    if (!ref.mounted) return;
    await result.fold(
      (failure) async {
        if (!ref.mounted) return;
        currentHabits[index] = oldHabit;
        state = state.copyWith(
          habits: currentHabits,
          activeFailure: failure,
          errorMessage: failure.toMessage(),
        );
      },
      (_) async => refreshData(),
    );
  }

  Future<void> deleteHabit(String id) async {
    final currentHabits = List<HabitEntity>.from(state.habits);
    final index = currentHabits.indexWhere((h) => h.id == id);
    if (index == -1) return;

    final oldHabit = currentHabits[index];
    currentHabits.removeAt(index);
    state = state.copyWith(habits: currentHabits);
    _updateOptimisticHeatmap();

    final deleteUseCase = ref.read(deleteHabitUseCaseProvider);
    final result = await deleteUseCase(id);
    if (!ref.mounted) return;

    await result.fold(
      (failure) async {
        currentHabits.insert(index, oldHabit);
        state = state.copyWith(
          habits: currentHabits,
          activeFailure: failure,
          errorMessage: failure.toMessage(),
        );
        _updateOptimisticHeatmap();
      },
      (_) async => await refreshData(),
    );
  }

  Future<void> toggleHabit(String id, bool value) async {
    final currentHabits = List<HabitEntity>.from(state.habits);
    final index = currentHabits.indexWhere((h) => h.id == id);
    if (index == -1) return;

    final oldHabit = currentHabits[index];
    currentHabits[index] = oldHabit.copyWith(isCompleted: value);
    state = state.copyWith(habits: currentHabits);
    _updateOptimisticHeatmap();
    _updateHomeWidget();

    final toggleUseCase = ref.read(toggleHabitUseCaseProvider);
    final result = await toggleUseCase(id, value);
    if (!ref.mounted) return;

    await result.fold(
      (failure) async {
        currentHabits[index] = oldHabit;
        state = state.copyWith(
          habits: currentHabits,
          activeFailure: failure,
          errorMessage: failure.toMessage(),
        );
        _updateOptimisticHeatmap();
        _updateHomeWidget();
      },
      (_) async => await refreshData(),
    );
  }

  void _updateOptimisticHeatmap() {
    final today = createDateTimeObject(todaysDateFormatted());
    final total = state.habits.length;
    final completed = state.habits.where((h) => h.isCompleted).length;

    final updatedLocal = Map<DateTime, int>.from(state.localHeatmapDateSet);
    if (total == 0) {
      updatedLocal.remove(today);
    } else {
      double rate = completed / total;
      int strength = (rate * 10).toInt();
      if (strength == 0 && completed > 0) {
        strength = 1;
      }
      updatedLocal[today] = strength;
    }
    state = state.copyWith(localHeatmapDateSet: updatedLocal);
  }

  Future<void> reorderHabits(
    int oldIndex,
    int newIndex, {
    bool isAdjusted = false,
  }) async {
    if (!isAdjusted && newIndex > oldIndex) {
      newIndex -= 1;
    }
    final currentHabits = List<HabitEntity>.from(state.habits);
    final selectedIds = state.selectedHabitIds;

    final draggedItem = currentHabits[oldIndex];
    if (selectedIds.contains(draggedItem.id) && selectedIds.length > 1) {
      final selectedItems = currentHabits
          .where((h) => selectedIds.contains(h.id))
          .toList();
      currentHabits.removeWhere((h) => selectedIds.contains(h.id));
      final insertIndex = newIndex.clamp(0, currentHabits.length);
      currentHabits.insertAll(insertIndex, selectedItems);
    } else {
      final item = currentHabits.removeAt(oldIndex);
      currentHabits.insert(newIndex, item);
    }

    state = state.copyWith(habits: currentHabits);

    final updateOrder = ref.read(updateHabitOrderUseCaseProvider);
    final result = await updateOrder(currentHabits.map((h) => h.id).toList());
    if (!ref.mounted) return;
    result.fold(
      (failure) {
        state = state.copyWith(
          activeFailure: failure,
          errorMessage: failure.toMessage(),
        );
        _loadHabits();
      },
      (_) => null,
    );
  }

  void toggleHabitSelection(String id) {
    final current = List<String>.from(state.selectedHabitIds);
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    state = state.copyWith(selectedHabitIds: current);
  }

  void clearSelection() {
    state = state.copyWith(selectedHabitIds: const []);
  }

  Future<void> deleteSelectedHabits() async {
    final idsToDelete = List<String>.from(state.selectedHabitIds);
    if (idsToDelete.isEmpty) return;

    clearSelection();
    final currentHabits = List<HabitEntity>.from(state.habits);
    currentHabits.removeWhere((h) => idsToDelete.contains(h.id));
    state = state.copyWith(habits: currentHabits);
    _updateOptimisticHeatmap();

    final deleteMultiple = ref.read(deleteMultipleHabitsUseCaseProvider);
    final result = await deleteMultiple(idsToDelete);
    if (!ref.mounted) return;
    result.fold(
      (failure) {
        state = state.copyWith(
          activeFailure: failure,
          errorMessage: failure.toMessage(),
        );
        refreshData();
      },
      (_) => refreshData(),
    );
  }

  Future<void> updateSelectedHabitsColor(Color color) async {
    final ids = List<String>.from(state.selectedHabitIds);
    if (ids.isEmpty) return;

    final colorValue = color.toARGB32();
    final idSet = ids.toSet();

    // 1. Optimistic state update
    final currentHabits = state.habits.map((h) {
      if (idSet.contains(h.id)) {
        return h.copyWith(colorValue: colorValue, updatedAt: DateTime.now());
      }
      return h;
    }).toList();

    state = state.copyWith(habits: currentHabits);
    clearSelection();

    // 2. Persist in a single operation
    final localDataSource = ref.read(habitLocalDataSourceProvider);
    final firestoreService = ref.read(firestoreServiceProvider);

    final models = currentHabits.map((e) => HabitModel.fromEntity(e)).toList();
    await localDataSource.saveHabits(models);

    if (firestoreService.isUserLoggedIn) {
      unawaited(
        firestoreService
            .uploadHabits(models)
            .timeout(const Duration(seconds: 15))
            .catchError((Object e, StackTrace stack) {
              AppLogger.warning(
                'Error uploading updated habit colors',
                tag: 'HabitNotifier',
                error: e,
                stackTrace: stack,
              );
            }),
      );
    }

    _updateHomeWidget();
  }

  Future<Map<String, int>> getCompletionStatusForDate(DateTime date) async {
    final useCase = ref.read(getCompletionStatusForDateUseCaseProvider);
    final result = await useCase(date);
    return result.fold((_) => {'total': 0, 'completed': 0}, (d) => d);
  }

  String getStartDay() {
    final getStart = ref.read(getStartDateUseCaseProvider);
    return state.getStartDay(getStart());
  }

  Future<void> resetToDefaultState({bool backupFirst = true}) async {
    state = state.copyWith(isLoading: true);
    final earliestDate = getStartDay();
    if (backupFirst) {
      final repo = ref.read(habitRepositoryProvider);
      await repo.backupToVault();
    }
    final clearUseCase = ref.read(clearLocalHabitsUseCaseProvider);
    await clearUseCase(earliestDateStr: earliestDate);
    state = const HabitState();
    await refreshData();
  }

  void _updateHomeWidget() {
    final homeWidget = ref.read(homeWidgetServiceProvider);
    homeWidget.updateWidget(
      habits: state.habits,
      heatmapData: state.heatmapDateSet,
    );
  }
}

final habitNotifierProvider = NotifierProvider<HabitNotifier, HabitState>(() {
  return HabitNotifier();
});

/// Computed start day string based on user's earliest completion and stored start day.
final habitStartDayProvider = Provider<String>((ref) {
  final getStart = ref.watch(getStartDateUseCaseProvider);
  final storedStartDay = getStart();
  return ref.watch(
    habitNotifierProvider.select((s) => s.getStartDay(storedStartDay)),
  );
});

/// Exposes the habit state as an [AsyncValue<HabitState>] for safe, declarative UI rendering
/// and crash prevention with fallback UI support.
final asyncHabitProvider = Provider<AsyncValue<HabitState>>((ref) {
  final state = ref.watch(habitNotifierProvider);
  if (!state.isInitialized && state.activeFailure == null) {
    return const AsyncValue.loading();
  }
  if (state.activeFailure != null &&
      !state.isInitialized &&
      state.habits.isEmpty) {
    return AsyncValue.error(state.activeFailure!, StackTrace.current);
  }
  return AsyncValue.data(state);
});
