import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/league_tier.dart';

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

abstract final class ProfileUiHelpers {
  static const String lockSvg = 'assets/svg/badges/badge_lock.svg';
  static const String flameSvg = 'assets/svg/badges/streak_flame.svg';
  static const String mysterySvg = 'assets/svg/badges/streak_mystery.svg';
  static const String trophySvg = 'assets/svg/trophy.svg';
  static const String lightningSvg = 'assets/svg/lightning.svg';

  static LeagueVisualMeta leagueMeta(BuildContext context, LeagueTier tier) {
    final l10n = S.of(context);
    switch (tier) {
      case LeagueTier.bronze:
        return LeagueVisualMeta(
          title: l10n.leagueBronze,
          color: const Color(0xFFCD7F32),
          svgPath: 'assets/svg/badges/league_bronze.svg',
        );
      case LeagueTier.silver:
        return LeagueVisualMeta(
          title: l10n.leagueSilver,
          color: const Color(0xFF94A3B8),
          svgPath: 'assets/svg/badges/league_silver.svg',
        );
      case LeagueTier.gold:
        return LeagueVisualMeta(
          title: l10n.leagueGold,
          color: const Color(0xFFF59E0B),
          svgPath: 'assets/svg/badges/league_gold.svg',
        );
      case LeagueTier.platinum:
        return LeagueVisualMeta(
          title: l10n.leaguePlatinum,
          color: const Color(0xFF06B6D4),
          svgPath: 'assets/svg/badges/league_platinum.svg',
        );
      case LeagueTier.diamond:
        return LeagueVisualMeta(
          title: l10n.leagueDiamond,
          color: const Color(0xFF8B5CF6),
          svgPath: 'assets/svg/badges/league_diamond.svg',
        );
    }
  }

  static Color rarityColor(BadgeRarity rarity) {
    switch (rarity) {
      case BadgeRarity.common:
        return const Color(0xFF10B981);
      case BadgeRarity.rare:
        return const Color(0xFF3B82F6);
      case BadgeRarity.epic:
        return const Color(0xFFA855F7);
      case BadgeRarity.legendary:
        return const Color(0xFFF59E0B);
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
      case 'active_14':
        return BadgeVisualMeta(
          title: l10n.badgeActive14Title,
          description: l10n.badgeActive14Desc,
          svgPath: 'assets/svg/badges/badge_active_14.svg',
        );
      case 'weekly_champ':
        return BadgeVisualMeta(
          title: l10n.badgeWeeklyChampTitle,
          description: l10n.badgeWeeklyChampDesc,
          svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
        );
      case 'xp_master':
        return BadgeVisualMeta(
          title: l10n.badgeXpMasterTitle,
          description: l10n.badgeXpMasterDesc,
          svgPath: 'assets/svg/badges/badge_xp_master.svg',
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

/// Multi-layered Neumorphic SVG medallion with rarity aura and locked/unlocked states.
class SvgBadgeEmblem extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final double size;
  final bool isUnlocked;
  final double progress;
  final bool showProgressRing;

  const SvgBadgeEmblem({
    super.key,
    required this.svgPath,
    required this.accentColor,
    this.size = 56,
    this.isUnlocked = true,
    this.progress = 1.0,
    this.showProgressRing = false,
  });

  static const ColorFilter _grayscaleFilter = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 0.45, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer metallic/recessed medallion frame
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isUnlocked
                  ? RadialGradient(
                      colors: [
                        accentColor.withValues(alpha: isDark ? 0.28 : 0.18),
                        ThemeUtils.surfaceGradientEnd(theme.cardColor, isDark),
                      ],
                    )
                  : null,
              color: isUnlocked
                  ? null
                  : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
              border: Border.all(
                color: isUnlocked
                    ? accentColor.withValues(alpha: isDark ? 0.70 : 0.55)
                    : ThemeUtils.subtleBorderColor(isDark),
                width: isUnlocked ? 1.8 : 1.0,
              ),
              boxShadow: isUnlocked
                  ? AppShadows.bloom(
                      color: accentColor,
                      isDark: isDark,
                      blur: 10,
                      spread: 0.5,
                    )
                  : AppShadows.wellDual(isDark: isDark),
            ),
          ),

          // Progress ring for locked badges
          if (showProgressRing && !isUnlocked)
            SizedBox(
              width: size - 3,
              height: size - 3,
              child: CircularProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                strokeWidth: 2.4,
                backgroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.08,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(
                  accentColor.withValues(alpha: 0.65),
                ),
              ),
            ),

          // Multi-color vector SVG emblem (desaturated when locked)
          ClipOval(
            child: ColorFiltered(
              colorFilter: isUnlocked
                  ? const ColorFilter.mode(
                      Colors.transparent,
                      BlendMode.dst,
                    )
                  : _grayscaleFilter,
              child: SvgPicture.asset(
                svgPath,
                width: size * 0.72,
                height: size * 0.72,
              ),
            ),
          ),

          // Corner lock emblem when locked
          if (!isUnlocked)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                width: size * 0.34,
                height: size * 0.34,
                padding: EdgeInsets.all(size * 0.06),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.cardColor,
                  border: Border.all(
                    color: ThemeUtils.subtleBorderColor(isDark),
                    width: 1,
                  ),
                  boxShadow: AppShadows.dotIndicator(isDark: isDark),
                ),
                child: SvgPicture.asset(
                  ProfileUiHelpers.lockSvg,
                  colorFilter: ColorFilter.mode(
                    theme.colorScheme.onSurfaceVariant,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tactile Neumorphic pill displaying a full-color multi-gradient SVG without
/// flattening its colors, matching [NeuChip] surface styling.
class SvgNeuPill extends StatelessWidget {
  final String label;
  final String svgPath;
  final Color color;
  final double fontSize;
  final double iconSize;

  const SvgNeuPill({
    super.key,
    required this.label,
    required this.svgPath,
    required this.color,
    this.fontSize = 11,
    this.iconSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    return NeuSurface(
      depth: NeuDepth.inset,
      borderRadius: AppRadius.pillRadius,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            svgPath,
            width: iconSize,
            height: iconSize,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable Neumorphic section header with a full-color SVG emblem orb.
class SvgSectionHeader extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final String title;
  final Widget? trailing;

  const SvgSectionHeader({
    super.key,
    required this.svgPath,
    required this.accentColor,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: ThemeUtils.softGradient(
                baseColor: theme.cardColor,
                isDark: isDark,
              ),
              border: Border.all(
                color: accentColor.withValues(alpha: isDark ? 0.45 : 0.35),
                width: 1.2,
              ),
              boxShadow: AppShadows.dotIndicator(isDark: isDark),
            ),
            child: SvgPicture.asset(svgPath),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Reddit-inspired Streak Medallion:
/// - Unlocked: thick golden-amber rim framing vivid cosmic SVG artwork.
/// - Next target: mysterious carved dark silhouette teasing the reward.
/// - Distant locked: shrouded cosmic mystery orb (`???`).
class RedditStreakMedallion extends StatelessWidget {
  final String svgPath;
  final double size;
  final bool isUnlocked;
  final bool isNextTarget;

  const RedditStreakMedallion({
    super.key,
    required this.svgPath,
    this.size = 96,
    required this.isUnlocked,
    this.isNextTarget = false,
  });

  // Converts any colorful SVG into a dark engraved mystery silhouette.
  static const ColorFilter _silhouetteFilter = ColorFilter.matrix(<double>[
    0.08, 0.08, 0.08, 0, 28,
    0.08, 0.08, 0.08, 0, 32,
    0.08, 0.08, 0.08, 0, 38,
    0, 0, 0, 0.85, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const Color goldBright = Color(0xFFFACC15);
    const Color goldDeep = Color(0xFFF59E0B);

    if (isUnlocked) {
      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.055),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [goldBright, goldDeep, Color(0xFFD97706)],
          ),
          boxShadow: [
            ...AppShadows.bloom(
              color: goldDeep,
              isDark: isDark,
              blur: 14,
              spread: 0.6,
            ),
            ...AppShadows.softCard(isDark: isDark),
          ],
        ),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF0F172A),
          ),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            svgPath,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // Mystery silhouette (Next target or future secret milestone)
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.05),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF23272F) : const Color(0xFFD5DCE6),
        border: Border.all(
          color: isNextTarget
              ? const Color(0xFFFF6D00).withValues(alpha: 0.45)
              : ThemeUtils.subtleBorderColor(isDark),
          width: isNextTarget ? 1.6 : 1.1,
        ),
        boxShadow: AppShadows.wellDual(isDark: isDark),
      ),
      child: ClipOval(
        child: isNextTarget
            ? ColorFiltered(
                colorFilter: _silhouetteFilter,
                child: SvgPicture.asset(
                  svgPath,
                  fit: BoxFit.cover,
                ),
              )
            : SvgPicture.asset(
                ProfileUiHelpers.mysterySvg,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}
