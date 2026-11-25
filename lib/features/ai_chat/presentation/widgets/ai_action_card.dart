import 'package:flutter/services.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Compact, pill-style Action Banner displayed inside AI Chat messages.
/// Keeps a minimal single-row footprint with a circular status icon,
/// concise title + inline badge, metadata subtitle, and icon-only quick actions.
class AiActionCard extends StatefulWidget {
  final AiActionEntity action;
  final VoidCallback? onUndo;
  final VoidCallback? onRetry;
  final VoidCallback? onViewInHome;

  const AiActionCard({
    super.key,
    required this.action,
    this.onUndo,
    this.onRetry,
    this.onViewInHome,
  });

  @override
  State<AiActionCard> createState() => _AiActionCardState();
}

class _AiActionCardState extends State<AiActionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  bool get _isFailed => widget.action.status == AiActionStatus.failed;
  bool get _isUndone => widget.action.status == AiActionStatus.undone;

  bool get _isMarkedIncomplete =>
      widget.action.type == AiActionType.completeHabit &&
      widget.action.payload['isCompleted'] == false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _getActionColor(ColorScheme colorScheme, bool isDark) {
    if (_isFailed) return colorScheme.error;

    switch (widget.action.type) {
      case AiActionType.completeHabit:
        return _isMarkedIncomplete
            ? AppColors.actionWarning
            : AppColors.actionCompleted(isDark);
      case AiActionType.createHabit:
        return colorScheme.primary;
      case AiActionType.createRoutine:
        return AppColors.actionRoutine;
      case AiActionType.updateHabit:
        return AppColors.actionWarning;
      case AiActionType.deleteHabit:
        return colorScheme.error;
      case AiActionType.scheduleReminder:
        return AppColors.actionReminder;
      case AiActionType.analyzePerformance:
        return AppColors.actionAnalytics;
    }
  }

  IconData _getLeadingIcon() {
    if (_isUndone) return Icons.undo_rounded;
    if (_isFailed) return Icons.error_outline_rounded;

    switch (widget.action.type) {
      case AiActionType.completeHabit:
        return _isMarkedIncomplete ? Icons.replay_rounded : Icons.check_rounded;
      case AiActionType.createHabit:
        return Icons.add_task_rounded;
      case AiActionType.createRoutine:
        return Icons.playlist_add_check_rounded;
      case AiActionType.updateHabit:
        return Icons.edit_rounded;
      case AiActionType.deleteHabit:
        return Icons.delete_outline_rounded;
      case AiActionType.scheduleReminder:
        return Icons.alarm_rounded;
      case AiActionType.analyzePerformance:
        return Icons.insights_rounded;
    }
  }

  String _getShortActionLabel(BuildContext context) {
    final s = S.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    switch (widget.action.type) {
      case AiActionType.completeHabit:
        if (_isMarkedIncomplete) return s.incomplete;
        return isArabic ? 'مكتملة' : 'Completed';
      case AiActionType.createHabit:
        return s.aiActionHabitCreated;
      case AiActionType.createRoutine:
        return s.aiActionRoutineCreated;
      case AiActionType.updateHabit:
        return s.aiActionHabitUpdated;
      case AiActionType.deleteHabit:
        return s.aiActionHabitDeleted;
      case AiActionType.scheduleReminder:
        return s.aiActionReminderScheduled;
      case AiActionType.analyzePerformance:
        return s.aiActionPerformanceAnalyzed;
    }
  }

  String _formatTime(DateTime timestamp, bool isArabic) {
    final hour12 = timestamp.hour % 12 == 0 ? 12 : timestamp.hour % 12;
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final period = timestamp.hour >= 12
        ? (isArabic ? 'م' : 'PM')
        : (isArabic ? 'ص' : 'AM');
    return '$hour12:$minute $period';
  }

  String _resolveTitle(BuildContext context) {
    final habitName = widget.action.habitName?.trim();

    if (_isFailed) {
      if (habitName != null && habitName.isNotEmpty) return habitName;
      if (widget.action.title.isNotEmpty) return widget.action.title;
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      return isArabic ? 'فشل تنفيذ الإجراء' : 'Action Failed';
    }

    switch (widget.action.type) {
      case AiActionType.createRoutine:
        final routineName =
            widget.action.payload['routineName']?.toString().trim();
        if (routineName != null && routineName.isNotEmpty) return routineName;
        return S.of(context).aiActionRoutineCreated;
      case AiActionType.updateHabit:
        final newName =
            widget.action.payload['newName']?.toString().trim() ?? habitName;
        if (newName != null && newName.isNotEmpty) return newName;
        return S.of(context).aiActionHabitUpdated;
      case AiActionType.analyzePerformance:
        return S.of(context).aiActionPerformanceAnalyzed;
      case AiActionType.completeHabit:
      case AiActionType.createHabit:
      case AiActionType.deleteHabit:
      case AiActionType.scheduleReminder:
        if (habitName != null && habitName.isNotEmpty) return habitName;
        return _getShortActionLabel(context);
    }
  }

  // String? _resolveBadgeText(BuildContext context, bool isArabic) {
  //   if (_isUndone) return S.of(context).aiActionUndone;
  //   if (_isFailed) {
  //     final hasHabitName = widget.action.habitName?.trim().isNotEmpty == true;
  //     if (hasHabitName && widget.action.title.isNotEmpty) {
  //       return widget.action.title;
  //     }
  //     return null;
  //   }

  //   switch (widget.action.type) {
  //     case AiActionType.completeHabit:
  //       return _isMarkedIncomplete
  //           ? S.of(context).incomplete
  //           : (isArabic ? 'تم' : 'Done');
  //     case AiActionType.createHabit:
  //       return isArabic ? 'جديدة' : 'New';
  //     case AiActionType.createRoutine:
  //       final count = widget.action.habitNames?.length ?? 0;
  //       if (count > 0) {
  //         return isArabic ? '$count عادات' : '$count habits';
  //       }
  //       return null;
  //     case AiActionType.updateHabit:
  //       return isArabic ? 'معدّلة' : 'Edited';
  //     case AiActionType.deleteHabit:
  //       return isArabic ? 'محذوفة' : 'Deleted';
  //     case AiActionType.scheduleReminder:
  //       final reminderTime = widget.action.payload['time']?.toString().trim();
  //       if (reminderTime != null && reminderTime.isNotEmpty) {
  //         return reminderTime;
  //       }
  //       return null;
  //     case AiActionType.analyzePerformance:
  //       final payload = widget.action.payload;
  //       final completedToday = payload['completedToday']?.toString() ?? '0';
  //       final totalHabits = payload['totalHabits']?.toString() ?? '0';
  //       return '$completedToday/$totalHabits';
  //   }
  // }

  String _resolveSubtitle(BuildContext context, bool isArabic) {
    final timeStr = _formatTime(widget.action.timestamp, isArabic);

    if (_isFailed) {
      final errorMsg = widget.action.payload['error']?.toString().trim() ??
          widget.action.payload['message']?.toString().trim();
      if (errorMsg != null && errorMsg.isNotEmpty) return errorMsg;
      return isArabic ? 'تعذر إتمام الإجراء' : 'Action could not be completed';
    }

    if (_isUndone) {
      return '${S.of(context).aiActionUndone} · $timeStr';
    }

    switch (widget.action.type) {
      case AiActionType.createRoutine:
        final names = widget.action.habitNames;
        if (names != null && names.isNotEmpty) {
          return names.join(' · ');
        }
        return '${_getShortActionLabel(context)} · $timeStr';
      case AiActionType.updateHabit:
        final oldName = widget.action.payload['oldName']?.toString().trim();
        if (oldName != null && oldName.isNotEmpty) {
          return '$oldName · $timeStr';
        }
        return '${_getShortActionLabel(context)} · $timeStr';
      case AiActionType.analyzePerformance:
        final payload = widget.action.payload;
        final evaluatedDays = payload['evaluatedDays']?.toString() ?? '30';
        final currentStreak = payload['currentStreak']?.toString() ?? '0';
        return isArabic
            ? '$evaluatedDays يوم · $currentStreak سلسلة · $timeStr'
            : '$evaluatedDays days · $currentStreak streak · $timeStr';
      case AiActionType.completeHabit:
      case AiActionType.createHabit:
      case AiActionType.deleteHabit:
      case AiActionType.scheduleReminder:
        return '${_getShortActionLabel(context)} · $timeStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = context.isDark;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final accentColor = _getActionColor(colorScheme, isDark);

    final bgAlpha = _isUndone
        ? 0.04
        : (_isFailed ? (isDark ? 0.14 : 0.09) : (isDark ? 0.11 : 0.07));
    final borderAlpha =
        _isUndone ? 0.16 : (_isFailed ? 0.42 : (isDark ? 0.34 : 0.24));
    final iconFgColor = _isUndone
        ? theme.disabledColor
        : ThemeUtils.getContrastColor(accentColor);

    final title = _resolveTitle(context);
    // final badgeText = _resolveBadgeText(context, isArabic);
    final subtitle = _resolveSubtitle(context, isArabic);

    final showRetry = _isFailed && widget.onRetry != null;
    final showViewInHome = !_isFailed && widget.onViewInHome != null;
    final showUndo = !_isFailed && widget.onUndo != null && !_isUndone;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              accentColor.withValues(alpha: bgAlpha),
              theme.cardColor,
            ),
            borderRadius: AppRadius.badgeRadius,
            border: Border.all(
              color: (_isUndone ? theme.dividerColor : accentColor)
                  .withValues(alpha: borderAlpha),
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              // Solid circular status icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isUndone ? appColors.disabledSurface : accentColor,
                ),
                child: Icon(
                  _getLeadingIcon(),
                  size: 18,
                  color: iconFgColor,
                ),
              ),
              const SizedBox(width: 10),

              // Title + inline badge + compact metadata subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _isUndone
                                  ? theme.disabledColor
                                  : (_isFailed
                                      ? colorScheme.error
                                      : colorScheme.onSurface),
                              decoration: _isUndone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // if (badgeText != null && badgeText.isNotEmpty) ...[
                        //   const SizedBox(width: 6),
                        //   Container(
                        //     padding: const EdgeInsets.symmetric(
                        //       horizontal: 7,
                        //       vertical: 2,
                        //     ),
                        //     decoration: BoxDecoration(
                        //       color: (_isUndone
                        //               ? theme.disabledColor
                        //               : accentColor)
                        //           .withValues(alpha: isDark ? 0.22 : 0.14),
                        //       borderRadius: AppRadius.smRadius,
                        //     ),
                        //     child: Text(
                        //       badgeText,
                        //       style: TextStyle(
                        //         fontSize: 10.5,
                        //         fontWeight: FontWeight.w700,
                        //         color: _isUndone
                        //             ? theme.disabledColor
                        //             : accentColor,
                        //       ),
                        //       maxLines: 1,
                        //       overflow: TextOverflow.ellipsis,
                        //     ),
                        //   ),
                        // ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: _isFailed
                            ? colorScheme.error.withValues(alpha: 0.85)
                            : colorScheme.onSurface.withValues(alpha: 0.60),
                      ),
                      maxLines: _isFailed ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Compact icon-only trailing buttons
              if (showRetry || showViewInHome || showUndo) ...[
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showRetry)
                      _CompactActionIconButton(
                        icon: Icons.refresh_rounded,
                        tooltip: S.of(context).retry,
                        iconColor: colorScheme.error,
                        isDark: isDark,
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          widget.onRetry?.call();
                        },
                      ),
                    if (showViewInHome)
                      _CompactActionIconButton(
                        icon: Icons.open_in_new_rounded,
                        tooltip: S.of(context).aiActionViewInHome,
                        iconColor: AppColors.actionViewInHome(
                          isDark,
                          colorScheme.primary,
                        ),
                        isDark: isDark,
                        onPressed: widget.onViewInHome,
                      ),
                    if (showViewInHome && showUndo) const SizedBox(width: 6),
                    if (showUndo)
                      _CompactActionIconButton(
                        icon: Icons.undo_rounded,
                        tooltip: S.of(context).aiActionUndo,
                        iconColor: colorScheme.onSurface.withValues(alpha: 0.68),
                        isDark: isDark,
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          widget.onUndo?.call();
                        },
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactActionIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final Color iconColor;
  final bool isDark;
  final VoidCallback? onPressed;

  const _CompactActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.iconColor,
    required this.isDark,
    required this.onPressed,
  });

  @override
  State<_CompactActionIconButton> createState() =>
      _CompactActionIconButtonState();
}

class _CompactActionIconButtonState extends State<_CompactActionIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _isPressed
                ? widget.iconColor.withValues(alpha: 0.16)
                : AppColors.actionIconSurface(widget.isDark),
            borderRadius: AppRadius.smRadius,
            border: Border.all(
              color: AppColors.actionIconBorder(widget.isDark),
              width: 1.0,
            ),
          ),
          child: Icon(
            widget.icon,
            size: 16,
            color: widget.iconColor,
          ),
        ),
      ),
    );
  }
}
