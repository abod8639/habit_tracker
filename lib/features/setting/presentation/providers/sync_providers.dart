import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/generated/l10n.dart';

import 'setting_di_providers.dart';

enum SyncStatus {
  idle,
  syncing,
  success,
  error,
}

class SyncState {
  final SyncStatus syncStatus;
  final bool isAutoSyncEnabled;
  final DateTime? lastSyncTime;
  final String errorMessage;
  final Failure? activeFailure;

  const SyncState({
    this.syncStatus = SyncStatus.idle,
    this.isAutoSyncEnabled = true,
    this.lastSyncTime,
    this.errorMessage = '',
    this.activeFailure,
  });

  SyncState copyWith({
    SyncStatus? syncStatus,
    bool? isAutoSyncEnabled,
    DateTime? lastSyncTime,
    String? errorMessage,
    Failure? activeFailure,
    bool clearFailure = false,
  }) {
    return SyncState(
      syncStatus: syncStatus ?? this.syncStatus,
      isAutoSyncEnabled: isAutoSyncEnabled ?? this.isAutoSyncEnabled,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      errorMessage: errorMessage ?? this.errorMessage,
      activeFailure: clearFailure
          ? null
          : (activeFailure ?? this.activeFailure),
    );
  }

  String get syncStatusMessage {
    switch (syncStatus) {
      case SyncStatus.idle:
        return lastSyncTime != null
            ? '${S.current.lastSync}: ${_formatTime(lastSyncTime!)}'
            : S.current.notSyncedYet;
      case SyncStatus.syncing:
        return S.current.syncing;
      case SyncStatus.success:
        return S.current.syncSuccess;
      case SyncStatus.error:
        return errorMessage.isNotEmpty ? errorMessage : S.current.syncFailed;
    }
  }

  static String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    if (difference.inMinutes < 1) return S.current.justNow;
    if (difference.inHours < 1) {
      return S.current.minutesAgo(difference.inMinutes);
    }
    if (difference.inDays < 1) {
      return S.current.hoursAgo(difference.inHours);
    }
    return S.current.daysAgo(difference.inDays);
  }
}

class SyncNotifier extends Notifier<SyncState> {
  bool _isDisposed = false;

  @override
  SyncState build() {
    _isDisposed = false;
    ref.onDispose(() {
      _isDisposed = true;
    });

    Future.microtask(() => loadLastSyncTime());
    return const SyncState();
  }

  Future<void> loadLastSyncTime() async {
    final getLastSync = ref.read(getLastSyncTimeUseCaseProvider);
    final result = await getLastSync();
    if (_isDisposed) return;
    result.fold(
      (_) => null,
      (time) {
        if (!_isDisposed) {
          state = state.copyWith(lastSyncTime: time);
        }
      },
    );
  }

  void toggleAutoSync(bool value) {
    state = state.copyWith(isAutoSyncEnabled: value);
  }

  Future<void> syncHabits() async {
    if (_isDisposed || state.syncStatus == SyncStatus.syncing) return;
    state = state.copyWith(
      syncStatus: SyncStatus.syncing,
      errorMessage: '',
      clearFailure: true,
    );

    final habitRepo = ref.read(habitRepositoryProvider);
    final localResult = await habitRepo.getHabits();
    if (_isDisposed) return;

    final habits = localResult.fold(
      (_) => ref.read(habitNotifierProvider).habits,
      (list) => list,
    );
    final habitsModels = habits.map((e) => HabitModel.fromEntity(e)).toList();
    final result = await manualSync(habitsModels);
    if (_isDisposed) return;

    if (result != null) {
      habitRepo.invalidateHeatmapCache();
      await ref.read(habitNotifierProvider.notifier).refreshData();
    }
  }

  Future<List<HabitModel>?> manualSync(List<HabitModel> localHabits) async {
    final firestore = ref.read(firestoreServiceProvider);
    if (!firestore.isUserLoggedIn) {
      return null;
    }

    try {
      state = state.copyWith(
        syncStatus: SyncStatus.syncing,
        errorMessage: '',
        clearFailure: true,
      );

      final habitRepo = ref.read(habitRepositoryProvider);
      final localTombstones = habitRepo.getLocalTombstones();
      final localStartDay = ref
          .read(habitNotifierProvider.notifier)
          .getStartDay();

      final syncUseCase = ref.read(syncHabitsUseCaseProvider);
      final result = await syncUseCase(
        localHabits,
        localTombstones: localTombstones,
        localStartDay: localStartDay,
      );

      if (_isDisposed) return null;

      return result.fold<List<HabitModel>?>(
        (failure) {
          if (!_isDisposed) {
            state = state.copyWith(
              syncStatus: SyncStatus.error,
              errorMessage: failure.toMessage(),
              activeFailure: failure,
            );
          }
          return null;
        },
        (mergedHabits) {
          habitRepo.clearLocalTombstones();
          habitRepo.markVaultSynced();
          final now = DateTime.now();
          if (!_isDisposed) {
            state = state.copyWith(
              syncStatus: SyncStatus.success,
              lastSyncTime: now,
              errorMessage: '',
              clearFailure: true,
            );
          }
          return mergedHabits;
        },
      );
    } catch (e, stack) {
      if (!_isDisposed) {
        final failure = NetworkErrorHandler.handle(e, stack);
        state = state.copyWith(
          syncStatus: SyncStatus.error,
          errorMessage: failure.toMessage(),
          activeFailure: failure,
        );
      }
      return null;
    }
  }

  Future<List<HabitModel>?> autoSync(List<HabitModel> localHabits) async {
    if (!state.isAutoSyncEnabled) return null;
    final firestore = ref.read(firestoreServiceProvider);
    if (!firestore.isUserLoggedIn) return null;

    try {
      state = state.copyWith(syncStatus: SyncStatus.syncing);

      final habitRepo = ref.read(habitRepositoryProvider);
      final localTombstones = habitRepo.getLocalTombstones();
      final localStartDay = ref
          .read(habitNotifierProvider.notifier)
          .getStartDay();

      final syncUseCase = ref.read(syncHabitsUseCaseProvider);
      final result = await syncUseCase(
        localHabits,
        localTombstones: localTombstones,
        localStartDay: localStartDay,
      );

      if (_isDisposed) return null;

      return result.fold<List<HabitModel>?>(
        (failure) {
          if (!_isDisposed) {
            state = state.copyWith(
              syncStatus: SyncStatus.error,
              errorMessage: failure.toMessage(),
              activeFailure: failure,
            );
          }
          return null;
        },
        (mergedHabits) {
          habitRepo.clearLocalTombstones();
          habitRepo.markVaultSynced();
          final now = DateTime.now();
          if (!_isDisposed) {
            state = state.copyWith(
              syncStatus: SyncStatus.success,
              lastSyncTime: now,
              errorMessage: '',
              clearFailure: true,
            );
          }
          return mergedHabits;
        },
      );
    } catch (e, stack) {
      if (!_isDisposed) {
        final failure = NetworkErrorHandler.handle(e, stack);
        state = state.copyWith(
          syncStatus: SyncStatus.error,
          errorMessage: failure.toMessage(),
          activeFailure: failure,
        );
      }
      return null;
    }
  }
}

final syncNotifierProvider = NotifierProvider<SyncNotifier, SyncState>(() {
  return SyncNotifier();
});

/// Exposes active sync [Failure] for floating SnackBar notifications and retry actions.
final syncFailureProvider = Provider<Failure?>((ref) {
  return ref.watch(syncNotifierProvider.select((s) => s.activeFailure));
});
