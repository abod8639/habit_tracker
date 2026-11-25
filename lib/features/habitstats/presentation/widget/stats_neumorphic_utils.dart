import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/components/neumorphic_card_header.dart';
import 'package:habit_tracker/core/components/neumorphic_icon_button.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';

export 'package:habit_tracker/core/components/neumorphic_card_header.dart';
export 'package:habit_tracker/core/components/neumorphic_empty_state.dart';
export 'package:habit_tracker/core/components/neumorphic_icon_button.dart';
export 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';

/// Backward-compatible alias for [NeumorphicCardHeader].
typedef StatsCardHeader = NeumorphicCardHeader;

/// Backward-compatible alias for [NeumorphicIconButton].
typedef NeumorphicCircularButton = NeumorphicIconButton;

/// Centralized Neumorphism & Soft UI styling utilities for Habit Stats feature.
/// Delegates shadow calculations and curvature scales directly to centralized
/// [AppShadows] and [AppRadius] design tokens.
abstract final class StatsNeumorphicTheme {
  /// Base surface gradient with top-left light source reflection.
  static LinearGradient surfaceGradient(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;

    final Color surfaceGradientStart = isDark
        ? (Color.lerp(baseColor, Colors.white, 0.04) ?? baseColor)
        : (Color.lerp(baseColor, Colors.white, 0.45) ?? baseColor);

    final Color surfaceGradientEnd = isDark
        ? (Color.lerp(baseColor, Colors.black, 0.15) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFA3B1C6), 0.08) ?? baseColor);

    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [surfaceGradientStart, surfaceGradientEnd],
    );
  }

  /// Ambient raised card decoration with unified [AppShadows.softCard].
  static BoxDecoration cardDecoration(
    BuildContext context, {
    double borderRadius = AppRadius.card,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color borderColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.80);

    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: surfaceGradient(context),
      border: Border.all(
        color: borderColor,
        width: 1.2,
      ),
      boxShadow: AppShadows.softCard(isDark: isDark),
    );
  }

  /// Debossed / recessed well decoration with unified [AppShadows.wellDual].
  static BoxDecoration wellDecoration(
    BuildContext context, {
    double borderRadius = AppRadius.well,
    Color? accentColor,
    double accentAlpha = 0.08,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;

    final wellBase = isDark
        ? (Color.lerp(baseColor, Colors.black, 0.22) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFDCE2EC), 0.30) ?? baseColor);

    final surfaceColor = accentColor != null
        ? (Color.lerp(wellBase, accentColor, accentAlpha) ?? wellBase)
        : wellBase;

    final Color borderColor = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.70);

    return BoxDecoration(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor,
        width: 1.0,
      ),
      boxShadow: AppShadows.wellDual(isDark: isDark),
    );
  }

  /// Circular or pill soft badge decoration with unified [AppShadows.badge].
  static BoxDecoration badgeDecoration(
    BuildContext context, {
    Color? color,
    double borderRadius = AppRadius.badge,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;
    final badgeColor = color ?? theme.colorScheme.primary;

    final badgeBase = isDark
        ? (Color.lerp(baseColor, Colors.black, 0.18) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFDCE2EC), 0.28) ?? baseColor);

    final surfaceColor =
        Color.lerp(
          badgeBase,
          badgeColor,
          isDark ? 0.14 : 0.09,
        ) ??
        badgeBase;

    return BoxDecoration(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: badgeColor.withValues(alpha: isDark ? 0.35 : 0.25),
        width: 1.0,
      ),
      boxShadow: AppShadows.badge(isDark: isDark),
    );
  }
}

/// Shared interactive Neumorphic metric well used across the Summary Card row.
/// Unifies press/hover physics, ambient top halo, padding, and accessibility semantics.
class SummaryMetricWell extends StatefulWidget {
  final String semanticsLabel;
  final Color accentColor;
  final Color? haloSecondaryColor;
  final double accentAlpha;
  final double? hoverAccentAlpha;
  final double haloAlpha;
  final double haloSize;
  final bool showHalo;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final List<Widget> backgroundLayers;
  final Widget Function(BuildContext context, bool isPressed, bool isHovered)
      builder;

  const SummaryMetricWell({
    super.key,
    required this.semanticsLabel,
    required this.accentColor,
    this.haloSecondaryColor,
    required this.accentAlpha,
    this.hoverAccentAlpha,
    this.haloAlpha = 0.14,
    this.haloSize = 94,
    this.showHalo = true,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.backgroundLayers = const [],
    required this.builder,
  });

  @override
  State<SummaryMetricWell> createState() => _SummaryMetricWellState();
}

class _SummaryMetricWellState extends State<SummaryMetricWell> {
  bool _isPressed = false;
  bool _isHovered = false;

  bool get _isInteractive => widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    final isPhone = ResponsiveUtils.isPhone(context);
    final effectiveAlpha = _isHovered && _isInteractive
        ? (widget.hoverAccentAlpha ?? widget.accentAlpha)
        : widget.accentAlpha;

    return Semantics(
      container: true,
      button: _isInteractive,
      excludeSemantics: true,
      label: widget.semanticsLabel,
      child: MouseRegion(
        onEnter:
            _isInteractive ? (_) => setState(() => _isHovered = true) : null,
        onExit:
            _isInteractive ? (_) => setState(() => _isHovered = false) : null,
        cursor: _isInteractive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _isInteractive
              ? (_) => setState(() => _isPressed = true)
              : null,
          onTapUp: _isInteractive
              ? (_) {
                  setState(() => _isPressed = false);
                  HapticFeedback.selectionClick();
                  widget.onTap?.call();
                }
              : null,
          onTapCancel: _isInteractive
              ? () => setState(() => _isPressed = false)
              : null,
          child: AnimatedScale(
            scale: !_isInteractive
                ? 1.0
                : (_isPressed ? 0.96 : (_isHovered ? 1.015 : 1.0)),
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: widget.margin,
              decoration: StatsNeumorphicTheme.wellDecoration(
                context,
                borderRadius: AppRadius.well,
                accentColor: widget.accentColor,
                accentAlpha: effectiveAlpha,
              ),
              child: ClipRRect(
                borderRadius: AppRadius.wellRadius,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (widget.showHalo)
                      Positioned(
                        top: -24,
                        child: Container(
                          width: widget.haloSize,
                          height: widget.haloSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                widget.accentColor.withValues(
                                  alpha: widget.haloAlpha,
                                ),
                                (widget.haloSecondaryColor ??
                                        widget.accentColor)
                                    .withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ...widget.backgroundLayers,
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: isPhone ? 13 : 16,
                        horizontal: isPhone ? 8 : 11,
                      ),
                      child: widget.builder(context, _isPressed, _isHovered),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Consistent odometer-style animated value container for Summary wells.
class SummaryOdometerValue extends StatelessWidget {
  final Key valueKey;
  final Widget child;

  const SummaryOdometerValue({
    super.key,
    required this.valueKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isPhone = ResponsiveUtils.isPhone(context);
    return SizedBox(
      height: isPhone ? 26 : 30,
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          transitionBuilder: (widget, anim) => ClipRect(
            child: FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(anim),
                child: widget,
              ),
            ),
          ),
          child: FittedBox(
            key: valueKey,
            fit: BoxFit.scaleDown,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Compact glowing gradient progress bar aligned inside the 8px momentum band.
class SummaryMicroProgressTrack extends StatelessWidget {
  final double progress;
  final bool active;
  final Color startColor;
  final Color endColor;
  final double minVisibleFraction;

  const SummaryMicroProgressTrack({
    super.key,
    required this.progress,
    required this.active,
    required this.startColor,
    required this.endColor,
    this.minVisibleFraction = 0.12,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final trackColor = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: isDark ? 0.20 : 0.18,
    );

    return Container(
      width: 44,
      height: 4,
      decoration: BoxDecoration(
        borderRadius: AppRadius.pillRadius,
        color: trackColor,
      ),
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedFractionallySizedBox(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        widthFactor: active ? progress.clamp(minVisibleFraction, 1.0) : 0.0,
        child: Container(
          height: 4,
          decoration: BoxDecoration(
            borderRadius: AppRadius.pillRadius,
            gradient: LinearGradient(colors: [startColor, endColor]),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: startColor.withValues(alpha: 0.45),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
        ),
      ),
    );
  }
}

/// Unified bottom accent pill label shared by all three Summary wells.
class SummaryMetricPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool active;

  const SummaryMetricPill({
    super.key,
    required this.label,
    required this.color,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPhone = ResponsiveUtils.isPhone(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: AppRadius.pillRadius,
        color: color.withValues(
          alpha: active ? (isDark ? 0.16 : 0.10) : (isDark ? 0.08 : 0.06),
        ),
        border: Border.all(
          color: color.withValues(
            alpha: active ? (isDark ? 0.28 : 0.18) : (isDark ? 0.14 : 0.10),
          ),
          width: 0.7,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: isPhone ? 10.5 : 11.5,
            fontWeight: FontWeight.w700,
            color: active ? color : theme.colorScheme.onSurfaceVariant,
            letterSpacing: 0.15,
          ),
          maxLines: 1,
        ),
      ),
    );
  }
}
