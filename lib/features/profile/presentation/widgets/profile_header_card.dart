import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'badges_section_card.dart';
import 'profile_ui_helpers.dart';

class ProfileHeaderCard extends StatelessWidget {
  final UserProfileEntity profile;
  final VoidCallback? onEditNameTap;
  final VoidCallback? onCustomizeTap;
  final VoidCallback? onShareTap;

  const ProfileHeaderCard({
    super.key,
    required this.profile,
    this.onEditNameTap,
    this.onCustomizeTap,
    this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final titleMeta = ProfileUiHelpers.titleMeta(
      context,
      profile.equippedTitleId,
    );
    final int levelPct = (profile.levelProgress * 100).round();

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with level-unlocked gradient frame + overlapping SVG crest
              FramedProfileAvatar(
                displayName: profile.displayName,
                photoUrl: profile.photoUrl,
                level: profile.level,
                equippedFrameId: profile.equippedFrameId,
                league: profile.league,
                size: 78,
              ),
              const SizedBox(width: 16),
              // Name, Title, Bio, League & Level SVG Pills
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: onEditNameTap,
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    profile.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                if (onEditNameTap != null) ...[
                                  const SizedBox(width: 8),
                                  Tooltip(
                                    message: l10n.profileEditNameTooltip,
                                    child: Semantics(
                                      button: true,
                                      label: l10n.profileEditNameTooltip,
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: colorScheme.primary.withValues(
                                            alpha: isDark ? 0.18 : 0.10,
                                          ),
                                          border: Border.all(
                                            color: colorScheme.primary
                                                .withValues(alpha: 0.30),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.edit_rounded,
                                          size: 14,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (onShareTap != null)
                          Tooltip(
                            message: l10n.profileShareCardTooltip,
                            child: IconButton(
                              onPressed: onShareTap,
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.share_rounded,
                                size: 20,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        profile.bio!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SvgNeuPill(
                          label: titleMeta.title,
                          svgPath: titleMeta.svgPath,
                          color: titleMeta.color,
                        ),
                        SvgNeuPill(
                          label: l10n.profileLevelLabel(profile.level),
                          svgPath: 'assets/svg/badges/badge_xp_master.svg',
                          color: colorScheme.primary,
                        ),
                        SvgNeuPill(
                          label: leagueMeta.title,
                          svgPath: leagueMeta.svgPath,
                          color: leagueMeta.color,
                        ),
                        if (profile.cheerCount > 0)
                          NeuChip(
                            label: l10n.cheersCountLabel(profile.cheerCount),
                            icon: Icons.local_fire_department_rounded,
                            color: const Color(0xFFFF6D00),
                          ),
                        if (profile.isGuest)
                          NeuChip(
                            label: l10n.profileGuestMode,
                            icon: Icons.person_outline_rounded,
                            color: colorScheme.secondary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Friend Code & Customize Identity Row
          if (onCustomizeTap != null || !profile.isGuest) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onCustomizeTap != null)
                  GestureDetector(
                    onTap: onCustomizeTap,
                    child: NeuChip(
                      label: l10n.profileCustomizeButton,
                      icon: Icons.auto_awesome_rounded,
                      color: colorScheme.primary,
                      depth: NeuDepth.raised,
                    ),
                  ),
                if (!profile.isGuest && profile.friendCode != null)
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: profile.friendCode!),
                      );
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.profileFriendCodeCopied),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: NeuChip(
                      label: l10n.profileFriendCodeLabel(profile.friendCode!),
                      icon: Icons.copy_rounded,
                      color: const Color(0xFF06B6D4),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),

          // XP Level Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${l10n.profileLevelLabel(profile.level)} • $levelPct%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.profileXpProgress(
                    profile.xpIntoCurrentLevel,
                    profile.xpNeededForNextLevel,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          NeumorphicProgressBar(
            value: profile.levelProgress,
            height: 10,
            accentColor: colorScheme.primary,
          ),

          // Showcase Pinned Badges (3 slots)
          const SizedBox(height: 14),
          _PinnedBadgesShowcase(
            pinnedBadgeIds: profile.pinnedBadgeIds,
            onTap: onCustomizeTap,
          ),
          const SizedBox(height: 16),

          // 6 Key Score & Competitive Metric Wells with Interactive Actions
          Row(
            children: [
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: 'assets/svg/badges/badge_xp_master.svg',
                  accentColor: const Color(0xFFF59E0B),
                  label: l10n.profileTotalXp,
                  value: '${profile.totalXp}',
                  onTap: () => _showXpDetailsDialog(
                    context,
                    leagueMeta: leagueMeta,
                    levelPct: levelPct,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: ProfileUiHelpers.lightningSvg,
                  accentColor: colorScheme.primary,
                  label: l10n.profileWeeklyXp,
                  value: '${profile.weeklyXp}',
                  onTap: () => context.push(AppRoutes.leaderboard),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: ProfileUiHelpers.trophySvg,
                  accentColor: const Color(0xFF06B6D4),
                  label: l10n.profileRank,
                  value: profile.weeklyRank != null
                      ? '#${profile.weeklyRank}'
                      : '-',
                  onTap: () => context.push(AppRoutes.leaderboard),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: ProfileUiHelpers.flameSvg,
                  accentColor: const Color(0xFFFF9800),
                  label: l10n.profileCurrentStreak,
                  value: l10n.streakDay(profile.currentStreak),
                  onTap: () => context.push(AppRoutes.streak),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
                  accentColor: const Color(0xFFA855F7),
                  label: l10n.profileBadges,
                  value:
                      '${profile.unlockedBadgesCount}/${profile.badges.length}',
                  onTap: () =>
                      BadgesSectionCard.showAllSheet(context, profile.badges),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: 'assets/svg/badges/badge_streak_30.svg',
                  accentColor: const Color(0xFF10B981),
                  label: l10n.profileBestStreak,
                  value: l10n.streakDay(profile.bestStreak),
                  onTap: () => _showBestStreakDialog(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showXpDetailsDialog(
    BuildContext context, {
    required LeagueVisualMeta leagueMeta,
    required int levelPct,
  }) {
    final l10n = S.of(context);
    const Color amberAccent = Color(0xFFF59E0B);
    final breakdown = profile.totalXpBreakdown;

    _showMetricDialog(
      context,
      svgPath: 'assets/svg/badges/badge_xp_master.svg',
      accentColor: amberAccent,
      title: l10n.profileTotalXp,
      heroValue: '${profile.totalXp} XP',
      pills: [
        SvgNeuPill(
          label: '${l10n.profileLevelLabel(profile.level)} • $levelPct%',
          svgPath: 'assets/svg/badges/badge_xp_master.svg',
          color: amberAccent,
        ),
        SvgNeuPill(
          label: leagueMeta.title,
          svgPath: leagueMeta.svgPath,
          color: leagueMeta.color,
        ),
      ],
      extraContent: NeuSurface(
        depth: NeuDepth.inset,
        padding: const EdgeInsets.all(12),
        borderRadius: AppRadius.wellRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.xpBreakdownTitle,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _BreakdownRow(
              label: l10n.xpBreakdownBase,
              value: '${breakdown.baseXp} XP',
            ),
            _BreakdownRow(
              label: l10n.xpBreakdownPerfect,
              value: '+${breakdown.perfectBonusXp} XP',
            ),
            _BreakdownRow(
              label: l10n.xpBreakdownStreak(
                breakdown.currentMultiplier.toStringAsFixed(1),
              ),
              value: '+${breakdown.streakMultiplierBonusXp} XP',
            ),
          ],
        ),
      ),
      progressLabel: l10n.profileXpProgress(
        profile.xpIntoCurrentLevel,
        profile.xpNeededForNextLevel,
      ),
      progressValue: profile.levelProgress,
      actionLabel: l10n.leaderboardPageTitle,
      onAction: () => context.push(AppRoutes.leaderboard),
    );
  }

  void _showBestStreakDialog(BuildContext context) {
    final l10n = S.of(context);
    const Color emeraldAccent = Color(0xFF10B981);
    final double ratio = profile.bestStreak > 0
        ? (profile.currentStreak / profile.bestStreak).clamp(0.0, 1.0)
        : 0.0;

    _showMetricDialog(
      context,
      svgPath: 'assets/svg/badges/badge_streak_30.svg',
      accentColor: emeraldAccent,
      title: l10n.profileBestStreak,
      heroValue: l10n.streakDay(profile.bestStreak),
      pills: [
        SvgNeuPill(
          label:
              '${l10n.profileCurrentStreak}: ${l10n.streakDay(profile.currentStreak)}',
          svgPath: ProfileUiHelpers.flameSvg,
          color: const Color(0xFFFF9800),
        ),
      ],
      progressLabel: '${(ratio * 100).round()}%',
      progressValue: ratio,
      actionLabel: l10n.streakPageTitle,
      onAction: () => context.push(AppRoutes.streak),
    );
  }

  void _showMetricDialog(
    BuildContext context, {
    required String svgPath,
    required Color accentColor,
    required String title,
    required String heroValue,
    required List<Widget> pills,
    Widget? extraContent,
    required String progressLabel,
    required double progressValue,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: AppRadius.dialogRadius,
            gradient: ThemeUtils.softGradient(
              baseColor: theme.cardColor,
              isDark: isDark,
            ),
            border: Border.all(
              color: accentColor.withValues(alpha: isDark ? 0.45 : 0.30),
              width: 1.4,
            ),
            boxShadow: AppShadows.softCard(isDark: isDark),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgBadgeEmblem(
                  svgPath: svgPath,
                  accentColor: accentColor,
                  size: 84,
                  isUnlocked: true,
                  progress: progressValue,
                  showProgressRing: true,
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  heroValue,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: pills,
                ),
                if (extraContent != null) ...[
                  const SizedBox(height: 14),
                  extraContent,
                ],
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    progressLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                NeumorphicProgressBar(
                  value: progressValue,
                  height: 8,
                  accentColor: accentColor,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(
                        MaterialLocalizations.of(dialogContext).closeButtonLabel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: NeumorphicButton(
                        text: actionLabel,
                        height: 44,
                        accentColor: accentColor,
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          onAction();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final String value;

  const _BreakdownRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinnedBadgesShowcase extends StatelessWidget {
  final List<String> pinnedBadgeIds;
  final VoidCallback? onTap;

  const _PinnedBadgesShowcase({
    required this.pinnedBadgeIds,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);

    return NeuSurface(
      depth: NeuDepth.inset,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: AppRadius.wellRadius,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.profilePinnedBadgesTitle(pinnedBadgeIds.length),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  l10n.profilePinBadgeHint,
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(ProfileCustomization.maxPinnedBadges, (i) {
              final hasBadge = i < pinnedBadgeIds.length;
              if (!hasBadge) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.25,
                        ),
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.55,
                      ),
                    ),
                  ),
                );
              }
              final meta = ProfileUiHelpers.badgeMeta(
                context,
                pinnedBadgeIds[i],
              );
              return Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: Tooltip(
                  message: meta.title,
                  child: Container(
                    width: 32,
                    height: 32,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.40,
                        ),
                      ),
                    ),
                    child: SvgPicture.asset(meta.svgPath),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ProfileMetricWell extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ProfileMetricWell({
    required this.svgPath,
    required this.accentColor,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return NeuSurface(
      depth: NeuDepth.inset,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: AppRadius.wellRadius,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: 0.14),
            ),
            child: SvgPicture.asset(svgPath),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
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
          ),
          const SizedBox(width: 4),
          Icon(
            isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
          ),
        ],
      ),
    );
  }
}
