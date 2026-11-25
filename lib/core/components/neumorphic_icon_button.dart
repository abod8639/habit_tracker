import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';

/// A reusable, tactile Neumorphic icon button.
/// Supports both squircle (rounded rectangle) and circular shapes,
/// smooth press-in physical depth feedback, adaptive lighting gradients,
/// and unified shadows from [AppShadows].
class NeumorphicIconButton extends StatefulWidget {
  final IconData? icon;
  final String? svgPath;
  final Color? svgColor;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color? accentColor;
  final Color? iconColor;
  final double size;
  final double? width;
  final double? iconSize;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final bool glowWithAccent;
  final List<BoxShadow>? customShadows;

  const NeumorphicIconButton({
    super.key,
    this.icon,
    this.svgPath,
    this.svgColor,
    required this.onPressed,
    this.tooltip,
    this.accentColor,
    this.iconColor,
    this.size = 46.0,
    this.width,
    this.iconSize,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.glowWithAccent = false,
    this.customShadows,
  }) : assert(icon != null || svgPath != null, 'Provide icon or svgPath.');

  const NeumorphicIconButton.circle({
    super.key,
    this.icon,
    this.svgPath,
    this.svgColor,
    required this.onPressed,
    this.tooltip,
    this.accentColor,
    this.iconColor,
    this.size = 42.0,
    this.width,
    this.iconSize,
    this.glowWithAccent = false,
    this.customShadows,
  }) : shape = BoxShape.circle,
       borderRadius = null,
       assert(icon != null || svgPath != null, 'Provide icon or svgPath.');

  const NeumorphicIconButton.square({
    super.key,
    this.icon,
    this.svgPath,
    this.svgColor,
    required this.onPressed,
    this.tooltip,
    this.accentColor,
    this.iconColor,
    this.size = 46.0,
    this.width,
    this.iconSize = 22.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(16.0)),
    this.glowWithAccent = false,
    this.customShadows,
  }) : shape = BoxShape.rectangle,
       assert(icon != null || svgPath != null, 'Provide icon or svgPath.');

  @override
  State<NeumorphicIconButton> createState() => _NeumorphicIconButtonState();
}

class _NeumorphicIconButtonState extends State<NeumorphicIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;
    final colorScheme = theme.colorScheme;

    final Color surfaceStart = ThemeUtils.surfaceGradientStart(
      baseColor,
      isDark,
    );

    final Color surfaceEnd = ThemeUtils.surfaceGradientEnd(baseColor, isDark);

    final Color effectiveIconColor =
        widget.iconColor ?? widget.accentColor ?? colorScheme.onSurface;
    // final double effectiveIconSize = widget.iconSize ?? (widget.size * 0.48);

    final BorderRadius? effectiveBorderRadius = widget.shape == BoxShape.circle
        ? null
        : (widget.borderRadius ??
              const BorderRadius.all(Radius.circular(16.0)));

    final List<BoxShadow> effectiveShadows =
        widget.customShadows ??
        (_isPressed
            ? (widget.shape == BoxShape.circle
                  ? AppShadows.buttonPressed(isDark: isDark)
                  : AppShadows.softButtonPressed(isDark: isDark))
            : [
                ...(widget.shape == BoxShape.circle
                    ? AppShadows.buttonResting(isDark: isDark)
                    : AppShadows.softButton(isDark: isDark)),
                if (widget.glowWithAccent &&
                    (widget.accentColor != null || widget.iconColor != null))
                  BoxShadow(
                    color: (widget.accentColor ?? widget.iconColor)!.withValues(
                      alpha: isDark ? 0.25 : 0.15,
                    ),
                    offset: const Offset(0, 2),
                    blurRadius: 6,
                  ),
              ]);

    final double buttonWidth = widget.width ?? widget.size;

    Widget button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          width: buttonWidth * 1.6,
          height: widget.size,
          decoration: BoxDecoration(
            shape: widget.shape,
            borderRadius: effectiveBorderRadius,
            gradient: _isPressed
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [surfaceStart, surfaceEnd],
                  ),
            color: _isPressed
                ? ThemeUtils.debossedSurfaceColor(baseColor, isDark)
                : null,
            border: Border.all(
              color: (widget.glowWithAccent && widget.accentColor != null)
                  ? widget.accentColor!.withValues(alpha: isDark ? 0.35 : 0.25)
                  : ThemeUtils.subtleBorderColor(
                      isDark,
                      isPressed: _isPressed,
                    ),
              width: 1.0,
            ),
            boxShadow: effectiveShadows,
          ),
          child: Center(
            child: widget.svgPath != null
                ? SvgPicture.asset(
                    widget.svgPath!,
                    width: widget.iconSize ?? 22,
                    height: widget.iconSize ?? 22,
                    colorFilter: ColorFilter.mode(
                      widget.svgColor ?? effectiveIconColor,
                      BlendMode.srcIn,
                    ),
                  )
                : Icon(
                    widget.icon,
                    size: 22,
                    color: effectiveIconColor,
                    shadows: AppShadows.buttonResting(isDark: isDark),
                  ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      button = Tooltip(
        message: widget.tooltip!,
        child: button,
      );
    }

    return button;
  }
}
