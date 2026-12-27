import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/components/app_confirmation_dialog.dart';
import 'package:habit_tracker/core/contracts/habit_facade_contract.dart';
import 'package:habit_tracker/core/routes/app_router.dart';
import 'package:habit_tracker/core/services/notification_service.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/ai_chat/data/datasources/ai_chat_tools.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:habit_tracker/features/setting/presentation/providers/lang_providers.dart';
import 'package:habit_tracker/generated/l10n.dart';

/// Result returned from retrying a failed [AiActionEntity].
class AiActionRetryResult {
  final bool success;
  final String? newTitle;
  final Map<String, dynamic> newPayload;

  const AiActionRetryResult({
    required this.success,
    this.newTitle,
    required this.newPayload,
  });
}

/// Executes Gemini function-calling tools as well as undo/retry logic for recorded actions.
class AiChatToolExecutor {
  final Ref _ref;
  final AiChatRepository _chatRepository;
  final Future<HabitContextDto?> Function() _getHabitContextSafe;
  final void Function(AiActionEntity action) _recordAction;

  AiChatToolExecutor({
    required Ref ref,
    required AiChatRepository chatRepository,
    required Future<HabitContextDto?> Function() getHabitContextSafe,
    required void Function(AiActionEntity action) recordAction,
  }) : _ref = ref,
       _chatRepository = chatRepository,
       _getHabitContextSafe = getHabitContextSafe,
       _recordAction = recordAction;

  Future<Map<String, Object?>> handleToolCall(
    String functionName,
    Map<String, Object?> args,
  ) async {
    switch (functionName) {
      case AiChatTools.fnGetHabitDetailedStats:
        return _handleGetDetailedStats(args);

      case AiChatTools.fnSaveUserMemoryFact:
        final category = args['category']?.toString() ?? 'note';
        final fact = args['fact']?.toString() ?? '';
        if (fact.trim().isNotEmpty) {
          await _chatRepository.saveUserMemory(category, fact);
        }
        return {'status': 'saved', 'category': category, 'fact': fact};

      case AiChatTools.fnSearchPastDiscussions:
        return _handleSearchPastDiscussions(args);

      case AiChatTools.fnCreateHabit:
        return _handleCreateHabit(args);

      case AiChatTools.fnCreateHabitRoutine:
        return _handleCreateHabitRoutine(args);

      case AiChatTools.fnCompleteHabit:
        return _handleCompleteHabit(args);

      case AiChatTools.fnUpdateHabit:
        return _handleUpdateHabit(args);

      case AiChatTools.fnDeleteHabit:
        return _handleDeleteHabit(args);

      case AiChatTools.fnScheduleHabitReminder:
        return _handleScheduleHabitReminder(args);

      case AiChatTools.fnAnalyzeHabitPerformance:
        return _handleAnalyzeHabitPerformance(args);

      default:
        return {'error': 'Unknown tool function: $functionName'};
    }
  }

  Future<Map<String, Object?>> _handleGetDetailedStats(
    Map<String, Object?> args,
  ) async {
    final context = await _getHabitContextSafe();
    final habits = context?.habits ?? [];
    final nameArg = args['habitName']?.toString().toLowerCase().trim();
    final filtered = nameArg == null || nameArg.isEmpty
        ? habits
        : habits.where((h) => h.name.toLowerCase().contains(nameArg)).toList();
    return {
      'streak': context?.streak ?? 0,
      'bestStreak': context?.bestStreak ?? 0,
      'matchingHabits': filtered
          .map((h) => {'name': h.name, 'isCompleted': h.isCompleted})
          .toList(),
    };
  }

  Future<Map<String, Object?>> _handleSearchPastDiscussions(
    Map<String, Object?> args,
  ) async {
    final query = args['query']?.toString() ?? '';
    final searchResult = await _chatRepository.searchPastDiscussions(query);
    final pastMatches = searchResult.fold(
      (f) => <String>[],
      (msgs) => msgs
          .take(5)
          .map((m) => '${m.isUser ? "User" : "Coach"}: ${m.text}')
          .toList(),
    );
    return {'query': query, 'matches': pastMatches};
  }

  Future<Map<String, Object?>> _handleCreateHabit(
    Map<String, Object?> args,
  ) async {
    final habitName = args['habitName']?.toString().trim() ?? '';
    final isArabic = _ref.read(langNotifierProvider).isArabic;
    if (habitName.isEmpty) {
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.createHabit,
          title: isArabic ? 'اسم العادة فارغ' : 'Habit name is empty',
          habitName: habitName,
          status: AiActionStatus.failed,
          payload: {
            'error': isArabic
                ? 'لا يمكن إنشاء عادة بدون اسم'
                : 'Cannot create habit without a name',
          },
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'error', 'message': 'Habit name cannot be empty'};
    }
    try {
      final success = await _ref
          .read(habitFacadeProvider)
          .addSingleHabit(habitName);
      if (success) {
        _recordAction(
          AiActionEntity(
            id: 'add_${DateTime.now().millisecondsSinceEpoch}',
            type: AiActionType.createHabit,
            title: S.current.aiActionHabitCreated,
            habitName: habitName,
            status: AiActionStatus.completed,
            timestamp: DateTime.now(),
          ),
        );
        return {'status': 'success', 'habitName': habitName};
      }
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.createHabit,
          title: isArabic ? 'تعذر إنشاء العادة' : 'Failed to create habit',
          habitName: habitName,
          status: AiActionStatus.failed,
          payload: {
            'error': isArabic
                ? 'قد تكون العادة موجودة مسبقاً أو تعذر حفظها'
                : 'Habit might already exist or save failed',
          },
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'failed', 'habitName': habitName};
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to create habit via AI tool',
        tag: 'AiChatToolExecutor',
        error: e,
        stackTrace: stack,
      );
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.createHabit,
          title: isArabic ? 'خطأ في إنشاء العادة' : 'Error creating habit',
          habitName: habitName,
          status: AiActionStatus.failed,
          payload: {'error': e.toString()},
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<Map<String, Object?>> _handleCreateHabitRoutine(
    Map<String, Object?> args,
  ) async {
    final rawNames = args['habitNames'];
    final routineName = args['routineName']?.toString().trim();
    final isArabic = _ref.read(langNotifierProvider).isArabic;
    final List<String> habitNames = [];
    if (rawNames is List) {
      for (final item in rawNames) {
        final str = item.toString().trim();
        if (str.isNotEmpty) habitNames.add(str);
      }
    }
    if (habitNames.isEmpty) {
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.createRoutine,
          title: isArabic ? 'قائمة العادات فارغة' : 'Habit list is empty',
          status: AiActionStatus.failed,
          payload: {
            'error': isArabic
                ? 'لم يتم تحديد أي عادات للروتين'
                : 'No habits specified for routine',
          },
          timestamp: DateTime.now(),
        ),
      );
      return {
        'status': 'error',
        'message': 'Habit names list cannot be empty',
      };
    }
    try {
      await _ref.read(habitFacadeProvider).addHabits(habitNames);
      _recordAction(
        AiActionEntity(
          id: 'rout_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.createRoutine,
          title: routineName != null && routineName.isNotEmpty
              ? '${S.current.aiActionRoutineCreated}: $routineName'
              : S.current.aiActionRoutineCreated,
          habitNames: habitNames,
          payload: {'routineName': routineName},
          status: AiActionStatus.completed,
          timestamp: DateTime.now(),
        ),
      );
      return {
        'status': 'success',
        'createdCount': habitNames.length,
        'habitNames': habitNames,
      };
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to create routine via AI tool',
        tag: 'AiChatToolExecutor',
        error: e,
        stackTrace: stack,
      );
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.createRoutine,
          title: isArabic ? 'فشل إنشاء الروتين' : 'Failed to create routine',
          habitNames: habitNames,
          status: AiActionStatus.failed,
          payload: {'error': e.toString()},
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<Map<String, Object?>> _handleCompleteHabit(
    Map<String, Object?> args,
  ) async {
    final habitName = args['habitName']?.toString().trim() ?? '';
    final isArabic = _ref.read(langNotifierProvider).isArabic;
    if (habitName.isEmpty) {
      return {'status': 'error', 'message': 'Habit name is required'};
    }
    final isCompleted = args['isCompleted'] is bool
        ? args['isCompleted'] as bool
        : (args['isCompleted']?.toString().toLowerCase() != 'false');

    try {
      final matchedHabit = await _ref
          .read(habitFacadeProvider)
          .findHabitByName(habitName);
      if (matchedHabit == null) {
        _recordAction(
          AiActionEntity(
            id: 'err_${DateTime.now().millisecondsSinceEpoch}',
            type: AiActionType.completeHabit,
            title: isArabic ? 'العادة غير موجودة' : 'Habit not found',
            habitName: habitName,
            status: AiActionStatus.failed,
            payload: {
              'error': isArabic
                  ? 'لم يتم العثور على عادة باسم "$habitName"'
                  : 'No habit found matching "$habitName"',
              'isCompleted': isCompleted,
            },
            timestamp: DateTime.now(),
          ),
        );
        return {
          'status': 'not_found',
          'habitName': habitName,
          'message': 'No existing habit found matching "$habitName"',
        };
      }

      final canonicalName = matchedHabit.name;
      final success = await _ref
          .read(habitFacadeProvider)
          .toggleHabitByName(canonicalName, isCompleted: isCompleted);

      if (success) {
        _recordAction(
          AiActionEntity(
            id: 'comp_${DateTime.now().millisecondsSinceEpoch}',
            type: AiActionType.completeHabit,
            title: isCompleted
                ? S.current.aiActionHabitCompleted
                : S.current.incomplete,
            habitName: canonicalName,
            payload: {'isCompleted': isCompleted},
            status: AiActionStatus.completed,
            timestamp: DateTime.now(),
          ),
        );
        HapticFeedback.mediumImpact();
        return {
          'status': 'success',
          'habitName': canonicalName,
          'isCompleted': isCompleted,
        };
      }
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.completeHabit,
          title: isArabic
              ? 'تعذر تعديل حالة العادة'
              : 'Failed to update habit status',
          habitName: canonicalName,
          status: AiActionStatus.failed,
          payload: {
            'error': isArabic
                ? 'فشل حفظ حالة الإنجاز'
                : 'Failed to save completion state',
            'isCompleted': isCompleted,
          },
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'failed', 'habitName': canonicalName};
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to complete habit via AI tool',
        tag: 'AiChatToolExecutor',
        error: e,
        stackTrace: stack,
      );
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.completeHabit,
          title: isArabic ? 'خطأ في تعديل العادة' : 'Error updating habit',
          habitName: habitName,
          status: AiActionStatus.failed,
          payload: {'error': e.toString()},
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<Map<String, Object?>> _handleUpdateHabit(
    Map<String, Object?> args,
  ) async {
    final oldName = args['oldName']?.toString().trim() ?? '';
    final newName = args['newName']?.toString().trim() ?? '';
    final isArabic = _ref.read(langNotifierProvider).isArabic;
    if (oldName.isEmpty || newName.isEmpty) {
      return {
        'status': 'error',
        'message': 'Both oldName and newName are required',
      };
    }
    try {
      final success = await _ref
          .read(habitFacadeProvider)
          .editHabitByName(oldName, newName);
      if (success) {
        _recordAction(
          AiActionEntity(
            id: 'upd_${DateTime.now().millisecondsSinceEpoch}',
            type: AiActionType.updateHabit,
            title: S.current.aiActionHabitUpdated,
            habitName: newName,
            payload: {'oldName': oldName, 'newName': newName},
            status: AiActionStatus.completed,
            timestamp: DateTime.now(),
          ),
        );
        return {
          'status': 'success',
          'oldName': oldName,
          'newName': newName,
        };
      }
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.updateHabit,
          title: isArabic ? 'تعذر تعديل العادة' : 'Failed to update habit',
          habitName: oldName,
          status: AiActionStatus.failed,
          payload: {
            'error': isArabic
                ? 'لم يتم العثور على عادة باسم "$oldName"'
                : 'Habit "$oldName" not found',
            'oldName': oldName,
            'newName': newName,
          },
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'not_found', 'oldName': oldName};
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to update habit via AI tool',
        tag: 'AiChatToolExecutor',
        error: e,
        stackTrace: stack,
      );
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.updateHabit,
          title: isArabic ? 'خطأ أثناء تعديل العادة' : 'Error updating habit',
          habitName: oldName,
          status: AiActionStatus.failed,
          payload: {
            'error': e.toString(),
            'oldName': oldName,
            'newName': newName,
          },
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<Map<String, Object?>> _handleDeleteHabit(
    Map<String, Object?> args,
  ) async {
    final habitName = args['habitName']?.toString().trim() ?? '';
    final isArabic = _ref.read(langNotifierProvider).isArabic;
    if (habitName.isEmpty) {
      return {'status': 'error', 'message': 'Habit name is required'};
    }

    try {
      final targetHabit = await _ref
          .read(habitFacadeProvider)
          .findHabitByName(habitName);
      if (targetHabit == null) {
        _recordAction(
          AiActionEntity(
            id: 'err_${DateTime.now().millisecondsSinceEpoch}',
            type: AiActionType.deleteHabit,
            title: isArabic
                ? 'العادة غير موجودة للحذف'
                : 'Habit not found to delete',
            habitName: habitName,
            status: AiActionStatus.failed,
            payload: {
              'error': isArabic
                  ? 'لم يتم العثور على عادة باسم "$habitName"'
                  : 'Habit "$habitName" not found',
            },
            timestamp: DateTime.now(),
          ),
        );
        return {
          'status': 'not_found',
          'habitName': habitName,
          'message': 'No existing habit found matching "$habitName"',
        };
      }

      final displayName = targetHabit.name;
      final targetContext = AppRouter.navigatorKey.currentContext;
      bool confirmed = false;
      if (targetContext != null && targetContext.mounted) {
        final theme = Theme.of(targetContext);
        final themeColors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        final result = await AppConfirmationDialog.show(
          context: targetContext,
          title: S.of(targetContext).deleteHabit,
          message: S.of(targetContext).areYouSureYouWantToDeleteThisHabit,
          icon: Icons.delete_outline_rounded,
          confirmText: S.of(targetContext).delete,
          cancelText: S.of(targetContext).cancel,
          isDestructive: true,
          customContent: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                themeColors.error.withValues(alpha: isDark ? 0.12 : 0.08),
                theme.cardColor,
              ),
              borderRadius: AppRadius.mdRadius,
              boxShadow: AppShadows.insetWell(isDark: isDark),
              border: Border.all(
                color: themeColors.error.withValues(
                  alpha: isDark ? 0.30 : 0.25,
                ),
                width: 1.0,
              ),
            ),
            child: Text(
              displayName,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: themeColors.error,
                fontSize: 15,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        );
        confirmed = result == true;
      }

      if (!confirmed) {
        return {
          'status': 'cancelled',
          'habitName': displayName,
          'message': 'User cancelled habit deletion in confirmation dialog.',
        };
      }

      final deleted = await _ref
          .read(habitFacadeProvider)
          .deleteHabitByName(displayName);
      if (deleted) {
        _recordAction(
          AiActionEntity(
            id: 'del_${DateTime.now().millisecondsSinceEpoch}',
            type: AiActionType.deleteHabit,
            title: S.current.aiActionHabitDeleted,
            habitName: displayName,
            payload: {
              'deletedHabitName': displayName,
              'colorValue': targetHabit.color.toARGB32(),
            },
            status: AiActionStatus.completed,
            timestamp: DateTime.now(),
          ),
        );
        return {'status': 'success', 'habitName': displayName};
      }
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.deleteHabit,
          title: isArabic ? 'تعذر حذف العادة' : 'Failed to delete habit',
          habitName: displayName,
          status: AiActionStatus.failed,
          payload: {
            'error': isArabic ? 'فشل تنفيذ الحذف' : 'Deletion failed',
          },
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'failed', 'habitName': displayName};
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to delete habit via AI tool',
        tag: 'AiChatToolExecutor',
        error: e,
        stackTrace: stack,
      );
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.deleteHabit,
          title: isArabic ? 'خطأ أثناء حذف العادة' : 'Error deleting habit',
          habitName: habitName,
          status: AiActionStatus.failed,
          payload: {'error': e.toString()},
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<Map<String, Object?>> _handleScheduleHabitReminder(
    Map<String, Object?> args,
  ) async {
    final habitName = args['habitName']?.toString().trim() ?? '';
    final timeStr = args['time']?.toString().trim() ?? '';
    final isArabic = _ref.read(langNotifierProvider).isArabic;
    if (habitName.isEmpty || timeStr.isEmpty) {
      return {
        'status': 'error',
        'message': 'habitName and time are required',
      };
    }
    final parts = timeStr.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final tod = TimeOfDay(hour: hour, minute: minute);
    final notifId = habitName.hashCode.abs() % 100000;

    try {
      await NotificationService().scheduleDailyNotification(
        id: notifId,
        title: isArabic ? 'تذكير عادة: $habitName' : 'Habit Reminder: $habitName',
        body: isArabic
            ? 'حان وقت إنجاز عادتك للمحافظة على استمراريتك!'
            : 'Time to complete your habit and keep your streak going!',
        time: tod,
      );
      final formattedTime =
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
      _recordAction(
        AiActionEntity(
          id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.scheduleReminder,
          title: S.current.aiActionReminderScheduled,
          habitName: habitName,
          payload: {'time': formattedTime, 'notifId': notifId},
          status: AiActionStatus.completed,
          timestamp: DateTime.now(),
        ),
      );
      return {
        'status': 'scheduled',
        'habitName': habitName,
        'time': formattedTime,
      };
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to schedule reminder via AI tool',
        tag: 'AiChatToolExecutor',
        error: e,
        stackTrace: stack,
      );
      _recordAction(
        AiActionEntity(
          id: 'err_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.scheduleReminder,
          title: isArabic ? 'فشل جدولة التذكير' : 'Failed to schedule reminder',
          habitName: habitName,
          status: AiActionStatus.failed,
          payload: {'error': e.toString(), 'time': timeStr},
          timestamp: DateTime.now(),
        ),
      );
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<Map<String, Object?>> _handleAnalyzeHabitPerformance(
    Map<String, Object?> args,
  ) async {
    final daysArg = args['days'] is int
        ? args['days'] as int
        : (int.tryParse(args['days']?.toString() ?? '') ?? 30);
    try {
      final stats = await _ref
          .read(habitFacadeProvider)
          .getHabitPerformanceAnalytics(days: daysArg);
      _recordAction(
        AiActionEntity(
          id: 'stat_${DateTime.now().millisecondsSinceEpoch}',
          type: AiActionType.analyzePerformance,
          title: S.current.aiActionPerformanceAnalyzed,
          payload: stats,
          status: AiActionStatus.completed,
          timestamp: DateTime.now(),
        ),
      );
      return stats;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to analyze habit performance via AI tool',
        tag: 'AiChatToolExecutor',
        error: e,
        stackTrace: stack,
      );
      return {'status': 'error', 'message': e.toString()};
    }
  }

  /// Reverses the side effect of a completed [AiActionEntity].
  Future<void> executeUndo(AiActionEntity action) async {
    final facade = _ref.read(habitFacadeProvider);
    switch (action.type) {
      case AiActionType.createHabit:
        if (action.habitName != null && action.habitName!.isNotEmpty) {
          await facade.deleteHabitByName(action.habitName!);
        }
        break;

      case AiActionType.createRoutine:
        if (action.habitNames != null) {
          for (final name in action.habitNames!) {
            await facade.deleteHabitByName(name);
          }
        }
        break;

      case AiActionType.completeHabit:
        if (action.habitName != null && action.habitName!.isNotEmpty) {
          final wasCompleted = action.payload['isCompleted'] as bool? ?? true;
          await facade.toggleHabitByName(
            action.habitName!,
            isCompleted: !wasCompleted,
          );
        }
        break;

      case AiActionType.updateHabit:
        final oldName = action.payload['oldName']?.toString();
        final newName =
            action.payload['newName']?.toString() ?? action.habitName;
        if (oldName != null && newName != null) {
          await facade.editHabitByName(newName, oldName);
        }
        break;

      case AiActionType.deleteHabit:
        if (action.habitName != null && action.habitName!.isNotEmpty) {
          final colorVal = action.payload['colorValue'] as int?;
          if (colorVal != null) {
            await facade.addHabits(
              [action.habitName!],
              colors: [Color(colorVal)],
            );
          } else {
            await facade.addSingleHabit(action.habitName!);
          }
        }
        break;

      case AiActionType.scheduleReminder:
        final notifId = action.payload['notifId'] as int? ??
            ((action.habitName ?? '').hashCode.abs() % 100000);
        try {
          await NotificationService()
              .flutterLocalNotificationsPlugin
              .cancel(id: notifId);
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to cancel reminder on action undo',
            tag: 'AiChatToolExecutor',
            error: e,
            stackTrace: stack,
          );
        }
        break;

      case AiActionType.analyzePerformance:
        break;
    }
  }

  /// Re-executes a failed [AiActionEntity] and returns the outcome.
  Future<AiActionRetryResult> executeRetry(AiActionEntity action) async {
    final facade = _ref.read(habitFacadeProvider);
    final isArabic = _ref.read(langNotifierProvider).isArabic;
    bool success = false;
    String? newTitle;
    final Map<String, dynamic> newPayload = Map.from(action.payload);

    switch (action.type) {
      case AiActionType.createHabit:
        if (action.habitName != null && action.habitName!.isNotEmpty) {
          success = await facade.addSingleHabit(action.habitName!);
          newTitle = S.current.aiActionHabitCreated;
        }
        break;

      case AiActionType.createRoutine:
        if (action.habitNames != null && action.habitNames!.isNotEmpty) {
          await facade.addHabits(action.habitNames!);
          success = true;
          newTitle = S.current.aiActionRoutineCreated;
        }
        break;

      case AiActionType.completeHabit:
        if (action.habitName != null && action.habitName!.isNotEmpty) {
          final isCompleted = action.payload['isCompleted'] is bool
              ? action.payload['isCompleted'] as bool
              : true;
          final matched = await facade.findHabitByName(action.habitName!);
          if (matched != null) {
            success = await facade.toggleHabitByName(
              matched.name,
              isCompleted: isCompleted,
            );
            newTitle = isCompleted
                ? S.current.aiActionHabitCompleted
                : S.current.incomplete;
            newPayload['isCompleted'] = isCompleted;
          }
        }
        break;

      case AiActionType.updateHabit:
        final oldName = action.payload['oldName']?.toString();
        final newName =
            action.payload['newName']?.toString() ?? action.habitName;
        if (oldName != null && newName != null) {
          success = await facade.editHabitByName(oldName, newName);
          newTitle = S.current.aiActionHabitUpdated;
        }
        break;

      case AiActionType.deleteHabit:
        if (action.habitName != null && action.habitName!.isNotEmpty) {
          success = await facade.deleteHabitByName(action.habitName!);
          newTitle = S.current.aiActionHabitDeleted;
        }
        break;

      case AiActionType.scheduleReminder:
        if (action.habitName != null && action.habitName!.isNotEmpty) {
          final timeStr = action.payload['time']?.toString() ?? '09:00';
          final parts = timeStr.split(':');
          final hour = int.tryParse(parts[0]) ?? 9;
          final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
          final notifId = action.payload['notifId'] as int? ??
              (action.habitName.hashCode.abs() % 100000);
          await NotificationService().scheduleDailyNotification(
            id: notifId,
            title: isArabic
                ? 'تذكير عادة: ${action.habitName}'
                : 'Habit Reminder: ${action.habitName}',
            body: isArabic
                ? 'حان وقت إنجاز عادتك للمحافظة على استمراريتك!'
                : 'Time to complete your habit!',
            time: TimeOfDay(hour: hour, minute: minute),
          );
          success = true;
          newTitle = S.current.aiActionReminderScheduled;
        }
        break;

      case AiActionType.analyzePerformance:
        success = true;
        break;
    }

    return AiActionRetryResult(
      success: success,
      newTitle: newTitle,
      newPayload: newPayload,
    );
  }
}
