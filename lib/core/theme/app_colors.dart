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

  // ── Semantic Status & Gamification Accents ────────────────────────────────
  static const Color successLight = Color(0xFF059669);
  static const Color successDark = Color(0xFF10B981);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFF59E0B);
  static const Color infoLight = Color(0xFF0284C7);
  static const Color infoDark = Color(0xFF06B6D4);
  static const Color dangerLight = Color(0xFFDC2626);
  static const Color dangerDark = Color(0xFFEF4444);

  static Color success(bool isDark) => isDark ? successDark : successLight;
  static Color warning(bool isDark) => isDark ? warningDark : warningLight;
  static Color info(bool isDark) => isDark ? infoDark : infoLight;
  static Color danger(bool isDark) => isDark ? dangerDark : dangerLight;

  static const Color streakFlame = Color(0xFFFF6D00);
  static const Color streakAmber = Color(0xFFFF8F00);
  static const Color streakEmber = Color(0xFFFF5722);
  static const Color streakGold = Color(0xFFFFB300);

  static const Color epicPurple = Color(0xFFA855F7);
  static const Color violetAccent = Color(0xFF8B5CF6);
  static const Color deepViolet = Color(0xFF7C3AED);
  static const Color duelPink = Color(0xFFEC4899);
  static const Color roseAccent = Color(0xFFF43F5E);
  static const Color skyBlue = Color(0xFF3B82F6);
  static const Color indigoAccent = Color(0xFF6366F1);
  static const Color tealAccent = Color(0xFF2DD4BF);
  static const Color limeAccent = Color(0xFFBEF264);
  static const Color greenStrong = Color(0xFF16A34A);
  static const Color greenBright = Color(0xFF22C55E);
  static const Color orangeWarm = Color(0xFFFB923C);
  static const Color orangeDeep = Color(0xFFEA580C);
  static const Color orangeVivid = Color(0xFFF97316);
  static const Color skyVibrant = Color(0xFF0EA5E9);
  static const Color cyanBright = Color(0xFF22D3EE);
  static const Color blueRoyal = Color(0xFF2563EB);
  static const Color skyLight = Color(0xFF38BDF8);
  static const Color pinkSoft = Color(0xFFFBCFE8);
  static const Color pinkVibrant = Color(0xFFF472B6);
  static const Color yellowGold = Color(0xFFFACC15);
  static const Color amberDeep = Color(0xFFB45309);
  static const Color slateLight = Color(0xFF94A3B8);
  static const Color slateDark = Color(0xFF64748B);
  static const Color darkFrameBase = Color(0xFF1F242D);

  // ── Medals & League Tiers ─────────────────────────────────────────────────
  static const Color medalGold = Color(0xFFF59E0B);
  static const Color medalSilver = Color(0xFF94A3B8);
  static const Color medalBronze = Color(0xFFCD7F32);

  static const Color leagueBronze = Color(0xFFCD7F32);
  static const Color leagueSilver = Color(0xFF94A3B8);
  static const Color leagueGold = Color(0xFFF59E0B);
  static const Color leaguePlatinum = Color(0xFF06B6D4);
  static const Color leagueDiamond = Color(0xFFA855F7);

  // ── Scrims & Overlays ─────────────────────────────────────────────────────
  static const Color onAccentLight = Colors.white;
  static const Color transparent = Colors.transparent;
  static Color darkScrim([double alpha = 0.55]) =>
      Colors.black.withValues(alpha: alpha);
}
