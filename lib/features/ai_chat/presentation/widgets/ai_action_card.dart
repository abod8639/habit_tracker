import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/generated/l10n.dart';

/// Tactile, Neumorphic Action Card displayed inside AI Chat messages.
/// Features specialized smooth animations and elegant UI for habit completion,
/// batch routines, reminders, and interactive Undo support.
class AiActionCard extends StatefulWidget {
  final AiActionEntity action;
  final VoidCallback? onUndo;
  final VoidCallback? onViewInHome;

  const AiActionCard({
    super.key,
    required this.action,
    this.onUndo,
    this.onViewInHome,
  });

  @override
  State<AiActionCard> createState() => _AiActionCardState();
}

class _AiActionCardState extends State<AiActionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _iconPopAnimation;
  late final Animation<double> _pulseRingAnimation;
  late final Animation<double> _checkScaleAnimation;

  bool get _isMarkedIncomplete =>
      widget.action.type == AiActionType.completeHabit &&
      widget.action.payload['isCompleted'] == false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
    );

    _iconPopAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.25, 0.90, curve: Curves.elasticOut),
    );

    _pulseRingAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.20, 0.85, curve: Curves.easeOut),
    );

    _checkScaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.35, 1.0, curve: Curves.elasticOut),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _getActionColor(ColorScheme colorScheme) {
    switch (widget.action.type) {
      case AiActionType.completeHabit:
        return _isMarkedIncomplete
            ? const Color(0xFFF59E0B) // Amber for uncompleted
            : const Color(0xFF10B981); // Emerald Green for completed
      case AiActionType.createHabit:
        return colorScheme.primary;
      case AiActionType.createRoutine:
        return const Color(0xFF8B5CF6); // Indigo / Purple
      case AiActionType.updateHabit:
        return const Color(0xFFF59E0B); // Amber / Orange
      case AiActionType.deleteHabit:
        return colorScheme.error;
      case AiActionType.scheduleReminder:
        return const Color(0xFF3B82F6); // Blue
      case AiActionType.analyzePerformance:
        return const Color(0xFF06B6D4); // Cyan
    }
  }

  IconData _getActionIcon() {
    switch (widget.action.type) {
      case AiActionType.completeHabit:
        return _isMarkedIncomplete
            ? Icons.replay_rounded
            : Icons.check_circle_rounded;
      case AiActionType.createHabit:
        return Icons.add_task_rounded;
      case AiActionType.createRoutine:
        return Icons.playlist_add_check_circle_rounded;
      case AiActionType.updateHabit:
        return Icons.edit_note_rounded;
      case AiActionType.deleteHabit:
        return Icons.delete_outline_rounded;
      case AiActionType.scheduleReminder:
        return Icons.alarm_on_rounded;
      case AiActionType.analyzePerformance:
        return Icons.insights_rounded;
    }
  }

  String _getActionHeader(BuildContext context) {
    final s = S.of(context);
    switch (widget.action.type) {
      case AiActionType.completeHabit:
        return _isMarkedIncomplete
            ? s.incomplete
            : s.aiActionHabitCompleted;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final accentColor = _getActionColor(colorScheme);
    final isUndone = widget.action.status == AiActionStatus.undone;
    final isCompletedType = widget.action.type == AiActionType.completeHabit;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              accentColor.withValues(alpha: isDark ? 0.09 : 0.05),
              theme.cardColor,
            ),
            borderRadius: AppRadius.mdRadius,
            boxShadow: AppShadows.softCard(isDark: isDark),
            border: Border.all(
              color: isUndone
                  ? theme.dividerColor.withValues(alpha: 0.2)
                  : accentColor.withValues(alpha: isDark ? 0.35 : 0.28),
              width: 1.2,
            ),
          ),
          child: ClipRRect(
            borderRadius: AppRadius.mdRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Header Row ───────────────────────────────────────────
                  Row(
                    children: [
                      // Animated Icon Orb with celebratory glowing halo
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          if (isCompletedType && !_isMarkedIncomplete && !isUndone)
                            AnimatedBuilder(
                              animation: _pulseRingAnimation,
                              builder: (context, _) {
                                final pulseVal = _pulseRingAnimation.value;
                                return Container(
                                  width: 36 + (14 * pulseVal),
                                  height: 36 + (14 * pulseVal),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: accentColor.withValues(
                                        alpha: (1.0 - pulseVal) * 0.45,
                                      ),
                                      width: 2.0,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ScaleTransition(
                            scale: _iconPopAnimation,
                            child: Container(
                              width: isCompletedType ? 36 : 32,
                              height: isCompletedType ? 36 : 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isUndone
                                    ? theme.disabledColor.withValues(alpha: 0.2)
                                    : Color.alphaBlend(
                                        accentColor.withValues(alpha: 0.16),
                                        theme.scaffoldBackgroundColor,
                                      ),
                                boxShadow: isUndone
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: accentColor.withValues(
                                            alpha: isDark ? 0.40 : 0.25,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                border: Border.all(
                                  color: isUndone
                                      ? theme.disabledColor.withValues(alpha: 0.3)
                                      : accentColor.withValues(alpha: 0.5),
                                  width: 1.2,
                                ),
                              ),
                              child: ScaleTransition(
                                scale: (isCompletedType && !isUndone)
                                    ? _checkScaleAnimation
                                    : const AlwaysStoppedAnimation(1.0),
                                child: Icon(
                                  isUndone ? Icons.undo_rounded : _getActionIcon(),
                                  size: isCompletedType ? 20 : 18,
                                  color: isUndone ? theme.disabledColor : accentColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUndone
                                  ? S.of(context).aiActionUndone
                                  : _getActionHeader(context),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: isUndone
                                    ? theme.disabledColor
                                    : (isCompletedType
                                        ? accentColor
                                        : colorScheme.onSurface),
                              ),
                            ),
                            if (isCompletedType && !_isMarkedIncomplete && !isUndone) ...[
                              const SizedBox(height: 2),
                              Text(
                                S.of(context).aiActionCelebrationTitle,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: accentColor.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (isCompletedType && !_isMarkedIncomplete && !isUndone)
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFF10B981),
                          size: 16,
                        ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Target Details (Habit Name / Routine / Reminder) ─────
                  _buildContentBody(context, theme, isDark, accentColor, isUndone),

                  // ── Action Buttons Footer ────────────────────────────────
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // View in Home Button
                      if (widget.onViewInHome != null) ...[
                        _NeumorphicActionMiniButton(
                          label: S.of(context).aiActionViewInHome,
                          icon: Icons.open_in_new_rounded,
                          onPressed: widget.onViewInHome,
                          accentColor: colorScheme.primary,
                          isDark: isDark,
                        ),
                        const SizedBox(width: 8),
                      ],

                      // Undo Button
                      if (widget.onUndo != null && !isUndone) ...[
                        _NeumorphicActionMiniButton(
                          label: S.of(context).aiActionUndo,
                          icon: Icons.undo_rounded,
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            widget.onUndo?.call();
                          },
                          accentColor: const Color(0xFFEF4444),
                          isDark: isDark,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContentBody(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    Color accentColor,
    bool isUndone,
  ) {
    final habitName = widget.action.habitName;
    final habitNames = widget.action.habitNames;

    if (widget.action.type == AiActionType.createRoutine &&
        habitNames != null &&
        habitNames.isNotEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor.withValues(alpha: 0.6),
          borderRadius: AppRadius.smRadius,
          boxShadow: AppShadows.insetWell(isDark: isDark),
        ),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: habitNames
              .map(
                (name) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: isDark ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.3),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    '• $name',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      );
    }

    if (widget.action.type == AiActionType.updateHabit) {
      final oldName = widget.action.payload['oldName']?.toString() ?? '';
      final newName = widget.action.payload['newName']?.toString() ?? habitName ?? '';
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor.withValues(alpha: 0.6),
          borderRadius: AppRadius.smRadius,
          boxShadow: AppShadows.insetWell(isDark: isDark),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                oldName,
                style: TextStyle(
                  fontSize: 13,
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: accentColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                newName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    if (widget.action.type == AiActionType.scheduleReminder) {
      final timeStr = widget.action.payload['time']?.toString() ?? '';
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor.withValues(alpha: 0.6),
          borderRadius: AppRadius.smRadius,
          boxShadow: AppShadows.insetWell(isDark: isDark),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                habitName ?? '',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (timeStr.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.alarm, size: 14, color: accentColor),
                    const SizedBox(width: 4),
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Default single habit display (e.g. create, complete, delete)
    if (habitName != null && habitName.isNotEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor.withValues(alpha: 0.6),
          borderRadius: AppRadius.smRadius,
          boxShadow: AppShadows.insetWell(isDark: isDark),
        ),
        child: Row(
          children: [
            if (widget.action.type == AiActionType.completeHabit)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Icon(
                  _isMarkedIncomplete
                      ? Icons.remove_circle_outline_rounded
                      : Icons.done_all_rounded,
                  size: 16,
                  color: isUndone
                      ? theme.disabledColor
                      : (_isMarkedIncomplete
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF10B981)),
                ),
              ),
            Expanded(
              child: Text(
                habitName,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: isUndone
                      ? theme.disabledColor
                      : theme.colorScheme.onSurface,
                  decoration: (widget.action.type == AiActionType.completeHabit &&
                          !isUndone &&
                          !_isMarkedIncomplete)
                      ? TextDecoration.none
                      : (isUndone ? TextDecoration.lineThrough : null),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _NeumorphicActionMiniButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color accentColor;
  final bool isDark;

  const _NeumorphicActionMiniButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.accentColor,
    required this.isDark,
  });

  @override
  State<_NeumorphicActionMiniButton> createState() =>
      _NeumorphicActionMiniButtonState();
}

class _NeumorphicActionMiniButtonState
    extends State<_NeumorphicActionMiniButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _isPressed
              ? widget.accentColor.withValues(alpha: 0.15)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: widget.accentColor.withValues(
              alpha: widget.isDark ? 0.35 : 0.25,
            ),
            width: 1.0,
          ),
          boxShadow: _isPressed
              ? AppShadows.insetWell(isDark: widget.isDark)
              : [
                  BoxShadow(
                    color: widget.isDark
                        ? Colors.black.withValues(alpha: 0.3)
                        : const Color(0xFFA3B1C6).withValues(alpha: 0.2),
                    offset: const Offset(1.5, 1.5),
                    blurRadius: 3,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.icon,
              size: 13,
              color: widget.accentColor,
            ),
            const SizedBox(width: 4),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: widget.accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
