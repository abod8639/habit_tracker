import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Presentation-layer visual color tokens for domain titles and avatar frames,
/// keeping the domain layer free of Flutter UI dependencies.
abstract final class ProfileCustomizationVisuals {
  static const Map<String, Color> _titleColors = {
    'rookie': AppColors.successDark,
    'habit_builder': AppColors.skyBlue,
    'streak_warrior': AppColors.streakFlame,
    'perfectionist': AppColors.infoDark,
    'weekly_titan': AppColors.warningDark,
    'social_beacon': AppColors.orangeWarm,
    'diamond_elite': AppColors.violetAccent,
    'century_legend': AppColors.duelPink,
    'active_centurion': AppColors.deepViolet,
    'perfect_sovereign': AppColors.warningLight,
    'xp_titan': AppColors.roseAccent,
    'unbreakable': AppColors.dangerDark,
  };

  static const Map<String, ({List<Color> gradient, Color glow})> _frameVisuals =
      {
    'classic': (
      gradient: [AppColors.slateLight, AppColors.slateDark],
      glow: AppColors.slateLight,
    ),
    'pastel_bunny': (
      gradient: [AppColors.pinkSoft, AppColors.pinkVibrant],
      glow: AppColors.pinkVibrant,
    ),
    'ignite_spark': (
      gradient: [AppColors.yellowGold, AppColors.orangeDeep],
      glow: AppColors.orangeVivid,
    ),
    'emerald_aura': (
      gradient: [AppColors.successDark, AppColors.infoDark],
      glow: AppColors.successDark,
    ),
    'momentum_surge': (
      gradient: [AppColors.limeAccent, AppColors.greenStrong],
      glow: AppColors.greenBright,
    ),
    'solar_flare': (
      gradient: [AppColors.warningDark, AppColors.dangerDark],
      glow: AppColors.warningDark,
    ),
    'shield_of_resolve': (
      gradient: [AppColors.warningDark, AppColors.skyVibrant],
      glow: AppColors.skyVibrant,
    ),
    'royal_cobalt': (
      gradient: [AppColors.skyBlue, AppColors.indigoAccent],
      glow: AppColors.skyBlue,
    ),
    'routine_clockwork': (
      gradient: [AppColors.amberDeep, AppColors.epicPurple],
      glow: AppColors.epicPurple,
    ),
    'focus_prism': (
      gradient: [AppColors.cyanBright, AppColors.blueRoyal],
      glow: AppColors.infoDark,
    ),
    'cosmic_amethyst': (
      gradient: [AppColors.epicPurple, AppColors.duelPink],
      glow: AppColors.epicPurple,
    ),
    'mastery_seals': (
      gradient: [AppColors.indigoAccent, AppColors.skyLight],
      glow: AppColors.indigoAccent,
    ),
    'willpower_blades': (
      gradient: [AppColors.slateLight, AppColors.infoDark],
      glow: AppColors.cyanBright,
    ),
    'mythic_prism': (
      gradient: [AppColors.yellowGold, AppColors.infoDark, AppColors.epicPurple],
      glow: AppColors.yellowGold,
    ),
    'apex_horizon': (
      gradient: [AppColors.pinkVibrant, AppColors.tealAccent],
      glow: AppColors.tealAccent,
    ),
    'legend_crest': (
      gradient: [AppColors.yellowGold, AppColors.dangerLight],
      glow: AppColors.yellowGold,
    ),
  };

  static Color titleColor(String? titleId) =>
      _titleColors[titleId] ?? AppColors.successDark;

  static Color frameGlowColor(String frameId) =>
      _frameVisuals[frameId]?.glow ?? AppColors.slateLight;

  static List<Color> frameGradientColors(String frameId) =>
      _frameVisuals[frameId]?.gradient ??
      const [AppColors.slateLight, AppColors.slateDark];
}
