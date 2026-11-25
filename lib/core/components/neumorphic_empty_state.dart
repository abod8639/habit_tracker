import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';

/// A reusable Neumorphic empty state presentation widget.
/// Displays an embossed circular well with an SVG or icon and contextual message.
class NeumorphicEmptyState extends StatelessWidget {
  final IconData? icon;
  final String? svgPath;
  final Color? svgColor;
  final String message;
  final double height;
  final Widget? action;

  const NeumorphicEmptyState({
    super.key,
    this.icon,
    this.svgPath,
    this.svgColor,
    required this.message,
    this.height = 220.0,
    this.action,
  }) : assert(icon != null || svgPath != null, 'Provide icon or svgPath.');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final baseColor = theme.cardColor;
    final wellBase = ThemeUtils.debossedSurfaceColor(baseColor, isDark);

    return SizedBox(
      height: height,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: wellBase,
                shape: BoxShape.circle,
                border: Border.all(
                  color: ThemeUtils.subtleBorderColor(isDark),
                  width: 1.0,
                ),
                boxShadow: AppShadows.wellDual(isDark: isDark),
              ),
              child: Center(
                child: svgPath != null
                    ? SvgPicture.asset(
                        svgPath!,
                        width: 38,
                        height: 38,
                        colorFilter: svgColor != null
                            ? ColorFilter.mode(svgColor!, BlendMode.srcIn)
                            : null,
                      )
                    : Icon(
                        icon,
                        size: 36,
                        color: colorScheme.outline.withValues(alpha: 0.65),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 14),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
