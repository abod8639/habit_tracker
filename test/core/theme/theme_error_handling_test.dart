import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_theme_colors.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeUtils Robust Error Handling & Fallbacks', () {
    test('buildThemeData gracefully handles empty or partially missing colors map', () {
      // Empty colors map would previously crash on colors['primary']!
      final theme = ThemeUtils.buildThemeData(
        forceDark: false,
        colors: {},
        isDarkTheme: false,
      );

      expect(theme, isNotNull);
      expect(theme.primaryColor, isNotNull);
      expect(theme.colorScheme.primary, isNotNull);
      expect(theme.scaffoldBackgroundColor, isNotNull);
    });

    test('parseColor safely returns fallback for malformed hex strings or types', () {
      expect(ThemeUtils.parseColor('#invalid'), equals(Colors.grey));
      expect(ThemeUtils.parseColor('#12'), equals(Colors.grey));
      expect(ThemeUtils.parseColor('not-a-hex', fallback: Colors.red), equals(Colors.red));
      expect(ThemeUtils.parseColor(null, fallback: Colors.blue), equals(Colors.blue));

      // Valid cases
      expect(ThemeUtils.parseColor('#FFF'), equals(const Color(0xFFFFFFFF)));
      expect(ThemeUtils.parseColor('#000000'), equals(const Color(0xFF000000)));
      expect(ThemeUtils.parseColor(const Color(0xFFAABBCC)), equals(const Color(0xFFAABBCC)));
    });

    test('adjustBrightness clamps out-of-range brightness values safely', () {
      expect(() => ThemeUtils.adjustBrightness(Colors.red, -0.5), returnsNormally);
      expect(() => ThemeUtils.adjustBrightness(Colors.red, 1.5), returnsNormally);

      final darkened = ThemeUtils.adjustBrightness(Colors.white, -1.0);
      expect(darkened, equals(Colors.black));
    });

    test('isDarkTheme safely handles invalid or missing theme map', () {
      expect(ThemeUtils.isDarkTheme({}), isFalse);
      expect(ThemeUtils.isDarkTheme({'background': 'malformed'}), isFalse);
      expect(ThemeUtils.isDarkTheme({'isDark': true}), isTrue);
    });

    test('AppThemeColors.fallback provides complete set of non-null colors', () {
      final light = AppThemeColors.fallback(false);
      final dark = AppThemeColors.fallback(true);

      expect(light.debossedSurface, isNotNull);
      expect(light.subtleBorder, isNotNull);
      expect(dark.debossedSurface, isNotNull);
      expect(dark.subtleBorder, isNotNull);
    });

    test('AppRadius clamps negative inputs to zero', () {
      final radius = AppRadius.circular(-10.0);
      expect(radius.topLeft.x, equals(0.0));
      expect(radius.topLeft.y, equals(0.0));
    });
  });
}
