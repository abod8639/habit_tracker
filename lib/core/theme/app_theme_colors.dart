import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';
import 'theme_utils.dart';

/// Custom theme extension providing unified application colors not natively
/// covered by standard [ColorScheme].
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color debossedSurface;
  final Color subtleBorder;
  final Color disabledSurface;
  final Color drawerScanIcon;
  final Color drawerStatsIcon;
  final Color drawerAiIcon;
  final Color drawerSettingsIcon;
  final Color success;
  final Color warning;
  final Color info;
  final Color danger;

  const AppThemeColors({
    required this.debossedSurface,
    required this.subtleBorder,
    required this.disabledSurface,
    required this.drawerScanIcon,
    required this.drawerStatsIcon,
    required this.drawerAiIcon,
    required this.drawerSettingsIcon,
    required this.success,
    required this.warning,
    required this.info,
    required this.danger,
  });

  /// Factory creating an [AppThemeColors] instance tailored for light or dark modes.
  factory AppThemeColors.fromTheme({
    required bool isDark,
    required Color surfaceColor,
  }) {
    return AppThemeColors(
      debossedSurface: ThemeUtils.debossedSurfaceColor(surfaceColor, isDark),
      subtleBorder: ThemeUtils.subtleBorderColor(isDark),
      disabledSurface: AppColors.disabledSurface(isDark),
      drawerScanIcon: AppColors.drawerScan,
      drawerStatsIcon: AppColors.drawerStats,
      drawerAiIcon: AppColors.drawerAiCoach,
      drawerSettingsIcon: AppColors.drawerSettings,
      success: AppColors.success(isDark),
      warning: AppColors.warning(isDark),
      info: AppColors.info(isDark),
      danger: AppColors.danger(isDark),
    );
  }

  /// Default fallback instance when no extension is found in current theme context.
  factory AppThemeColors.fallback(bool isDark) {
    final surfaceColor = isDark
        ? const Color(0xFF1E2228)
        : const Color(0xFFE8EEF5);
    return AppThemeColors.fromTheme(isDark: isDark, surfaceColor: surfaceColor);
  }

  @override
  ThemeExtension<AppThemeColors> copyWith({
    Color? debossedSurface,
    Color? subtleBorder,
    Color? disabledSurface,
    Color? drawerScanIcon,
    Color? drawerStatsIcon,
    Color? drawerAiIcon,
    Color? drawerSettingsIcon,
    Color? success,
    Color? warning,
    Color? info,
    Color? danger,
  }) {
    return AppThemeColors(
      debossedSurface: debossedSurface ?? this.debossedSurface,
      subtleBorder: subtleBorder ?? this.subtleBorder,
      disabledSurface: disabledSurface ?? this.disabledSurface,
      drawerScanIcon: drawerScanIcon ?? this.drawerScanIcon,
      drawerStatsIcon: drawerStatsIcon ?? this.drawerStatsIcon,
      drawerAiIcon: drawerAiIcon ?? this.drawerAiIcon,
      drawerSettingsIcon: drawerSettingsIcon ?? this.drawerSettingsIcon,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      danger: danger ?? this.danger,
    );
  }

  @override
  ThemeExtension<AppThemeColors> lerp(
    covariant ThemeExtension<AppThemeColors>? other,
    double t,
  ) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      debossedSurface: Color.lerp(debossedSurface, other.debossedSurface, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
      disabledSurface: Color.lerp(disabledSurface, other.disabledSurface, t)!,
      drawerScanIcon: Color.lerp(drawerScanIcon, other.drawerScanIcon, t)!,
      drawerStatsIcon: Color.lerp(drawerStatsIcon, other.drawerStatsIcon, t)!,
      drawerAiIcon: Color.lerp(drawerAiIcon, other.drawerAiIcon, t)!,
      drawerSettingsIcon: Color.lerp(
        drawerSettingsIcon,
        other.drawerSettingsIcon,
        t,
      )!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}
