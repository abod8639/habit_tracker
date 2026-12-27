import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_theme_colors.dart';
import '../utils/app_logger.dart';

class ThemeUtils {
  static Color getContrastColor(Color backgroundColor) {
    return _shouldUseDarkText(backgroundColor)
        ? const Color(0xFF1F2328)
        : Colors.white;
  }

  static bool _shouldUseDarkText(Color backgroundColor) {
    // In modern Flutter, r, g, b are doubles in the range [0.0, 1.0].
    final brightness =
        backgroundColor.r * 0.299 +
        backgroundColor.g * 0.587 +
        backgroundColor.b * 0.114;
    return brightness > 0.5;
  }

  static Color adjustBrightness(Color color, double brightness) {
    final safeBrightness = brightness.clamp(0.0, 1.0);
    return HSLColor.fromColor(color).withLightness(safeBrightness).toColor();
  }

  static ThemeData buildThemeData({
    required bool forceDark,
    required Map<String, Color> colors,
    required bool isDarkTheme,
    Color? customBackground,
  }) {
    final primary = colors['primary'] ?? const Color(0xFF0969DA);
    final secondary = colors['secondary'] ?? const Color(0xFF54A0FF);
    final error = colors['error'] ?? const Color(0xFFCF222E);

    final rawBackground = colors['background'] ??
        (isDarkTheme ? const Color(0xFF1E2228) : const Color(0xFFE8EEF5));
    final rawSurface = colors['surface'] ?? rawBackground;

    final backgroundColor = customBackground ??
        (forceDark && !isDarkTheme
            ? adjustBrightness(rawBackground, 0.2)
            : rawBackground);

    final surfaceColor = forceDark && !isDarkTheme
        ? adjustBrightness(rawSurface, 0.2)
        : rawSurface;

    final brightness = _shouldUseDarkText(backgroundColor)
        ? Brightness.light
        : Brightness.dark;

    final onPrimary = colors['onPrimary'] ?? getContrastColor(primary);
    final onSecondary = colors['onSecondary'] ?? getContrastColor(secondary);
    final onSurfaceColor = getContrastColor(surfaceColor);
    final onBackgroundColor = getContrastColor(backgroundColor);

    return ThemeData(
      brightness: brightness,
      primaryColor: primary,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialogRadius),
      ),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: onSecondary,
        error: error,
        onError: getContrastColor(error),
        surface: surfaceColor,
        onSurface: onSurfaceColor,
        surfaceContainerLowest: surfaceColor,
        surfaceContainerHighest: surfaceColor.withValues(alpha: 0.7),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      extensions: [
        AppThemeColors.fromTheme(
          isDark: brightness == Brightness.dark,
          surfaceColor: surfaceColor,
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        shadowColor: primary.withValues(alpha: 0.15),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: secondary,
        foregroundColor: onSecondary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: onPrimary,
          backgroundColor: primary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return Colors.grey;
        }),
        checkColor: WidgetStateProperty.all(onPrimary),
      ),
      textTheme: _createTextTheme(brightness, onBackgroundColor),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: surfaceColor,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: BorderSide(color: primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: BorderSide(color: primary, width: 2),
        ),
      ),
    );
  }

  static TextTheme _createTextTheme(Brightness brightness, Color textColor) {
    final baseTextTheme = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    return baseTextTheme.apply(bodyColor: textColor, displayColor: textColor);
  }

  static bool isDarkTheme(Map<String, dynamic> themeColors) {
    if (themeColors.containsKey('isDark')) {
      return themeColors['isDark'] == true;
    }

    Color colorToAnalyze;

    if (themeColors.containsKey('background')) {
      colorToAnalyze = parseColor(themeColors['background']);
    } else if (themeColors.containsKey('surface')) {
      colorToAnalyze = parseColor(themeColors['surface']);
    } else if (themeColors.containsKey('primary')) {
      colorToAnalyze = parseColor(themeColors['primary']);
    } else {
      return false;
    }

    try {
      double r = colorToAnalyze.r;
      double g = colorToAnalyze.g;
      double b = colorToAnalyze.b;

      double hsp = math.sqrt(0.299 * (r * r) + 0.587 * (g * g) + 0.114 * (b * b));

      return hsp < 0.5; // Scale is 0.0 to 1.0 in modern Flutter
    } catch (e, st) {
      AppLogger.warning(
        'Failed to compute color luminance, defaulting to light',
        tag: 'ThemeUtils',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  static Color parseColor(dynamic colorValue, {Color fallback = Colors.grey}) {
    if (colorValue is Color) {
      return colorValue;
    } else if (colorValue is int) {
      try {
        return Color(colorValue);
      } catch (e, st) {
        AppLogger.warning(
          'Failed to parse int color "$colorValue", using fallback',
          tag: 'ThemeUtils',
          error: e,
          stackTrace: st,
        );
        return fallback;
      }
    } else if (colorValue is String) {
      final trimmed = colorValue.trim();
      if (trimmed.startsWith('#')) {
        String hex = trimmed.replaceAll('#', '');
        if (hex.length == 3) {
          hex = 'FF${hex[0]}${hex[0]}${hex[1]}${hex[1]}${hex[2]}${hex[2]}';
        } else if (hex.length == 6) {
          hex = 'FF$hex';
        } else if (hex.length != 8) {
          return fallback;
        }
        try {
          return Color(int.parse(hex, radix: 16));
        } catch (e, st) {
          AppLogger.warning(
            'Failed to parse hex color "$colorValue", using fallback',
            tag: 'ThemeUtils',
            error: e,
            stackTrace: st,
          );
          return fallback;
        }
      } else if (trimmed.startsWith('0x') || trimmed.startsWith('0X')) {
        try {
          return Color(int.parse(trimmed));
        } catch (e, st) {
          AppLogger.warning(
            'Failed to parse 0x color "$colorValue", using fallback',
            tag: 'ThemeUtils',
            error: e,
            stackTrace: st,
          );
          return fallback;
        }
      }
    }
    return fallback;
  }

  // ── Unified Neumorphic Lighting & Surface Utilities ────────────────────────

  /// Calculates top-left light highlight tone for convex Neumorphic surfaces.
  static Color surfaceGradientStart(Color baseColor, bool isDark) {
    return isDark
        ? (Color.lerp(baseColor, Colors.white, 0.04) ?? baseColor)
        : (Color.lerp(baseColor, Colors.white, 0.40) ?? baseColor);
  }

  /// Calculates bottom-right depth shadow tone for convex Neumorphic surfaces.
  static Color surfaceGradientEnd(Color baseColor, bool isDark) {
    return isDark
        ? (Color.lerp(baseColor, Colors.black, 0.16) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFA3B1C6), 0.09) ?? baseColor);
  }

  /// Returns a pre-configured [LinearGradient] for tactile Neumorphic cards and buttons.
  static LinearGradient softGradient({
    required Color baseColor,
    required bool isDark,
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
  }) {
    return LinearGradient(
      begin: begin,
      end: end,
      colors: [
        surfaceGradientStart(baseColor, isDark),
        surfaceGradientEnd(baseColor, isDark),
      ],
    );
  }

  /// Unified crisp hairline border color for tactile Neumorphic edges.
  static Color subtleBorderColor(bool isDark, {bool isPressed = false}) {
    return isDark
        ? Colors.white.withValues(alpha: isPressed ? 0.03 : 0.06)
        : Colors.white.withValues(alpha: isPressed ? 0.35 : 0.82);
  }

  /// Recessed/debossed inner surface color for well containers and inputs.
  static Color debossedSurfaceColor(Color baseColor, bool isDark) {
    return isDark
        ? (Color.lerp(baseColor, Colors.black, 0.28) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFDCE2EC), 0.35) ?? baseColor);
  }

  /// Unified disabled container surface color adapted for light/dark theme.
  static Color disabledSurfaceColor(bool isDark) {
    return AppColors.disabledSurface(isDark);
  }

  /// Calculates top-left light highlight tone for primary / accent convex buttons.
  static Color accentGradientStart(Color accentColor, bool isDark) {
    return Color.lerp(accentColor, Colors.white, isDark ? 0.12 : 0.18) ??
        accentColor;
  }

  /// Calculates bottom-right depth shadow tone for primary / accent convex buttons.
  static Color accentGradientEnd(Color accentColor, bool isDark) {
    return Color.lerp(accentColor, Colors.black, isDark ? 0.18 : 0.12) ??
        accentColor;
  }

  /// Returns a pre-configured [LinearGradient] for primary/accent Neumorphic buttons.
  static LinearGradient accentGradient({
    required Color accentColor,
    required bool isDark,
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
  }) {
    return LinearGradient(
      begin: begin,
      end: end,
      colors: [
        accentGradientStart(accentColor, isDark),
        accentGradientEnd(accentColor, isDark),
      ],
    );
  }
}
