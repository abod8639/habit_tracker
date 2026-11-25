import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import 'profile_ui_helpers.dart';

class LeaderboardSectionCard extends StatelessWidget {
  final List<LeaderboardEntryEntity> entries;
  final LeaderboardEntryEntity? currentUserOutsideTopTen;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final bool isGuest;
  final bool isCloudSynced;
  final VoidCallback? onSignInTap;

  const LeaderboardSectionCard({
    super.key,
    required this.entries,
    this.currentUserOutsideTopTen,
    required this.selectedTab,
    required this.onTabChanged,
    required this.isGuest,
    required this.isCloudSynced,
    this.onSignInTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final bool showWeekly = selectedTab == 0;

    final List<LeaderboardEntryEntity> sortedTopTen =
        entries.take(10).toList();
    final int leaderScore = sortedTopTen.isEmpty
        ? 0
        : (showWeekly
              ? sortedTopTen.first.weeklyXp
              : sortedTopTen.first.totalXp);

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
            accentColor: const Color(0xFFF59E0B),
            title: l10n.leaderboardTopTenTitle,
            trailing: Wrap(
              spacing: 6,
              children: [
                NeuChip(
                  label: l10n.leaderboardTopTenBadge,
                  color: const Color(0xFFF59E0B),
                ),
                NeuChip(
                  label: isCloudSynced
                      ? l10n.profileCloudSynced
                      : l10n.profileLocalOnly,
                  icon: isCloudSynced
                      ? Icons.cloud_done_rounded
                      : Icons.offline_bolt_rounded,
                  color: isCloudSynced
                      ? const Color(0xFF10B981)
                      : colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),

          if (isGuest) ...[
            NeuSurface(
              depth: NeuDepth.inset,
              padding: const EdgeInsets.all(14),
              borderRadius: AppRadius.wellRadius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/svg/badges/league_gold.svg',
                        width: 22,
                        height: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.profileGuestBannerTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.profileGuestBannerDesc,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (onSignInTap != null) ...[
                    const SizedBox(height: 12),
                    NeumorphicButton(
                      text: l10n.loginToAccount,
                      height: 42,
                      onPressed: onSignInTap,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          NeumorphicPillToggle(
            options: [l10n.profileTabWeekly, l10n.profileTabAllTime],
            selectedIndex: selectedTab,
            onSelect: onTabChanged,
            isExpanded: true,
            height: 38,
          ),
          const SizedBox(height: 16),

          if (sortedTopTen.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  l10n.profileLeaderboardEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else ...[
            if (sortedTopTen.length >= 2) ...[
              _TopThreePodium(
                topEntries: sortedTopTen.take(3).toList(),
                showWeeklyScore: showWeekly,
                leaderScore: leaderScore,
                onEntryTap: (entry) => _showCompetitorPreview(context, entry),
              ),
              const SizedBox(height: 16),
            ],
            Column(
              children: sortedTopTen
                  .map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _LeaderboardRow(
                        entry: entry,
                        showWeeklyScore: showWeekly,
                        leaderScore: leaderScore,
                        onTap: () => _showCompetitorPreview(context, entry),
                      ),
                    ),
                  )
                  .toList(),
            ),
            if (currentUserOutsideTopTen != null) ...[
              const SizedBox(height: 6),
              Divider(
                color: ThemeUtils.subtleBorderColor(
                  theme.brightness == Brightness.dark,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.leaderboardYourPosition,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              _LeaderboardRow(
                entry: currentUserOutsideTopTen!,
                showWeeklyScore: showWeekly,
                leaderScore: leaderScore,
                onTap: () =>
                    _showCompetitorPreview(context, currentUserOutsideTopTen!),
              ),
            ],
          ],
        ],
      ),
    );
  }

  void _showCompetitorPreview(
    BuildContext context,
    LeaderboardEntryEntity entry,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, entry.league);
    final levelData = entry.levelBreakdown;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: AppRadius.dialogRadius,
            gradient: ThemeUtils.softGradient(
              baseColor: theme.cardColor,
              isDark: isDark,
            ),
            border: Border.all(
              color: leagueMeta.color.withValues(alpha: isDark ? 0.45 : 0.35),
              width: 1.4,
            ),
            boxShadow: AppShadows.softCard(isDark: isDark),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 78,
                height: 78,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            leagueMeta.color,
                            leagueMeta.color.withValues(alpha: 0.45),
                          ],
                        ),
                        boxShadow: AppShadows.bloom(
                          color: leagueMeta.color,
                          isDark: isDark,
                          blur: 10,
                          spread: 0.3,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 34,
                        backgroundColor: ThemeUtils.debossedSurfaceColor(
                          theme.cardColor,
                          isDark,
                        ),
                        backgroundImage: entry.photoUrl != null
                            ? CachedNetworkImageProvider(entry.photoUrl!)
                            : null,
                        child: entry.photoUrl == null
                            ? Text(
                                entry.displayName.trim().isEmpty
                                    ? 'H'
                                    : entry.displayName
                                          .trim()
                                          .characters
                                          .first
                                          .toUpperCase(),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: leagueMeta.color,
                                ),
                              )
                            : null,
                      ),
                    ),
                    PositionedDirectional(
                      end: -2,
                      bottom: -2,
                      child: Container(
                        width: 28,
                        height: 28,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.cardColor,
                          border: Border.all(
                            color: leagueMeta.color.withValues(alpha: 0.7),
                            width: 1.2,
                          ),
                        ),
                        child: SvgPicture.asset(leagueMeta.svgPath),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                entry.displayName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  NeuChip(
                    label: '#${entry.rank}',
                    color: colorScheme.primary,
                  ),
                  SvgNeuPill(
                    label: l10n.profileLevelLabel(entry.level),
                    svgPath: 'assets/svg/badges/badge_xp_master.svg',
                    color: colorScheme.primary,
                  ),
                  SvgNeuPill(
                    label: leagueMeta.title,
                    svgPath: leagueMeta.svgPath,
                    color: leagueMeta.color,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.profileLevelLabel(entry.level),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    l10n.profileXpProgress(
                      levelData.xpIntoLevel,
                      levelData.xpForNext,
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: leagueMeta.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              NeumorphicProgressBar(
                value: entry.levelProgress,
                height: 7,
                accentColor: leagueMeta.color,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _PreviewStatTile(
                      label: l10n.profileWeeklyXp,
                      value: '${entry.weeklyXp}',
                      svgPath: ProfileUiHelpers.lightningSvg,
                      monochrome: true,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PreviewStatTile(
                      label: l10n.profileTotalXp,
                      value: '${entry.totalXp}',
                      svgPath: 'assets/svg/badges/badge_xp_master.svg',
                      color: const Color(0xFFF59E0B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _PreviewStatTile(
                      label: l10n.profileCurrentStreak,
                      value: l10n.streakDay(entry.currentStreak),
                      svgPath: ProfileUiHelpers.flameSvg,
                      color: const Color(0xFFFF9800),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PreviewStatTile(
                      label: l10n.profileBadges,
                      value: '${entry.unlockedBadgesCount}',
                      svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
                      color: const Color(0xFFA855F7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  MaterialLocalizations.of(dialogContext).closeButtonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopThreePodium extends StatelessWidget {
  final List<LeaderboardEntryEntity> topEntries;
  final bool showWeeklyScore;
  final int leaderScore;
  final ValueChanged<LeaderboardEntryEntity> onEntryTap;

  const _TopThreePodium({
    required this.topEntries,
    required this.showWeeklyScore,
    required this.leaderScore,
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
              medalColor: const Color(0xFF94A3B8),
              medalSvgPath: 'assets/svg/badges/league_silver.svg',
              isWinner: false,
              onTap: () => onEntryTap(second),
            ),
          ),
        if (second != null) const SizedBox(width: 8),
        Expanded(
          child: _PodiumCard(
            entry: first,
            showWeeklyScore: showWeeklyScore,
            leaderScore: leaderScore,
            medalColor: const Color(0xFFF59E0B),
            medalSvgPath: 'assets/svg/badges/badge_weekly_champ.svg',
            isWinner: true,
            onTap: () => onEntryTap(first),
          ),
        ),
        if (third != null) const SizedBox(width: 8),
        if (third != null)
          Expanded(
            child: _PodiumCard(
              entry: third,
              showWeeklyScore: showWeeklyScore,
              leaderScore: leaderScore,
              medalColor: const Color(0xFFCD7F32),
              medalSvgPath: 'assets/svg/badges/league_bronze.svg',
              isWinner: false,
              onTap: () => onEntryTap(third),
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
  final VoidCallback onTap;

  const _PodiumCard({
    required this.entry,
    required this.showWeeklyScore,
    required this.leaderScore,
    required this.medalColor,
    required this.medalSvgPath,
    required this.isWinner,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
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
          SvgPicture.asset(
            medalSvgPath,
            width: isWinner ? 28 : 22,
            height: isWinner ? 28 : 22,
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: medalColor,
                width: isWinner ? 2.2 : 1.6,
              ),
              boxShadow: isWinner
                  ? AppShadows.bloom(
                      color: medalColor,
                      isDark: isDark,
                      blur: 8,
                      spread: 0.2,
                    )
                  : null,
            ),
            child: CircleAvatar(
              radius: isWinner ? 22 : 18,
              backgroundColor: medalColor.withValues(
                alpha: isDark ? 0.22 : 0.14,
              ),
              backgroundImage: entry.photoUrl != null
                  ? CachedNetworkImageProvider(entry.photoUrl!)
                  : null,
              child: entry.photoUrl == null
                  ? Text(
                      entry.displayName.trim().isEmpty
                          ? 'H'
                          : entry.displayName
                                .trim()
                                .characters
                                .first
                                .toUpperCase(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: medalColor,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '#${entry.rank} ${entry.displayName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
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

class _PreviewStatTile extends StatelessWidget {
  final String label;
  final String value;
  final String svgPath;
  final bool monochrome;
  final Color color;

  const _PreviewStatTile({
    required this.label,
    required this.value,
    required this.svgPath,
    this.monochrome = false,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NeuSurface(
      depth: NeuDepth.inset,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        children: [
          SvgPicture.asset(
            svgPath,
            width: 22,
            height: 22,
            colorFilter: monochrome
                ? ColorFilter.mode(color, BlendMode.srcIn)
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final LeaderboardEntryEntity entry;
  final bool showWeeklyScore;
  final int leaderScore;
  final VoidCallback? onTap;

  const _LeaderboardRow({
    required this.entry,
    required this.showWeeklyScore,
    required this.leaderScore,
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
      1 => const Color(0xFFF59E0B),
      2 => const Color(0xFF94A3B8),
      3 => const Color(0xFFCD7F32),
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

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.wellRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: entry.isCurrentUser
              ? Color.alphaBlend(
                  colorScheme.primary.withValues(alpha: isDark ? 0.16 : 0.09),
                  theme.cardColor,
                )
              : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
          borderRadius: AppRadius.wellRadius,
          border: Border.all(
            color: entry.isCurrentUser
                ? colorScheme.primary.withValues(alpha: 0.45)
                : ThemeUtils.subtleBorderColor(isDark),
            width: entry.isCurrentUser ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Rank Crest / Number
                Container(
                  width: 34,
                  height: 34,
                  padding: medalSvg != null ? const EdgeInsets.all(5) : null,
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
                const SizedBox(width: 10),

                // Avatar
                CircleAvatar(
                  radius: 18,
                  backgroundColor: highlightColor.withValues(alpha: 0.16),
                  backgroundImage: entry.photoUrl != null
                      ? CachedNetworkImageProvider(entry.photoUrl!)
                      : null,
                  child: entry.photoUrl == null
                      ? Text(
                          entry.displayName.trim().isEmpty
                              ? 'H'
                              : entry.displayName
                                    .trim()
                                    .characters
                                    .first
                                    .toUpperCase(),
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: highlightColor,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),

                // Name + Level Progress + Streak SVG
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
                          if (entry.isCurrentUser) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: AppRadius.badgeRadius,
                              ),
                              child: Text(
                                l10n.profileYouLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            l10n.leaderboardLevelProgress(
                              entry.level,
                              levelPct,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 8),
                          SvgPicture.asset(
                            ProfileUiHelpers.flameSvg,
                            width: 13,
                            height: 13,
                          ),
                          const SizedBox(width: 3),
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

                // League SVG Crest + XP Score Pill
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
