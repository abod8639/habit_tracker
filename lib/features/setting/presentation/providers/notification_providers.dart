import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/services/notification_service.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/features/setting/domain/entities/smart_notification_content.dart';
import 'package:habit_tracker/generated/l10n.dart';

import 'setting_di_providers.dart';

class NotificationState {
  final bool isNotificationEnabled;
  final bool isStreakNotificationEnabled;
  final TimeOfDay? notificationTime;
  final bool isBatteryOptimizationIgnored;

  const NotificationState({
    this.isNotificationEnabled = false,
    this.isStreakNotificationEnabled = true,
    this.notificationTime,
    this.isBatteryOptimizationIgnored = true,
  });

  NotificationState copyWith({
    bool? isNotificationEnabled,
    bool? isStreakNotificationEnabled,
    TimeOfDay? notificationTime,
    bool? isBatteryOptimizationIgnored,
  }) {
    return NotificationState(
      isNotificationEnabled:
          isNotificationEnabled ?? this.isNotificationEnabled,
      isStreakNotificationEnabled:
          isStreakNotificationEnabled ?? this.isStreakNotificationEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
      isBatteryOptimizationIgnored:
          isBatteryOptimizationIgnored ?? this.isBatteryOptimizationIgnored,
    );
  }
}

class NotificationNotifier extends Notifier<NotificationState> {
  bool _isDisposed = false;

  @override
  NotificationState build() {
    _isDisposed = false;
    ref.onDispose(() {
      _isDisposed = true;
    });

    Future.microtask(() => _loadSettings());
    return const NotificationState();
  }

  Future<void> _loadSettings() async {
    final isEnabledUseCase = ref.read(isNotificationEnabledUseCaseProvider);
    final getTimeUseCase = ref.read(getNotificationTimeUseCaseProvider);

    final enabledResult = await isEnabledUseCase();
    final timeResult = await getTimeUseCase();

    if (_isDisposed) return;

    final isEnabled = enabledResult.getOrElse(() => false);
    final time = timeResult.getOrElse(() => null);
    bool streakEnabled = true;
    try {
      streakEnabled =
          ref.read(settingsStorageServiceProvider).isStreakNotificationEnabled;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to read streak notification preference, defaulting to true',
        tag: 'NotificationNotifier',
        error: e,
        stackTrace: stack,
      );
      streakEnabled = true;
    }

    state = state.copyWith(
      isNotificationEnabled: isEnabled,
      isStreakNotificationEnabled: streakEnabled,
      notificationTime: time,
    );

    if (isEnabled && !_isDisposed) {
      await _syncFromCurrentHabits();
    }

    if (!_isDisposed) {
      await checkBatteryOptimization();
    }
  }

  Future<void> checkBatteryOptimization() async {
    final notificationService = ref.read(notificationServiceProvider);
    if (notificationService != null) {
      final ignored = await notificationService
          .isIgnoringBatteryOptimizations();
      if (!_isDisposed) {
        state = state.copyWith(isBatteryOptimizationIgnored: ignored);
      }
    }
  }

  Future<void> requestBatteryOptimization() async {
    final notificationService = ref.read(notificationServiceProvider);
    if (notificationService != null) {
      await notificationService.requestIgnoreBatteryOptimizations();
      if (!_isDisposed) {
        await checkBatteryOptimization();
      }
    }
  }

  Future<void> openAppSettings() async {
    final notificationService = ref.read(notificationServiceProvider);
    if (notificationService != null) {
      await notificationService.openAppSettings();
    }
  }

  Future<void> _syncFromCurrentHabits() async {
    int remainingCount = 0;
    int totalCount = 0;
    try {
      final habits = ref.read(habitNotifierProvider).habits;
      totalCount = habits.length;
      remainingCount = habits.where((h) => !h.isCompleted).length;
    } catch (e, stack) {
      // HabitNotifier may not be initialized yet; HabitNotifier will push live counts once loaded.
      AppLogger.warning(
        'HabitNotifier not ready while syncing notifications',
        tag: 'NotificationNotifier',
        error: e,
        stackTrace: stack,
      );
    }
    await syncWithHabits(
      remainingCount: remainingCount,
      totalCount: totalCount,
    );
  }

  /// Synchronizes both the smart daily reminder and the 2-stage Streak Saver
  /// notifications (9:00 PM & 10:00 PM) with current habit completion state.
  Future<void> syncWithHabits({
    required int remainingCount,
    required int totalCount,
  }) async {
    if (_isDisposed || !state.isNotificationEnabled) return;

    final notificationService = ref.read(notificationServiceProvider);
    if (notificationService == null) return;

    if (state.notificationTime != null) {
      final smartContent = getSmartNotificationContent(
        remainingCount: remainingCount,
        totalCount: totalCount,
      );
      await notificationService.scheduleDailyNotification(
        id: NotificationService.dailyReminderId,
        title: smartContent.title,
        body: smartContent.body,
        time: state.notificationTime!,
        largeIconAssetPath: NotificationService.dailyTargetSvgAsset,
        largeIconCacheName: 'daily_target',
      );
    }

    if (state.isStreakNotificationEnabled && totalCount > 0) {
      final skipToday = remainingCount <= 0;
      await notificationService.scheduleStreakSaverNotifications(
        stage1Title: S.current.streakWarning9PmTitle,
        stage1Body: skipToday
            ? S.current.streakWarning9PmDefaultBody
            : S.current.streakWarning9PmBody(remainingCount),
        stage2Title: S.current.streakWarning10PmTitle,
        stage2Body: S.current.streakWarning10PmBody,
        skipToday: skipToday,
      );
    } else {
      await notificationService.cancelStreakSaverNotifications();
    }
  }

  Future<void> toggleStreakNotification(bool enabled) async {
    try {
      await ref
          .read(settingsStorageServiceProvider)
          .setStreakNotificationEnabled(enabled);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to persist streak notification preference: $e',
        tag: 'NotificationNotifier',
        error: e,
        stackTrace: stack,
      );
    }

    if (_isDisposed) return;
    state = state.copyWith(isStreakNotificationEnabled: enabled);

    if (state.isNotificationEnabled) {
      await _syncFromCurrentHabits();
    }
  }

  Future<void> toggleNotification(bool enabled) async {
    final notificationService = ref.read(notificationServiceProvider);
    if (enabled && notificationService != null) {
      await notificationService.requestPermissions(
        requestBatteryExemption: true,
      );
      if (!_isDisposed) {
        await checkBatteryOptimization();
      }
    }

    final setEnabled = ref.read(setNotificationEnabledUseCaseProvider);
    await setEnabled(enabled);
    if (_isDisposed) return;

    state = state.copyWith(isNotificationEnabled: enabled);

    if (enabled) {
      if (!_isDisposed) {
        await _syncFromCurrentHabits();
      }
    } else {
      if (notificationService != null) {
        await notificationService.cancelAllNotifications();
      }
    }
  }

  Future<void> setNotificationTime(TimeOfDay time) async {
    final setTime = ref.read(setNotificationTimeUseCaseProvider);
    await setTime(time);
    if (_isDisposed) return;

    state = state.copyWith(notificationTime: time);

    if (state.isNotificationEnabled && !_isDisposed) {
      await _syncFromCurrentHabits();
    }
  }
}

final notificationNotifierProvider =
    NotifierProvider<NotificationNotifier, NotificationState>(() {
      return NotificationNotifier();
    });
