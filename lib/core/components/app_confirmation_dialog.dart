import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/routes/app_router.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/generated/l10n.dart';

/// Fully tactile Neumorphic / Soft UI Confirmation Dialog.
///
/// Features authentic dual-source ambient lighting, a sculpted 3D header badge,
/// soft card contours, debossed wells, and tactile interactive Neumorphic action buttons.
class AppConfirmationDialog extends StatefulWidget {
  final String title;
  final String message;
  final IconData? icon;
  final String? svgPath;
  final Color? svgColor;
  final String? confirmText;
  final String? cancelText;
  final bool isDestructive;
  final Widget? customContent;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const AppConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.svgPath,
    this.svgColor,
    this.confirmText,
    this.cancelText,
    this.isDestructive = false,
    this.customContent,
    this.onConfirm,
    this.onCancel,
  });

  /// Displays the confirmation dialog and returns true if confirmed, false otherwise.
  static Future<bool?> show({
    BuildContext? context,
    required String title,
    required String message,
    IconData? icon,
    String? svgPath,
    Color? svgColor,
    String? confirmText,
    String? cancelText,
    bool isDestructive = false,
    Widget? customContent,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    final targetContext = context ?? AppRouter.navigatorKey.currentContext;
    if (targetContext == null) return Future.value(false);

    final theme = Theme.of(targetContext);
    return showDialog<bool>(
      context: targetContext,
      barrierColor: theme.colorScheme.scrim.withValues(alpha: 0.45),
      builder: (dialogContext) => AppConfirmationDialog(
        title: title,
        message: message,
        icon: icon,
        svgPath: svgPath,
        svgColor: svgColor,
        confirmText: confirmText,
        cancelText: cancelText,
        isDestructive: isDestructive,
        customContent: customContent,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }

  @override
  State<AppConfirmationDialog> createState() => _AppConfirmationDialogState();
}

class _AppConfirmationDialogState extends State<AppConfirmationDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;

    final primaryColor = widget.isDestructive
        ? themeColors.error
        : themeColors.primary;

    final Color surfaceGradientStart = ThemeUtils.surfaceGradientStart(
      baseColor,
      isDark,
    );

    final Color surfaceGradientEnd = ThemeUtils.surfaceGradientEnd(
      baseColor,
      isDark,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            decoration: BoxDecoration(
              borderRadius: AppRadius.dialogRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [surfaceGradientStart, surfaceGradientEnd],
              ),
              border: Border.all(
                color: ThemeUtils.subtleBorderColor(isDark),
                width: 1.0,
              ),
              boxShadow: AppShadows.softCard(isDark: isDark),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Tactile Neumorphic Header Badge ─────────────────────────
                if (widget.svgPath != null || widget.icon != null) ...[
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.alphaBlend(
                        primaryColor.withValues(alpha: isDark ? 0.16 : 0.10),
                        baseColor,
                      ),
                      border: Border.all(
                        color: ThemeUtils.subtleBorderColor(isDark),
                        width: 1.0,
                      ),
                      boxShadow: AppShadows.activeDot(
                        color: primaryColor,
                      ),
                    ),
                    child: Center(
                      child: widget.svgPath != null
                          ? SvgPicture.asset(
                              widget.svgPath!,
                              width: 26,
                              height: 26,
                              colorFilter: ColorFilter.mode(
                                widget.svgColor ?? primaryColor,
                                BlendMode.srcIn,
                              ),
                            )
                          : Icon(
                              widget.icon,
                              color: primaryColor,
                              size: 26,
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Dialog Title ────────────────────────────────────────────
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                    fontSize: 19,
                    color: themeColors.onSurface,
                  ),
                ),
                const SizedBox(height: 10),

                // ── Message Body ────────────────────────────────────────────
                Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: themeColors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),

                // ── Custom Content (e.g. Habit preview well) ────────────────
                if (widget.customContent != null) ...[
                  const SizedBox(height: 14),
                  widget.customContent!,
                ],

                const SizedBox(height: 22),

                // ── Tactile Neumorphic Action Buttons ───────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _NeumorphicDialogButton(
                        label: widget.cancelText ?? S.of(context).cancel,
                        icon: Icons.close_rounded,
                        svgPath: widget.svgPath != null
                            ? 'assets/svg/setting/setting_close.svg'
                            : null,
                        isPrimary: false,
                        onPressed: () {
                          Navigator.of(context).pop(false);
                          widget.onCancel?.call();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NeumorphicDialogButton(
                        label:
                            widget.confirmText ??
                            (widget.isDestructive
                                ? S.of(context).delete
                                : S.of(context).save),
                        icon: widget.isDestructive
                            ? Icons.delete_outline_rounded
                            : Icons.check_rounded,
                        svgPath: widget.svgPath != null
                            ? (widget.isDestructive
                                  ? 'assets/svg/setting/setting_delete_forever.svg'
                                  : 'assets/svg/habitstats/stat_check.svg')
                            : null,
                        isPrimary: true,
                        primaryColor: primaryColor,
                        onPressed: () {
                          Navigator.of(context).pop(true);
                          widget.onConfirm?.call();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tactile Neumorphic Button with press-in physical depth feedback.
class _NeumorphicDialogButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final String? svgPath;
  final bool isPrimary;
  final Color? primaryColor;
  final VoidCallback onPressed;

  const _NeumorphicDialogButton({
    required this.label,
    required this.icon,
    this.svgPath,
    required this.isPrimary,
    this.primaryColor,
    required this.onPressed,
  });

  @override
  State<_NeumorphicDialogButton> createState() =>
      _NeumorphicDialogButtonState();
}

class _NeumorphicDialogButtonState extends State<_NeumorphicDialogButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;

    final primaryColor = widget.primaryColor ?? colorScheme.primary;

    final Color surfaceColor;
    if (widget.isPrimary) {
      surfaceColor = primaryColor;
    } else {
      surfaceColor = ThemeUtils.surfaceGradientStart(baseColor, isDark);
    }

    final Color textColor = widget.isPrimary
        ? (primaryColor == colorScheme.error
              ? colorScheme.onError
              : colorScheme.onPrimary)
        : colorScheme.onSurfaceVariant;

    final Color iconColor = widget.isPrimary
        ? textColor
        : colorScheme.onSurfaceVariant;

    final List<BoxShadow> shadows;
    if (_isPressed) {
      shadows = AppShadows.buttonPressed(isDark: isDark);
    } else if (widget.isPrimary) {
      shadows = AppShadows.buttonResting(isDark: isDark);
    } else {
      shadows = AppShadows.buttonResting(isDark: isDark);
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: AppRadius.mdRadius,
          gradient: widget.isPrimary
              ? ThemeUtils.accentGradient(
                  accentColor: primaryColor,
                  isDark: isDark,
                )
              : ThemeUtils.softGradient(
                  baseColor: surfaceColor,
                  isDark: isDark,
                ),
          border: Border.all(
            color: widget.isPrimary
                ? textColor.withValues(alpha: isDark ? 0.15 : 0.40)
                : ThemeUtils.subtleBorderColor(isDark),
            width: 1.0,
          ),
          boxShadow: shadows,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.svgPath != null)
                SvgPicture.asset(
                  widget.svgPath!,
                  width: 18,
                  height: 18,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                )
              else
                Icon(
                  widget.icon,
                  size: 18,
                  color: iconColor,
                ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: textColor,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
