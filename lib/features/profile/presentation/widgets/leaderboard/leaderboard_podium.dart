import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/leaderboard_entry_entity.dart';
import '../profile_ui_helpers.dart';

/// Displays the top 3 podium cards (#2 left, #1 center, #3 right in LTR).
class LeaderboardPodium extends StatelessWidget {
  final List<LeaderboardEntryEntity> topEntries;
  final bool showWeeklyScore;
  final int leaderScore;
  final Set<String> rivalUids;
  final ValueChanged<LeaderboardEntryEntity> onEntryTap;

  const LeaderboardPodium({
    super.key,
    required this.topEntries,
    required this.showWeeklyScore,
    required this.leaderScore,
    this.rivalUids = const {},
    required this.onEntryTap,
  });

  @override
  Widget build(BuildContext context) {
    final first = topEntries[0];
    final second = topEntries.length > 1 ? topEntries[1] : null;
    final third = topEntries.length > 2 ? topEntries[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (second != null)
          Expanded(
            child: _PodiumCard(
              entry: second,
              showWeeklyScore: showWeeklyScore,
              leaderScore: leaderScore,
              medalColor: AppColors.medalSilver,
              medalSvgPath: 'assets/svg/badges/league_silver.svg',
              isWinner: false,
              isRival: rivalUids.contains(second.uid),
              onTap: (() => onEntryTap(second)).throttle(),
            ),
          ),
        if (second != null) const SizedBox(width: 8),
        Expanded(
          child: _PodiumCard(
            entry: first,
            showWeeklyScore: showWeeklyScore,
            leaderScore: leaderScore,
            medalColor: AppColors.medalGold,
            medalSvgPath: 'assets/svg/badges/badge_weekly_champ.svg',
            isWinner: true,
            isRival: rivalUids.contains(first.uid),
            onTap: (() => onEntryTap(first)).throttle(),
          ),
        ),
        if (third != null) const SizedBox(width: 8),
        if (third != null)
          Expanded(
            child: _PodiumCard(
              entry: third,
              showWeeklyScore: showWeeklyScore,
              leaderScore: leaderScore,
              medalColor: AppColors.medalBronze,
              medalSvgPath: 'assets/svg/badges/league_bronze.svg',
              isWinner: false,
              isRival: rivalUids.contains(third.uid),
              onTap: (() => onEntryTap(third)).throttle(),
            ),
          ),
      ],
    );
  }
}

class _PodiumCard extends StatelessWidget {
  final LeaderboardEntryEntity entry;
  final bool showWeeklyScore;
  final int leaderScore;
  final Color medalColor;
  final String medalSvgPath;
  final bool isWinner;
  final bool isRival;
  final VoidCallback onTap;

  const _PodiumCard({
    required this.entry,
    required this.showWeeklyScore,
    required this.leaderScore,
    required this.medalColor,
    required this.medalSvgPath,
    required this.isWinner,
    this.isRival = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final int score = showWeeklyScore ? entry.weeklyXp : entry.totalXp;
    final double progress = leaderScore > 0
        ? (score / leaderScore).clamp(0.0, 1.0)
        : entry.levelProgress;

    return NeuSurface(
      depth: NeuDepth.raised,
      onTap: onTap,
      highlighted: isWinner,
      accentColor: medalColor,
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: isWinner ? 14 : 10,
      ),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                medalSvgPath,
                width: isWinner ? 24 : 20,
                height: isWinner ? 24 : 20,
              ),
              const SizedBox(width: 4),
              Text(
                '#${entry.rank}',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: medalColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FramedProfileAvatar(
            displayName: entry.displayName,
            photoUrl: entry.photoUrl,
            level: entry.level,
            equippedFrameId: entry.equippedFrameId,
            league: entry.league,
            size: isWinner ? 48 : 40,
            showLeagueCrest: false,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  entry.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (entry.isPrivate && !entry.isCurrentUser && !isRival) ...[
                const SizedBox(width: 3),
                Icon(
                  Icons.lock_rounded,
                  size: 11,
                  color: medalColor.withValues(alpha: 0.8),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$score XP',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: medalColor,
            ),
          ),
          const SizedBox(height: 6),
          NeumorphicProgressBar(
            value: progress,
            height: 5,
            accentColor: medalColor,
          ),
        ],
      ),
    );
  }
}
