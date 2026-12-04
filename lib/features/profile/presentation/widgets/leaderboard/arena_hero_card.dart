import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/badge_entity.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../badges_section_card.dart';
import '../profile_ui_helpers.dart';

/// Contender spotlight card at the top of the Arena & Ranking page.
/// Displays the user's framed avatar, live rank + weekly delta, weekly XP,
/// and interactive showcase trophies (pinned + rarest unlocked badges).
class ArenaHeroCard extends StatelessWidget {
  final UserProfileEntity profile;
  final VoidCallback onShareTap;
  final VoidCallback onCustomizeTap;

  const ArenaHeroCard({
    super.key,
    required this.profile,
    required this.onShareTap,
    required this.onCustomizeTap,
  });

  List<BadgeEntity> _resolveShowcaseBadges() {
    final byId = {for (final b in profile.badges) b.id: b};
    final result = <BadgeEntity>[];
    final seen = <String>{};

    for (final id in profile.pinnedBadgeIds) {
      final badge = byId[id];
      if (badge != null && badge.isUnlocked && seen.add(id)) {
        result.add(badge);
      }
    }

    final remainingUnlocked =
        profile.badges
            .where((b) => b.isUnlocked && !seen.contains(b.id))
            .toList()
          ..sort((a, b) => b.rarity.index.compareTo(a.rarity.index));

    for (final badge in remainingUnlocked) {
      if (result.length >= 4) break;
      result.add(badge);
    }

    return result;
  }

  BadgeEntity? _closestLockedBadge() {
    final locked = profile.badges.where((b) => !b.isUnlocked).toList();
    if (locked.isEmpty) return null;
    locked.sort((a, b) => b.progress.compareTo(a.progress));
    return locked.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final appColors = context.appColors;
    final l10n = S.of(context);

    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final titleMeta = ProfileUiHelpers.titleMeta(
      context,
      profile.equippedTitleId,
    );
    final unlockedBadgesCount = profile.badges
        .where((b) => b.isUnlocked)
        .length;
    final unlockedFramesCount = ProfileCustomization.avatarFrames
        .where((f) => ProfileCustomization.isFrameUnlockedForProfile(f.id, profile))
        .length;

    final int? rankDelta =
        (profile.lastWeekRank != null &&
            profile.weeklyRank != null &&
            profile.lastWeekRank! > profile.weeklyRank!)
        ? profile.lastWeekRank! - profile.weeklyRank!
        : null;

    final showcaseBadges = _resolveShowcaseBadges();
    final fallbackTargetBadge = showcaseBadges.isEmpty
        ? _closestLockedBadge()
        : null;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          leagueMeta.color.withValues(
                            alpha: isDark ? 0.30 : 0.20,
                          ),
                          AppColors.transparent,
                        ],
                      ),
                    ),
                  ),
                  FramedProfileAvatar(
                    displayName: profile.displayName,
                    photoUrl: profile.photoUrl,
                    level: profile.level,
                    equippedFrameId: profile.equippedFrameId,
                    profile: profile,
                    league: profile.league,
                    size: 62,
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            profile.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: onShareTap.throttle(),
                          tooltip: l10n.profileShareCardTooltip,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(
                            Icons.share_rounded,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                        ),
                        IconButton(
                          onPressed: onCustomizeTap.throttle(),
                          tooltip: l10n.profileCustomizeTitle,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(
                            Icons.tune_rounded,
                            size: 18,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        SvgNeuPill(
                          label: titleMeta.title,
                          svgPath: titleMeta.svgPath,
                          color: titleMeta.color,
                        ),
                        SvgNeuPill(
                          label: leagueMeta.title,
                          svgPath: leagueMeta.svgPath,
                          color: leagueMeta.color,
                        ),
                        if (rankDelta != null)
                          NeuChip(
                            label: l10n.arenaRankDeltaUp(rankDelta),
                            icon: Icons.trending_up_rounded,
                            color: appColors.success,
                          ),
                        if (profile.cheerCount > 0)
                          NeuChip(
                            label: l10n.cheersCountLabel(profile.cheerCount),
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.streakFlame,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3 Competitive Status Wells
          Row(
            children: [
              Expanded(
                child: _ArenaStatWell(
                  svgPath: ProfileUiHelpers.trophySvg,
                  accentColor: leagueMeta.color,
                  label: l10n.arenaWeeklyRankLabel,
                  value: profile.weeklyRank != null
                      ? '#${profile.weeklyRank}'
                      : '-',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ArenaStatWell(
                  svgPath: ProfileUiHelpers.lightningSvg,
                  accentColor: colorScheme.primary,
                  label: l10n.profileWeeklyXp,
                  value: '${profile.weeklyXp}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ArenaStatWell(
                  svgPath: 'assets/svg/badges/badge_xp_master.svg',
                  accentColor: appColors.warning,
                  label: l10n.profileBadges,
                  value: '$unlockedBadgesCount/${profile.badges.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Arena Trophies Showcase Shelf
          NeuSurface(
            depth: NeuDepth.inset,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            borderRadius: AppRadius.wellRadius,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.workspace_premium_rounded,
                      size: 16,
                      color: appColors.warning,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.arenaMyTrophiesTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    NeuChip(
                      label: l10n.arenaFramesCount(
                        unlockedFramesCount,
                        ProfileCustomization.avatarFrames.length,
                      ),
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    TextButton(
                      onPressed: () => BadgesSectionCard.showAllSheet(
                        context,
                        profile.badges,
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        l10n.streakViewAll,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (showcaseBadges.isNotEmpty)
                  Row(
                    children: showcaseBadges.map((badge) {
                      final meta = ProfileUiHelpers.badgeMeta(
                        context,
                        badge.id,
                      );
                      final rarityColor = ProfileUiHelpers.rarityColor(
                        badge.rarity,
                      );
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => BadgesSectionCard.showBadgeDetails(
                            context,
                            badge,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgBadgeEmblem(
                                svgPath: meta.svgPath,
                                accentColor: rarityColor,
                                size: 42,
                                isUnlocked: true,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                meta.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  )
                else if (fallbackTargetBadge != null)
                  _LockedTrophyTeaser(badge: fallbackTargetBadge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArenaStatWell extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final String label;
  final String value;

  const _ArenaStatWell({
    required this.svgPath,
    required this.accentColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return NeuSurface(
      depth: NeuDepth.inset,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(svgPath, width: 16, height: 16),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LockedTrophyTeaser extends StatelessWidget {
  final BadgeEntity badge;

  const _LockedTrophyTeaser({required this.badge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => BadgesSectionCard.showBadgeDetails(context, badge),
      child: Row(
        children: [
          SvgBadgeEmblem(
            svgPath: meta.svgPath,
            accentColor: rarityColor,
            size: 40,
            isUnlocked: false,
            progress: badge.progress,
            showProgressRing: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${badge.currentValue}/${badge.targetValue}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: rarityColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
