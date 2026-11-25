import 'package:cached_network_image/cached_network_image.dart';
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
import '../../domain/entities/user_profile_entity.dart';
import 'badges_section_card.dart';
import 'profile_ui_helpers.dart';

class ProfileHeaderCard extends StatelessWidget {
  final UserProfileEntity profile;

  const ProfileHeaderCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final int levelPct = (profile.levelProgress * 100).round();

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar with metallic league ring + overlapping SVG crest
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
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            leagueMeta.color,
                            leagueMeta.color.withValues(alpha: 0.45),
                          ],
                        ),
                        boxShadow: AppShadows.bloom(
                          color: leagueMeta.color,
                          isDark: isDark,
                          blur: 10,
                          spread: 0.2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 34,
                        backgroundColor: ThemeUtils.debossedSurfaceColor(
                          theme.cardColor,
                          isDark,
                        ),
                        backgroundImage: profile.photoUrl != null
                            ? CachedNetworkImageProvider(profile.photoUrl!)
                            : null,
                        child: profile.photoUrl == null
                            ? Text(
                                _initialsFor(profile.displayName),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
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
                            width: 1.4,
                          ),
                          boxShadow: AppShadows.dotIndicator(isDark: isDark),
                        ),
                        child: SvgPicture.asset(leagueMeta.svgPath),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Name, League & Level SVG Pills
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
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
          const SizedBox(height: 18),

          // XP Level Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${l10n.profileLevelLabel(profile.level)} • $levelPct%',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                l10n.profileXpProgress(
                  profile.xpIntoCurrentLevel,
                  profile.xpNeededForNextLevel,
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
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
          const SizedBox(height: 18),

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
                  monochrome: true,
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
                  monochrome: true,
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
                  onTap: () => _showBadgesSheet(context),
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

  void _showBadgesSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.dialog),
            ),
            border: Border(
              top: BorderSide(
                color: ThemeUtils.subtleBorderColor(isDark),
                width: 1.2,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillRadius,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    child: BadgesSectionCard(badges: profile.badges),
                  ),
                ),
              ],
            ),
          ),
        ),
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
    );
  }

  String _initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'H';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0].characters.first.toUpperCase();
    return '${parts[0].characters.first}${parts[1].characters.first}'
        .toUpperCase();
  }
}

class _ProfileMetricWell extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final String label;
  final String value;
  final bool monochrome;
  final VoidCallback onTap;

  const _ProfileMetricWell({
    required this.svgPath,
    required this.accentColor,
    required this.label,
    required this.value,
    this.monochrome = false,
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
            child: SvgPicture.asset(
              svgPath,
              colorFilter: monochrome
                  ? ColorFilter.mode(accentColor, BlendMode.srcIn)
                  : null,
            ),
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
