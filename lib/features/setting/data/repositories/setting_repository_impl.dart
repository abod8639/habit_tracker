import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/services/gemini_service.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/data/datasources/i_habit_local_data_source.dart';
import '../../domain/repositories/setting_repository.dart';
import '../datasources/setting_local_datasource.dart';
import '../datasources/setting_remote_datasource.dart';

class SettingRepositoryImpl implements SettingRepository {
  final SettingLocalDataSource localDataSource;
  final SettingRemoteDataSource remoteDataSource;
  final IHabitLocalDataSource habitLocalDataSource;

  SettingRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.habitLocalDataSource,
  });

  static const Duration _remoteTimeout = Duration(seconds: 15);
  static const Duration _localTimeout = Duration(seconds: 5);
  Future<Either<Failure, List<HabitModel>>>? _inFlightSync;

  @override
  Future<Either<Failure, String>> getLanguage() {
    return NetworkErrorHandler.guard(() async {
      return await localDataSource.getLanguage().timeout(_localTimeout);
    });
  }

  @override
  Future<Either<Failure, void>> saveLanguage(String languageCode) {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.saveLanguage(languageCode).timeout(_localTimeout);
    });
  }

  @override
  Future<Either<Failure, bool>> isNotificationEnabled() {
    return NetworkErrorHandler.guard(() async {
      return localDataSource.isNotificationEnabled();
    });
  }

  @override
  Future<Either<Failure, void>> setNotificationEnabled(bool enabled) {
    return NetworkErrorHandler.guard(() async {
      await localDataSource
          .setNotificationEnabled(enabled)
          .timeout(_localTimeout);
    });
  }

  @override
  Future<Either<Failure, TimeOfDay?>> getNotificationTime() {
    return NetworkErrorHandler.guard(() async {
      return localDataSource.getNotificationTime();
    });
  }

  @override
  Future<Either<Failure, void>> setNotificationTime(TimeOfDay time) {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.setNotificationTime(time).timeout(_localTimeout);
    });
  }

  @override
  Future<Either<Failure, List<HabitModel>>> syncHabits(
    List<HabitModel> localHabits, {
    List<String>? localTombstones,
    String? localStartDay,
  }) {
    // Single-flight guard: concurrent callers (AuthNotifier, manual sync,
    // autoSync) share the active run instead of racing Firestore writes.
    final active = _inFlightSync;
    if (active != null) {
      return active;
    }

    final future = _performSyncHabits(
      localHabits,
      localTombstones: localTombstones,
      localStartDay: localStartDay,
    );
    _inFlightSync = future;
    future.whenComplete(() {
      if (identical(_inFlightSync, future)) {
        _inFlightSync = null;
      }
    });
    return future;
  }

  Future<Either<Failure, List<HabitModel>>> _performSyncHabits(
    List<HabitModel> localHabits, {
    List<String>? localTombstones,
    String? localStartDay,
  }) {
    return NetworkErrorHandler.guard(() async {
      // 1. Ensure local DB metadata (startDay, tombstones, dirty dates) is loaded.
      await habitLocalDataSource.init().timeout(_localTimeout);

      // Re-read authoritative local habits from SQLite so dirty/hasExactCreatedAt
      // flags are never lost via HabitEntity round-trips.
      final freshLocalHabits = await habitLocalDataSource
          .fetchHabitsFromDb()
          .timeout(_localTimeout);
      final effectiveLocalHabits = freshLocalHabits.isNotEmpty
          ? freshLocalHabits
          : localHabits;

      final tombstoneSnapshot = List<String>.from(
        (localTombstones ?? habitLocalDataSource.getLocalTombstones()).toSet(),
      );
      final dirtyHistorySnapshot = Set<String>.from(
        habitLocalDataSource.getDirtyHistoryDates(),
      );

      // Only pass localStartDay when persisted locally or explicitly older than today.
      final String? effectiveStartDay = localStartDay ??
          (habitLocalDataSource.hasPersistedStartDate()
              ? habitLocalDataSource.getStartDate()
              : null);

      // 2. Sync habits via remote with timeout
      final syncResult = await remoteDataSource
          .syncHabitsWithResult(
            effectiveLocalHabits,
            localTombstones: tombstoneSnapshot,
            localStartDay: effectiveStartDay,
          )
          .timeout(
            _remoteTimeout,
            onTimeout: () {
              throw const TimeoutAppException('Syncing habits timed out');
            },
          );

      // 3. Acknowledge ONLY the tombstones and dirty timestamps that actually synced.
      if (syncResult.acknowledgedTombstones.isNotEmpty) {
        habitLocalDataSource.removeLocalTombstones(
          syncResult.acknowledgedTombstones,
        );
      }

      // Preserve any habits added or deleted locally while sync was in flight
      final currentDbHabits = await habitLocalDataSource
          .fetchHabitsFromDb()
          .timeout(_localTimeout);
      final currentTombstones = habitLocalDataSource.getLocalTombstones().toSet();
      final currentDirtyMap = {
        for (final h in currentDbHabits)
          if (h.isDirty) h.id: h,
      };

      final mergedToSave = <HabitModel>[];
      final seenIds = <String>{};
      for (final synced in syncResult.mergedHabits) {
        if (currentTombstones.contains(synced.id)) continue;
        final syncedTs = syncResult.syncedHabitUpdatedAtMs[synced.id];
        final currentDirty = currentDirtyMap[synced.id];
        if (currentDirty != null &&
            currentDirty.updatedAt?.millisecondsSinceEpoch != syncedTs) {
          // Local edit happened while sync was in flight; keep newer local copy.
          mergedToSave.add(currentDirty);
        } else {
          mergedToSave.add(synced);
        }
        seenIds.add(synced.id);
      }
      // Keep brand-new local habits added while sync was in flight
      for (final h in currentDbHabits) {
        if (!seenIds.contains(h.id) &&
            h.isDirty &&
            !currentTombstones.contains(h.id)) {
          mergedToSave.add(h);
        }
      }

      await habitLocalDataSource
          .saveHabits(mergedToSave)
          .timeout(_localTimeout);

      // 4. Persist earliest valid startDay locally
      final resolvedStartDay = syncResult.resolvedStartDay;
      if (resolvedStartDay != null && resolvedStartDay.length == 8) {
        final localCurrent = habitLocalDataSource.hasPersistedStartDate()
            ? habitLocalDataSource.getStartDate()
            : null;
        if (localCurrent == null ||
            resolvedStartDay.compareTo(localCurrent) < 0) {
          habitLocalDataSource.updateStartDate(resolvedStartDay);
        }
      }

      // 5. Sync and persist history (Heatmap + per-habit completions)
      if (remoteDataSource.isUserLoggedIn) {
        final localHistory = await habitLocalDataSource.getAllHabitStrengths();
        final localCompletions = await habitLocalDataSource
            .getAllHabitCompletions();

        final historyBundle = await remoteDataSource
            .syncHabitHistoryWithCompletions(
              localRates: localHistory,
              localCompletions: localCompletions,
              dirtyDates: dirtyHistorySnapshot,
            )
            .timeout(
              _remoteTimeout,
              onTimeout: () {
                throw const TimeoutAppException(
                  'Syncing habit history timed out',
                );
              },
            );

        await habitLocalDataSource
            .saveAllHabitStrengths(historyBundle.rates)
            .timeout(_localTimeout);

        await habitLocalDataSource
            .saveAllHabitCompletions(historyBundle.completions)
            .timeout(_localTimeout);

        if (historyBundle.acknowledgedDates.isNotEmpty) {
          habitLocalDataSource.removeDirtyHistoryDates(
            historyBundle.acknowledgedDates,
          );
        }

        // 6. Sync AI API key (non-fatal if settings write/read fails)
        try {
          final localKey = localDataSource.getCustomGeminiApiKey();
          final remoteKey = await remoteDataSource
              .downloadCustomApiKey()
              .timeout(_remoteTimeout);

          if ((localKey == null || localKey.trim().isEmpty) &&
              remoteKey != null &&
              remoteKey.trim().isNotEmpty) {
            await localDataSource
                .saveCustomGeminiApiKey(remoteKey.trim())
                .timeout(_localTimeout);
          } else if (localKey != null &&
              localKey.trim().isNotEmpty &&
              (remoteKey == null || remoteKey.trim().isEmpty)) {
            await remoteDataSource
                .uploadCustomApiKey(localKey.trim())
                .timeout(_remoteTimeout);
          }
        } catch (e, stack) {
          // Do not abort habit & history sync if AI key sync fails
          AppLogger.warning(
            'AI API key sync failed during habit sync',
            tag: 'SettingRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }

      return mergedToSave;
    });
  }

  @override
  Future<Either<Failure, DateTime?>> getLastSyncTime() {
    return NetworkErrorHandler.guard(() async {
      return await remoteDataSource.getLastSyncTime().timeout(_remoteTimeout);
    });
  }

  @override
  Future<Either<Failure, String?>> getCustomApiKey() {
    return NetworkErrorHandler.guard(() async {
      var key = localDataSource.getCustomGeminiApiKey();
      if (key == null || key.trim().isEmpty) {
        final remoteKey = await remoteDataSource.downloadCustomApiKey().timeout(
          _remoteTimeout,
        );
        if (remoteKey != null && remoteKey.trim().isNotEmpty) {
          key = remoteKey.trim();
          await localDataSource
              .saveCustomGeminiApiKey(key)
              .timeout(_localTimeout);
        }
      }
      return key;
    });
  }

  @override
  Future<Either<Failure, void>> saveCustomApiKey(String key) {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.saveCustomGeminiApiKey(key).timeout(_localTimeout);
      await remoteDataSource.uploadCustomApiKey(key).timeout(_remoteTimeout);
    });
  }

  @override
  Future<Either<Failure, void>> clearCustomApiKey() {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.clearCustomGeminiApiKey().timeout(_localTimeout);
      await remoteDataSource.deleteCustomApiKey().timeout(_remoteTimeout);
    });
  }

  @override
  Future<Either<Failure, String>> getCustomModel() {
    return NetworkErrorHandler.guard(() async {
      final model = localDataSource.getCustomGeminiModel();
      return model ?? GeminiService.effectiveModelName;
    });
  }

  @override
  Future<Either<Failure, void>> saveCustomModel(String? model) {
    return NetworkErrorHandler.guard(() async {
      await localDataSource.saveCustomGeminiModel(model).timeout(_localTimeout);
      GeminiService.setCustomModel(model);
    });
  }

  @override
  Future<Either<Failure, void>> clearAllData() {
    return NetworkErrorHandler.guard(() async {
      // 1. Clear Remote Data if logged in
      if (remoteDataSource.isUserLoggedIn) {
        await remoteDataSource.deleteAllUserData().timeout(_remoteTimeout);
      }

      // 2. Clear Local Data
      await localDataSource.clearAllData().timeout(_localTimeout);
      await habitLocalDataSource.clearAllData().timeout(_localTimeout);
    });
  }
}
