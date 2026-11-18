import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';

/// A reusable tactile Neumorphic header for cards, sections, and dialogs.
/// Displays an embossed circular icon, clean title, and optional trailing widget.
class NeumorphicCardHeader extends StatelessWidget {
  final IconData? icon;
  final String? title;
  final Widget? trailing;
  final Color? iconColor;
  final TextStyle? titleStyle;

  const NeumorphicCardHeader({
    super.key,
    this.icon,
    this.title,
    this.trailing,
    this.iconColor,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final effectiveIconColor = iconColor ?? colorScheme.primary;

    final baseColor = theme.cardColor;
    final Color surfaceGradientStart = ThemeUtils.surfaceGradientStart(
      baseColor,
      isDark,
    );

    final Color surfaceGradientEnd = ThemeUtils.surfaceGradientEnd(
      baseColor,
      isDark,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [surfaceGradientStart, surfaceGradientEnd],
                    ),
                    border: Border.all(
                      color: ThemeUtils.subtleBorderColor(isDark),
                      width: 1.0,
                    ),
                    boxShadow: AppShadows.dotIndicator(isDark: isDark),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color: effectiveIconColor,
                  ),
                ),
              const SizedBox(width: 12),
              Text(
                title ?? "",
                style:
                    titleStyle ??
                    theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                      color: colorScheme.onSurface,
                    ),
              ),
            ],
          ),
          ?trailing,
        ],
      ),
    );
  }
}
