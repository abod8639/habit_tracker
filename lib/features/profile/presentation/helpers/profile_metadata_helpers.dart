import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_customization.dart';
import 'profile_customization_visuals.dart';

class LeagueVisualMeta {
  final String title;
  final Color color;
  final String svgPath;

  const LeagueVisualMeta({
    required this.title,
    required this.color,
    required this.svgPath,
  });
}

class BadgeVisualMeta {
  final String title;
  final String description;
  final String svgPath;

  const BadgeVisualMeta({
    required this.title,
    required this.description,
    required this.svgPath,
  });
}

class TitleVisualMeta {
  final String title;
  final String requirement;
  final String svgPath;
  final Color color;

  const TitleVisualMeta({
    required this.title,
    required this.requirement,
    required this.svgPath,
    required this.color,
  });
}

class QuestVisualMeta {
  final String title;
  final String description;

  const QuestVisualMeta({required this.title, required this.description});
}

abstract final class ProfileUiHelpers {
  static const String lockSvg = 'assets/svg/badges/badge_lock.svg';
  static const String flameSvg = 'assets/svg/badges/streak_flame.svg';
  static const String mysterySvg = 'assets/svg/badges/streak_mystery.svg';
  static const String trophySvg = 'assets/svg/trophy.svg';
  static const String lightningSvg = 'assets/svg/lightning.svg';

  static TitleVisualMeta titleMeta(BuildContext context, String? titleId) {
    final l10n = S.of(context);
    final spec =
        ProfileCustomization.titleById(titleId) ??
        ProfileCustomization.titles.first;
    final color = ProfileCustomizationVisuals.titleColor(spec.id);
    switch (spec.id) {
      case 'habit_builder':
        return TitleVisualMeta(
          title: l10n.titleHabitBuilder,
          requirement: l10n.titleHabitBuilderReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'streak_warrior':
        return TitleVisualMeta(
          title: l10n.titleStreakWarrior,
          requirement: l10n.titleStreakWarriorReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'perfectionist':
        return TitleVisualMeta(
          title: l10n.titlePerfectionist,
          requirement: l10n.titlePerfectionistReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'weekly_titan':
        return TitleVisualMeta(
          title: l10n.titleWeeklyTitan,
          requirement: l10n.titleWeeklyTitanReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'social_beacon':
        return TitleVisualMeta(
          title: l10n.titleSocialBeacon,
          requirement: l10n.titleSocialBeaconReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'diamond_elite':
        return TitleVisualMeta(
          title: l10n.titleDiamondElite,
          requirement: l10n.titleDiamondEliteReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'century_legend':
        return TitleVisualMeta(
          title: l10n.titleCenturyLegend,
          requirement: l10n.titleCenturyLegendReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'active_centurion':
        return TitleVisualMeta(
          title: l10n.titleActiveCenturion,
          requirement: l10n.titleActiveCenturionReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'perfect_sovereign':
        return TitleVisualMeta(
          title: l10n.titlePerfectSovereign,
          requirement: l10n.titlePerfectSovereignReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'xp_titan':
        return TitleVisualMeta(
          title: l10n.titleXpTitan,
          requirement: l10n.titleXpTitanReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'unbreakable':
        return TitleVisualMeta(
          title: l10n.titleUnbreakable,
          requirement: l10n.titleUnbreakableReq,
          svgPath: spec.svgPath,
          color: color,
        );
      case 'rookie':
      default:
        return TitleVisualMeta(
          title: l10n.titleRookie,
          requirement: l10n.titleRookieReq,
          svgPath: spec.svgPath,
          color: color,
        );
    }
  }

  static String frameLabel(BuildContext context, String frameId) {
    final l10n = S.of(context);
    switch (frameId) {
      case 'pastel_bunny':
        return l10n.frameVelvetBunny;
      case 'ignite_spark':
        return l10n.frameIgniteSpark;
      case 'emerald_aura':
        return l10n.frameEmeraldAura;
      case 'momentum_surge':
        return l10n.frameMomentumSurge;
      case 'solar_flare':
        return l10n.frameSolarFlare;
      case 'shield_of_resolve':
        return l10n.frameShieldOfResolve;
      case 'royal_cobalt':
        return l10n.frameRoyalCobalt;
      case 'routine_clockwork':
        return l10n.frameRoutineClockwork;
      case 'focus_prism':
        return l10n.frameFocusPrism;
      case 'cosmic_amethyst':
        return l10n.frameCosmicAmethyst;
      case 'mastery_seals':
        return l10n.frameMasterySeals;
      case 'willpower_blades':
        return l10n.frameWillpowerBlades;
      case 'mythic_prism':
        return l10n.frameMythicPrism;
      case 'apex_horizon':
        return l10n.frameApexHorizon;
      case 'legend_crest':
        return l10n.frameLegendCrest;
      case 'classic':
      default:
        return l10n.frameClassic;
    }
  }

  static String frameUnlockRequirementLabel(
    BuildContext context,
    AvatarFrameSpec frame,
  ) {
    final l10n = S.of(context);
    switch (frame.unlockSource) {
      case FrameUnlockSource.level:
        return l10n.profileFrameRequiredLevel(frame.requiredLevel);
      case FrameUnlockSource.badge:
        final badgeId = frame.requiredBadgeId ?? '';
        final badgeTitle = badgeMeta(context, badgeId).title;
        return l10n.profileFrameRequiredBadge(badgeTitle);
      case FrameUnlockSource.weeklyQuests:
        return l10n.profileFrameRequiredQuests(frame.requiredQuestsCount);
    }
  }

  static QuestVisualMeta questMeta(BuildContext context, String questId) {
    final l10n = S.of(context);
    switch (questId) {
      case 'weekly_active_5':
        return QuestVisualMeta(
          title: l10n.questWeeklyActiveTitle,
          description: l10n.questWeeklyActiveDesc,
        );
      case 'weekly_perfect_2':
        return QuestVisualMeta(
          title: l10n.questWeeklyPerfectTitle,
          description: l10n.questWeeklyPerfectDesc,
        );
      case 'weekly_perfect_4':
        return QuestVisualMeta(
          title: l10n.questWeeklyPerfect4Title,
          description: l10n.questWeeklyPerfect4Desc,
        );
      case 'weekly_flame_7':
        return QuestVisualMeta(
          title: l10n.questWeeklyFlameTitle,
          description: l10n.questWeeklyFlameDesc,
        );
      case 'weekly_xp_600':
        return QuestVisualMeta(
          title: l10n.questWeeklyXp600Title,
          description: l10n.questWeeklyXp600Desc,
        );
      case 'weekly_xp_350':
      default:
        return QuestVisualMeta(
          title: l10n.questWeeklyXpTitle,
          description: l10n.questWeeklyXpDesc,
        );
    }
  }

  static String formatCountdown(BuildContext context, Duration d) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final days = d.inDays;
    final hours = d.inHours % 24;
    final mins = d.inMinutes % 60;
    if (isAr) {
      return '$daysي $hoursس $minsد';
    }
    return '${days}d ${hours}h ${mins}m';
  }

  static String initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'H';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0].characters.first.toUpperCase();
    return '${parts[0].characters.first}${parts[1].characters.first}'
        .toUpperCase();
  }

  static LeagueVisualMeta leagueMeta(BuildContext context, LeagueTier tier) {
    final l10n = S.of(context);
    switch (tier) {
      case LeagueTier.bronze:
        return LeagueVisualMeta(
          title: l10n.leagueBronze,
          color: AppColors.leagueBronze,
          svgPath: 'assets/svg/badges/league_bronze.svg',
        );
      case LeagueTier.silver:
        return LeagueVisualMeta(
          title: l10n.leagueSilver,
          color: AppColors.leagueSilver,
          svgPath: 'assets/svg/badges/league_silver.svg',
        );
      case LeagueTier.gold:
        return LeagueVisualMeta(
          title: l10n.leagueGold,
          color: AppColors.leagueGold,
          svgPath: 'assets/svg/badges/league_gold.svg',
        );
      case LeagueTier.platinum:
        return LeagueVisualMeta(
          title: l10n.leaguePlatinum,
          color: AppColors.leaguePlatinum,
          svgPath: 'assets/svg/badges/league_platinum.svg',
        );
      case LeagueTier.diamond:
        return LeagueVisualMeta(
          title: l10n.leagueDiamond,
          color: AppColors.violetAccent,
          svgPath: 'assets/svg/badges/league_diamond.svg',
        );
    }
  }

  static Color rarityColor(BadgeRarity rarity) {
    switch (rarity) {
      case BadgeRarity.common:
        return AppColors.successDark;
      case BadgeRarity.rare:
        return AppColors.skyBlue;
      case BadgeRarity.epic:
        return AppColors.epicPurple;
      case BadgeRarity.legendary:
        return AppColors.warningDark;
    }
  }

  static String rarityLabel(BuildContext context, BadgeRarity rarity) {
    final l10n = S.of(context);
    switch (rarity) {
      case BadgeRarity.common:
        return l10n.rarityCommon;
      case BadgeRarity.rare:
        return l10n.rarityRare;
      case BadgeRarity.epic:
        return l10n.rarityEpic;
      case BadgeRarity.legendary:
        return l10n.rarityLegendary;
    }
  }

  static BadgeVisualMeta badgeMeta(BuildContext context, String badgeId) {
    final l10n = S.of(context);
    switch (badgeId) {
      case 'first_step':
        return BadgeVisualMeta(
          title: l10n.badgeFirstStepTitle,
          description: l10n.badgeFirstStepDesc,
          svgPath: 'assets/svg/badges/badge_first_step.svg',
        );
      case 'streak_3':
        return BadgeVisualMeta(
          title: l10n.badgeStreak3Title,
          description: l10n.badgeStreak3Desc,
          svgPath: 'assets/svg/badges/badge_streak_3.svg',
        );
      case 'streak_5':
        return BadgeVisualMeta(
          title: l10n.badgeStreak5Title,
          description: l10n.badgeStreak5Desc,
          svgPath: 'assets/svg/badges/streak_5.svg',
        );
      case 'streak_7':
        return BadgeVisualMeta(
          title: l10n.badgeStreak7Title,
          description: l10n.badgeStreak7Desc,
          svgPath: 'assets/svg/badges/badge_streak_7.svg',
        );
      case 'streak_14':
        return BadgeVisualMeta(
          title: l10n.badgeStreak14Title,
          description: l10n.badgeStreak14Desc,
          svgPath: 'assets/svg/badges/streak_14.svg',
        );
      case 'streak_30':
        return BadgeVisualMeta(
          title: l10n.badgeStreak30Title,
          description: l10n.badgeStreak30Desc,
          svgPath: 'assets/svg/badges/badge_streak_30.svg',
        );
      case 'streak_50':
        return BadgeVisualMeta(
          title: l10n.badgeStreak50Title,
          description: l10n.badgeStreak50Desc,
          svgPath: 'assets/svg/badges/streak_50.svg',
        );
      case 'streak_100':
        return BadgeVisualMeta(
          title: l10n.badgeStreak100Title,
          description: l10n.badgeStreak100Desc,
          svgPath: 'assets/svg/badges/badge_streak_100.svg',
        );
      case 'streak_365':
        return BadgeVisualMeta(
          title: l10n.badgeStreak365Title,
          description: l10n.badgeStreak365Desc,
          svgPath: 'assets/svg/badges/streak_365.svg',
        );
      case 'perfect_day':
        return BadgeVisualMeta(
          title: l10n.badgePerfectDayTitle,
          description: l10n.badgePerfectDayDesc,
          svgPath: 'assets/svg/badges/badge_perfect_day.svg',
        );
      case 'perfect_week':
        return BadgeVisualMeta(
          title: l10n.badgePerfectWeekTitle,
          description: l10n.badgePerfectWeekDesc,
          svgPath: 'assets/svg/badges/badge_perfect_week.svg',
        );
      case 'perfect_14':
        return BadgeVisualMeta(
          title: l10n.badgePerfect14Title,
          description: l10n.badgePerfect14Desc,
          svgPath: 'assets/svg/badges/badge_perfect_14.svg',
        );
      case 'perfect_30':
        return BadgeVisualMeta(
          title: l10n.badgePerfect30Title,
          description: l10n.badgePerfect30Desc,
          svgPath: 'assets/svg/badges/badge_perfect_30.svg',
        );
      case 'active_14':
        return BadgeVisualMeta(
          title: l10n.badgeActive14Title,
          description: l10n.badgeActive14Desc,
          svgPath: 'assets/svg/badges/badge_active_14.svg',
        );
      case 'active_30':
        return BadgeVisualMeta(
          title: l10n.badgeActive30Title,
          description: l10n.badgeActive30Desc,
          svgPath: 'assets/svg/badges/badge_active_30.svg',
        );
      case 'active_100':
        return BadgeVisualMeta(
          title: l10n.badgeActive100Title,
          description: l10n.badgeActive100Desc,
          svgPath: 'assets/svg/badges/badge_active_100.svg',
        );
      case 'weekly_champ':
        return BadgeVisualMeta(
          title: l10n.badgeWeeklyChampTitle,
          description: l10n.badgeWeeklyChampDesc,
          svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
        );
      case 'platinum_tier':
        return BadgeVisualMeta(
          title: l10n.badgePlatinumTierTitle,
          description: l10n.badgePlatinumTierDesc,
          svgPath: 'assets/svg/badges/badge_platinum_league.svg',
        );
      case 'diamond_tier':
        return BadgeVisualMeta(
          title: l10n.badgeDiamondTierTitle,
          description: l10n.badgeDiamondTierDesc,
          svgPath: 'assets/svg/badges/badge_diamond_league.svg',
        );
      case 'social_beacon':
        return BadgeVisualMeta(
          title: l10n.badgeSocialBeaconTitle,
          description: l10n.badgeSocialBeaconDesc,
          svgPath: 'assets/svg/badges/badge_social_beacon.svg',
        );
      case 'xp_master':
        return BadgeVisualMeta(
          title: l10n.badgeXpMasterTitle,
          description: l10n.badgeXpMasterDesc,
          svgPath: 'assets/svg/badges/badge_xp_master.svg',
        );
      case 'xp_titan':
        return BadgeVisualMeta(
          title: l10n.badgeXpTitanTitle,
          description: l10n.badgeXpTitanDesc,
          svgPath: 'assets/svg/badges/badge_xp_titan.svg',
        );
      case 'xp_immortal':
        return BadgeVisualMeta(
          title: l10n.badgeXpImmortalTitle,
          description: l10n.badgeXpImmortalDesc,
          svgPath: 'assets/svg/badges/badge_xp_immortal.svg',
        );
      default:
        return BadgeVisualMeta(
          title: badgeId,
          description: '',
          svgPath: 'assets/svg/badges/badge_xp_master.svg',
        );
    }
  }
}
