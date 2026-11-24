import 'package:material_ui/material_ui.dart';

/// Centralized color palette and constant design tokens.
/// Holds specific fixed semantic accents and Neumorphic reference tones.
abstract final class AppColors {
  // ── Drawer & Navigation Specific Accents ──────────────────────────────────
  static const Color drawerScan = Color(0xFF03A9F4); // Colors.lightBlue
  static const Color drawerStats = Color(0xFF448AFF); // Colors.blueAccent
  static const Color drawerAiCoach = Color(0xFFE040FB); // Colors.purpleAccent
  static const Color drawerSettings = Color(0xFF607D8B); // Colors.blueGrey

  // ── Neumorphic Tone References ───────────────────────────────────────────
  /// Reference tone for light theme neumorphic depth shadows.
  static const Color neumorphicDepthLight = Color(0xFFA3B1C6);

  /// Reference tone for light theme debossed inner recessed wells.
  static const Color neumorphicDebossedLight = Color(0xFFDCE2EC);

  /// Reference tone for light theme recessed inputs and track backgrounds.
  static const Color neumorphicWellLight = Color(0xFFEFF2F8);

  /// Reference tone for light theme disabled / neutral surfaces.
  static const Color neumorphicDisabledLight = Color(0xFFE2E8F0);

  /// Reference tone for light theme pressed button surfaces.
  static const Color neumorphicPressedLight = Color(0xFFD3DCE8);

  /// Unified disabled container surface color adapted for light/dark theme.
  static Color disabledSurface(bool isDark) {
    return isDark
        ? Colors.white.withValues(alpha: 0.05)
        : neumorphicDisabledLight;
  }

  // ── AI Coach Action Semantic Accents ──────────────────────────────────────
  static const Color actionCompletedDark = Color(0xFFA3E635);
  static const Color actionCompletedLight = Color(0xFF16A34A);
  static const Color actionWarning = Color(0xFFF59E0B);
  static const Color actionRoutine = Color(0xFF8B5CF6);
  static const Color actionReminder = Color(0xFF3B82F6);
  static const Color actionAnalytics = Color(0xFF06B6D4);
  static const Color actionViewInHomeDark = Color(0xFFFB923C);

  static Color actionCompleted(bool isDark) =>
      isDark ? actionCompletedDark : actionCompletedLight;

  static Color actionViewInHome(bool isDark, Color primary) =>
      isDark ? actionViewInHomeDark : primary;

  static Color actionIconSurface(bool isDark) {
    return isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.04);
  }

  static Color actionIconBorder(bool isDark) {
    return isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.08);
  }
}
