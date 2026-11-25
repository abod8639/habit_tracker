import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';

/// A tactile Neumorphic checkbox widget featuring a debossed recessed well
/// when unselected and a vibrant embossed blooming accent when selected.
class NeumorphicCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final double size;
  final BorderRadius? borderRadius;
  final String? checkSvgPath;

  const NeumorphicCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.activeColor,
    this.size = 24.0,
    this.borderRadius,
    this.checkSvgPath,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = theme.cardColor;

    final effectiveColor = activeColor ?? colorScheme.primary;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(6.0);

    final Color wellColor = ThemeUtils.debossedSurfaceColor(baseColor, isDark);

    return MouseRegion(
      cursor: onChanged != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged != null ? () => onChanged!(!value) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: value ? effectiveColor : wellColor,
            borderRadius: effectiveRadius,
            border: Border.all(
              color: value
                  ? effectiveColor
                  : ThemeUtils.subtleBorderColor(isDark),
              width: 1.2,
            ),
            boxShadow: AppShadows.insetWell(isDark: isDark),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: value
                ? (checkSvgPath != null
                      ? Center(
                          key: const ValueKey('checked'),
                          child: SvgPicture.asset(
                            checkSvgPath!,
                            width: size * 0.65,
                            height: size * 0.65,
                            colorFilter: ColorFilter.mode(
                              colorScheme.onPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.check_rounded,
                          key: const ValueKey('checked'),
                          size: size * 0.68,
                          color: colorScheme.onPrimary,
                        ))
                : const SizedBox.shrink(key: ValueKey('unchecked')),
          ),
        ),
      ),
    );
  }
}
