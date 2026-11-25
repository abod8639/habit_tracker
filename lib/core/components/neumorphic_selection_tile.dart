import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';

/// A reusable, tactile Neumorphic / Soft UI selection tile.
/// Used for single choice options, multiple choice selections,
/// category tiles, and item toggles with unified lighting tokens.
class NeumorphicSelectionTile extends StatefulWidget {
  final Widget? title;
  final String? titleText;
  final Widget? subtitle;
  final String? subtitleText;
  final Widget? leading;
  final Widget? trailing;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color? accentColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final bool showDefaultIndicator;
  final String? indicatorSvgPath;
  final bool isMultiple;

  const NeumorphicSelectionTile({
    super.key,
    this.title,
    this.titleText,
    this.subtitle,
    this.subtitleText,
    this.leading,
    this.trailing,
    required this.isSelected,
    required this.onTap,
    this.accentColor,
    this.padding,
    this.margin,
    this.borderRadius,
    this.showDefaultIndicator = true,
    this.indicatorSvgPath,
    this.isMultiple = false,
  });

  @override
  State<NeumorphicSelectionTile> createState() =>
      _NeumorphicSelectionTileState();
}

class _NeumorphicSelectionTileState extends State<NeumorphicSelectionTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;

    final effectiveAccent = widget.accentColor ?? colorScheme.primary;
    final effectiveRadius = widget.borderRadius ?? AppRadius.mdRadius;

    final Color surfaceStart = ThemeUtils.surfaceGradientStart(
      baseColor,
      isDark,
    );
    final Color surfaceEnd = ThemeUtils.surfaceGradientEnd(baseColor, isDark);

    final Color borderColor = widget.isSelected
        ? effectiveAccent.withValues(alpha: isDark ? 0.65 : 0.45)
        : ThemeUtils.subtleBorderColor(isDark, isPressed: _isPressed);

    final List<BoxShadow> effectiveShadows = widget.isSelected
        ? AppShadows.buttonPressed(isDark: isDark)
        : AppShadows.softButton(isDark: isDark);

    final Widget? effectiveLeading = widget.leading;

    final Widget? effectiveTrailing =
        widget.trailing ??
        (widget.showDefaultIndicator
            ? AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: widget.isMultiple
                      ? BoxShape.rectangle
                      : BoxShape.circle,
                  borderRadius: widget.isMultiple
                      ? BorderRadius.circular(6)
                      : null,
                  color: widget.isSelected
                      ? effectiveAccent
                      : Colors.transparent,
                  border: Border.all(
                    color: widget.isSelected
                        ? effectiveAccent
                        : ThemeUtils.subtleBorderColor(isDark),
                    width: 1.5,
                  ),
                  boxShadow: widget.isSelected
                      ? AppShadows.activeDot(color: effectiveAccent)
                      : null,
                ),
                child: widget.isSelected
                    ? Center(
                        child: widget.indicatorSvgPath != null
                            ? SvgPicture.asset(
                                widget.indicatorSvgPath!,
                                width: 14,
                                height: 14,
                                colorFilter: ColorFilter.mode(
                                  colorScheme.onPrimary,
                                  BlendMode.srcIn,
                                ),
                              )
                            : Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: colorScheme.onPrimary,
                              ),
                      )
                    : null,
              )
            : null);

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapCancel: () => setState(() => _isPressed = false),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 6.0),
            padding:
                widget.padding ??
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            decoration: BoxDecoration(
              borderRadius: effectiveRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.isSelected
                      ? Color.alphaBlend(
                          effectiveAccent.withValues(
                            alpha: isDark ? 0.16 : 0.10,
                          ),
                          surfaceStart,
                        )
                      : surfaceStart,
                  widget.isSelected
                      ? Color.alphaBlend(
                          effectiveAccent.withValues(
                            alpha: isDark ? 0.22 : 0.14,
                          ),
                          surfaceEnd,
                        )
                      : surfaceEnd,
                ],
              ),
              border: Border.all(
                color: borderColor,
                width: widget.isSelected ? 1.5 : 1.0,
              ),
              boxShadow: effectiveShadows,
            ),
            child: Row(
              children: [
                if (effectiveLeading != null) ...[
                  effectiveLeading,
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.title != null)
                        widget.title!
                      else if (widget.titleText != null)
                        Text(
                          widget.titleText!,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: widget.isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: widget.isSelected
                                ? effectiveAccent
                                : colorScheme.onSurface,
                          ),
                        ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 4),
                        widget.subtitle!,
                      ] else if (widget.subtitleText != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitleText!,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurface.withValues(
                              alpha: 0.65,
                            ),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (effectiveTrailing != null) ...[
                  const SizedBox(width: 12),
                  effectiveTrailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
