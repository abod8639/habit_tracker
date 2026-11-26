import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_customization.dart';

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
    switch (spec.id) {
      case 'habit_builder':
        return TitleVisualMeta(
          title: l10n.titleHabitBuilder,
          requirement: l10n.titleHabitBuilderReq,
          svgPath: spec.svgPath,
          color: spec.color,
        );
      case 'streak_warrior':
        return TitleVisualMeta(
          title: l10n.titleStreakWarrior,
          requirement: l10n.titleStreakWarriorReq,
          svgPath: spec.svgPath,
          color: spec.color,
        );
      case 'perfectionist':
        return TitleVisualMeta(
          title: l10n.titlePerfectionist,
          requirement: l10n.titlePerfectionistReq,
          svgPath: spec.svgPath,
          color: spec.color,
        );
      case 'weekly_titan':
        return TitleVisualMeta(
          title: l10n.titleWeeklyTitan,
          requirement: l10n.titleWeeklyTitanReq,
          svgPath: spec.svgPath,
          color: spec.color,
        );
      case 'diamond_elite':
        return TitleVisualMeta(
          title: l10n.titleDiamondElite,
          requirement: l10n.titleDiamondEliteReq,
          svgPath: spec.svgPath,
          color: spec.color,
        );
      case 'century_legend':
        return TitleVisualMeta(
          title: l10n.titleCenturyLegend,
          requirement: l10n.titleCenturyLegendReq,
          svgPath: spec.svgPath,
          color: spec.color,
        );
      case 'rookie':
      default:
        return TitleVisualMeta(
          title: l10n.titleRookie,
          requirement: l10n.titleRookieReq,
          svgPath: spec.svgPath,
          color: spec.color,
        );
    }
  }

  static String frameLabel(BuildContext context, String frameId) {
    final l10n = S.of(context);
    switch (frameId) {
      case 'emerald_aura':
        return l10n.frameEmeraldAura;
      case 'solar_flare':
        return l10n.frameSolarFlare;
      case 'royal_cobalt':
        return l10n.frameRoyalCobalt;
      case 'cosmic_amethyst':
        return l10n.frameCosmicAmethyst;
      case 'mythic_prism':
        return l10n.frameMythicPrism;
      case 'classic':
      default:
        return l10n.frameClassic;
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
      case 'weekly_flame_7':
        return QuestVisualMeta(
          title: l10n.questWeeklyFlameTitle,
          description: l10n.questWeeklyFlameDesc,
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
                      blur: 6,
                      spread: 0.9,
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
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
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
            if (trailing != null) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.48,
                ),
                child: trailing!,
              ),
            ],
          ],
        ),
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
              blur: 8,
              spread: 0.9,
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

/// Avatar wrapped in a level-unlocked gradient frame + optional league crest badge.
class FramedProfileAvatar extends StatelessWidget {
  final String displayName;
  final String? photoUrl;
  final int level;
  final String? equippedFrameId;
  final LeagueTier league;
  final double size;
  final bool showLeagueCrest;

  const FramedProfileAvatar({
    super.key,
    required this.displayName,
    this.photoUrl,
    required this.level,
    this.equippedFrameId,
    required this.league,
    this.size = 78,
    this.showLeagueCrest = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, league);
    final frame = ProfileCustomization.resolveFrame(equippedFrameId, level);
    final List<Color> ringColors = frame.id == 'classic'
        ? [leagueMeta.color, leagueMeta.color.withValues(alpha: 0.45)]
        : frame.gradientColors;
    final Color glow = frame.id == 'classic' ? leagueMeta.color : frame.glowColor;
    final double padding = (size * 0.045).clamp(2.0, 4.5);
    final double innerDiameter = size - padding * 2;
    final cleanPhotoUrl = photoUrl?.trim();
    final hasPhoto = cleanPhotoUrl != null && cleanPhotoUrl.isNotEmpty;

    Widget buildInitialsFallback() {
      return Center(
        child: Text(
          ProfileUiHelpers.initialsFor(displayName),
          style:
              (size >= 60
                      ? theme.textTheme.titleLarge
                      : theme.textTheme.labelLarge)
                  ?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: glow,
                  ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: ringColors,
              ),
              boxShadow: AppShadows.bloom(
                color: glow,
                isDark: isDark,
                blur: size >= 60 ? 10 : 5,
                spread: 0.25,
              ),
            ),
            child: Container(
              width: innerDiameter,
              height: innerDiameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ThemeUtils.debossedSurfaceColor(
                  theme.cardColor,
                  isDark,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: hasPhoto
                  ? CachedNetworkImage(
                      imageUrl: cleanPhotoUrl,
                      fit: BoxFit.cover,
                      width: innerDiameter,
                      height: innerDiameter,
                      placeholder: (_, _) => buildInitialsFallback(),
                      errorWidget: (_, _, _) => buildInitialsFallback(),
                    )
                  : buildInitialsFallback(),
            ),
          ),
          if (showLeagueCrest)
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: size * 0.36,
                height: size * 0.36,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.cardColor,
                  border: Border.all(
                    color: leagueMeta.color.withValues(alpha: 0.7),
                    width: 1.4,
                  ),
                  boxShadow: AppShadows.dotIndicator(isDark: isDark),
                ),
                child: SvgPicture.asset(leagueMeta.svgPath),
              ),
            ),
        ],
      ),
    );
  }
}
