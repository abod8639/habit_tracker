import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'stats_neumorphic_utils.dart';

/// Reusable Neumorphic statistic metric well displaying a luminous SVG orb,
/// tabular animated value, and clean accent-dot label.
class StatItem extends StatefulWidget {
  final String title;
  final String value;
  final String? subtitle;
  final String? tooltip;
  final IconData? icon;
  final String? svgPath;
  final Color? svgColor;
  final Color color;
  final VoidCallback? onTap;
  final bool isMuted;
  final bool expanded;
  final EdgeInsetsGeometry margin;

  const StatItem({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.tooltip,
    this.icon,
    this.svgPath,
    this.svgColor,
    required this.color,
    this.onTap,
    this.isMuted = false,
    this.expanded = true,
    this.margin = const EdgeInsets.symmetric(horizontal: 4),
  }) : assert(icon != null || svgPath != null, 'Provide icon or svgPath.');

  @override
  State<StatItem> createState() => _StatItemState();
}

class _StatItemState extends State<StatItem> {
  bool _isPressed = false;
  bool _isHovered = false;

  bool get _isInteractive => widget.onTap != null;

  void _handleTapDown(TapDownDetails _) {
    if (!_isInteractive) return;
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    if (!_isInteractive) return;
    setState(() => _isPressed = false);
    HapticFeedback.selectionClick();
    widget.onTap?.call();
  }

  void _handleTapCancel() {
    if (!_isInteractive) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final isPhone = ResponsiveUtils.isPhone(context);

    final baseColor = theme.cardColor;
    final Color accent = widget.isMuted
        ? (Color.lerp(widget.color, colorScheme.onSurfaceVariant, 0.7) ??
            colorScheme.onSurfaceVariant)
        : widget.color;

    final Color surfaceStart = isDark
        ? (Color.lerp(baseColor, Colors.white, 0.08) ?? baseColor)
        : (Color.lerp(baseColor, Colors.white, 0.78) ?? baseColor);
    final Color surfaceEnd = isDark
        ? (Color.lerp(baseColor, Colors.black, 0.24) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFA3B1C6), 0.14) ?? baseColor);

    final double orbSize = isPhone ? 44.0 : 50.0;
    final double effectiveIconSize = isPhone ? 22.0 : 25.0;

    final double activeScale = !_isInteractive
        ? 1.0
        : (_isPressed ? 0.96 : (_isHovered ? 1.015 : 1.0));

    final double accentAlpha = widget.isMuted
        ? (isDark ? 0.02 : 0.01)
        : isDark
            ? (_isHovered && _isInteractive ? 0.09 : 0.05)
            : (_isHovered && _isInteractive ? 0.05 : 0.025);

    Widget content = Semantics(
      container: true,
      button: _isInteractive,
      excludeSemantics: true,
      label: widget.subtitle != null
          ? '${widget.title}: ${widget.value} ${widget.subtitle}'
          : '${widget.title}: ${widget.value}',
      child: MouseRegion(
        onEnter: _isInteractive ? (_) => setState(() => _isHovered = true) : null,
        onExit: _isInteractive ? (_) => setState(() => _isHovered = false) : null,
        cursor: _isInteractive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          child: AnimatedScale(
            scale: activeScale,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              margin: widget.margin,
              decoration: StatsNeumorphicTheme.wellDecoration(
                context,
                borderRadius: AppRadius.well,
                accentColor: accent,
                accentAlpha: accentAlpha,
              ),
              child: ClipRRect(
                borderRadius: AppRadius.wellRadius,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Subtle top ambient halo behind the orb
                    if (!widget.isMuted)
                      Positioned(
                        top: -24,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 220),
                          opacity: _isHovered && _isInteractive ? 1.0 : 0.85,
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  accent.withValues(
                                    alpha: isDark ? 0.13 : 0.075,
                                  ),
                                  accent.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: isPhone ? 13 : 16,
                        horizontal: isPhone ? 8 : 12,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Luminous SVG/Icon orb
                          SizedBox(
                            height: isPhone ? 50 : 54,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: orbSize,
                                height: orbSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color.alphaBlend(
                                        accent.withValues(
                                          alpha: widget.isMuted
                                              ? 0.02
                                              : (isDark ? 0.09 : 0.05),
                                        ),
                                        surfaceStart,
                                      ),
                                      surfaceEnd,
                                    ],
                                  ),
                                  border: Border.all(
                                    color: accent.withValues(
                                      alpha: widget.isMuted
                                          ? (isDark ? 0.12 : 0.10)
                                          : (isDark ? 0.30 : 0.22),
                                    ),
                                    width: 1.0,
                                  ),
                                  boxShadow: [
                                    if (!_isPressed)
                                      ...AppShadows.buttonResting(
                                        isDark: isDark,
                                      ),
                                    if (!widget.isMuted)
                                      BoxShadow(
                                        color: accent.withValues(
                                          alpha: isDark ? 0.18 : 0.11,
                                        ),
                                        blurRadius: _isHovered ? 10 : 7,
                                        offset: const Offset(0, 2),
                                      ),
                                  ],
                                ),
                                child: Center(
                                  child: Opacity(
                                    opacity: widget.isMuted ? 0.55 : 1.0,
                                    child: widget.svgPath != null
                                        ? SvgPicture.asset(
                                            widget.svgPath!,
                                            width: effectiveIconSize,
                                            height: effectiveIconSize,
                                            colorFilter: widget.svgColor != null
                                                ? ColorFilter.mode(
                                                    widget.svgColor!,
                                                    BlendMode.srcIn,
                                                  )
                                                : null,
                                          )
                                        : Icon(
                                            widget.icon,
                                            size: effectiveIconSize,
                                            color: accent,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: isPhone ? 10 : 12),

                          // Odometer-style tabular animated value
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) {
                              final slide = Tween<Offset>(
                                begin: const Offset(0, 0.25),
                                end: Offset.zero,
                              ).animate(animation);
                              return ClipRect(
                                child: FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: slide,
                                    child: child,
                                  ),
                                ),
                              );
                            },
                            child: FittedBox(
                              key: ValueKey<String>(widget.value),
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    widget.value,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: isPhone ? 22 : 25,
                                      height: 1.05,
                                      color: widget.isMuted
                                          ? colorScheme.onSurface
                                              .withValues(alpha: 0.65)
                                          : colorScheme.onSurface,
                                      letterSpacing: -0.5,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                    maxLines: 1,
                                  ),
                                  if (widget.subtitle != null) ...[
                                    const SizedBox(width: 2),
                                    Text(
                                      widget.subtitle!,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: isPhone ? 10.5 : 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Clean accent-dot + readable label
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accent,
                                  boxShadow: widget.isMuted
                                      ? null
                                      : [
                                          BoxShadow(
                                            color: accent.withValues(
                                              alpha: 0.45,
                                            ),
                                            blurRadius: 3,
                                          ),
                                        ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    widget.title,
                                    textAlign: TextAlign.center,
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: isPhone ? 11.5 : 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.9),
                                      letterSpacing: 0.1,
                                    ),
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      content = Tooltip(
        message: widget.tooltip!,
        preferBelow: false,
        child: content,
      );
    }

    return widget.expanded ? Expanded(child: content) : content;
  }
}

/// Backward-compatible builder function delegating to [StatItem].
Widget buildStatItem(
  String title,
  String value,
  IconData? icon,
  Color color, {
  String? svgPath,
  Color? svgColor,
  String? subtitle,
  String? tooltip,
  bool isMuted = false,
  VoidCallback? onTap,
}) {
  return StatItem(
    title: title,
    value: value,
    subtitle: subtitle,
    tooltip: tooltip,
    icon: icon,
    svgPath: svgPath,
    svgColor: svgColor,
    color: color,
    isMuted: isMuted,
    onTap: onTap,
  );
}