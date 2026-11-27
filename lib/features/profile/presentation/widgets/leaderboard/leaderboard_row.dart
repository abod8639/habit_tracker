import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/leaderboard_entry_entity.dart';
import '../profile_ui_helpers.dart';

/// Single participant row inside the leaderboard list.
class LeaderboardRow extends StatelessWidget {
  final LeaderboardEntryEntity entry;
  final bool showWeeklyScore;
  final int leaderScore;
  final bool inPromotionZone;
  final bool isRival;
  final VoidCallback? onTap;

  const LeaderboardRow({
    super.key,
    required this.entry,
    required this.showWeeklyScore,
    required this.leaderScore,
    this.inPromotionZone = false,
    this.isRival = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, entry.league);

    final int score = showWeeklyScore ? entry.weeklyXp : entry.totalXp;
    final Color? medalColor = switch (entry.rank) {
      1 => AppColors.medalGold,
      2 => AppColors.medalSilver,
      3 => AppColors.medalBronze,
      _ => null,
    };
    final String? medalSvg = switch (entry.rank) {
      1 => 'assets/svg/badges/league_gold.svg',
      2 => 'assets/svg/badges/league_silver.svg',
      3 => 'assets/svg/badges/league_bronze.svg',
      _ => null,
    };

    final Color highlightColor = entry.isCurrentUser
        ? colorScheme.primary
        : (medalColor ?? leagueMeta.color);

    final double competitionProgress = leaderScore > 0
        ? (score / leaderScore).clamp(0.0, 1.0)
        : entry.levelProgress;
    final int levelPct = (entry.levelProgress * 100).round();
    final int scorePct = (competitionProgress * 100).round();

    final Color promoEmerald = context.appColors.success;

    return InkWell(
      onTap: onTap?.throttle(),
      borderRadius: AppRadius.wellRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: entry.isCurrentUser
              ? Color.alphaBlend(
                  colorScheme.primary.withValues(alpha: isDark ? 0.16 : 0.09),
                  theme.cardColor,
                )
              : inPromotionZone
              ? Color.alphaBlend(
                  promoEmerald.withValues(alpha: isDark ? 0.08 : 0.05),
                  ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
                )
              : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
          borderRadius: AppRadius.wellRadius,
          border: Border.all(
            color: entry.isCurrentUser
                ? colorScheme.primary.withValues(alpha: 0.45)
                : inPromotionZone
                ? promoEmerald.withValues(alpha: 0.35)
                : ThemeUtils.subtleBorderColor(isDark),
            width: entry.isCurrentUser ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  padding: medalSvg != null ? const EdgeInsets.all(4) : null,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: medalColor != null
                        ? medalColor.withValues(alpha: 0.16)
                        : colorScheme.onSurface.withValues(alpha: 0.06),
                  ),
                  child: medalSvg != null
                      ? SvgPicture.asset(medalSvg)
                      : Text(
                          '${entry.rank}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: highlightColor,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                FramedProfileAvatar(
                  displayName: entry.displayName,
                  photoUrl: entry.photoUrl,
                  level: entry.level,
                  equippedFrameId: entry.equippedFrameId,
                  league: entry.league,
                  size: 34,
                  showLeagueCrest: false,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              entry.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: entry.isCurrentUser
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          if (entry.isPrivate &&
                              !entry.isCurrentUser &&
                              !isRival) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.lock_rounded,
                              size: 13,
                              color: colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ],
                          if (entry.isCurrentUser) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: AppRadius.badgeRadius,
                              ),
                              child: Text(
                                l10n.profileYouLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9.5,
                                ),
                              ),
                            ),
                          ] else if (inPromotionZone) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: promoEmerald.withValues(alpha: 0.15),
                                borderRadius: AppRadius.badgeRadius,
                              ),
                              child: Text(
                                l10n.leaderboardTopThreeBadge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: promoEmerald,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.leaderboardLevelProgress(
                                entry.level,
                                levelPct,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SvgPicture.asset(
                            ProfileUiHelpers.flameSvg,
                            width: 13,
                            height: 13,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${entry.currentStreak}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                SvgNeuPill(
                  label: '$score XP',
                  svgPath: leagueMeta.svgPath,
                  color: leagueMeta.color,
                  iconSize: 14,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: NeumorphicProgressBar(
                    value: competitionProgress,
                    height: 6,
                    accentColor: highlightColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  leaderScore > 0
                      ? l10n.leaderboardScoreProgress(scorePct)
                      : '$levelPct%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: highlightColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
