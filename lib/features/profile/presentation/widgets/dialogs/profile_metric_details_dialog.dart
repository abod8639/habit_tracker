import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../profile_ui_helpers.dart';

/// Displays detailed Neumorphic breakdown dialogs for profile metrics
/// (Total XP and Best Streak).
abstract final class ProfileMetricDetailsDialog {
  /// Opens the Total XP breakdown dialog for [profile].
  static void showXpDetails(
    BuildContext context, {
    required UserProfileEntity profile,
    required LeagueVisualMeta leagueMeta,
    required int levelPct,
  }) {
    final l10n = S.of(context);
    final Color amberAccent = context.appColors.warning;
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
            if (breakdown.achievementBonusXp > 0)
              _BreakdownRow(
                label: l10n.xpBreakdownAchievements,
                value: '+${breakdown.achievementBonusXp} XP',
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

  /// Opens the Best Streak breakdown dialog for [profile].
  static void showBestStreak(
    BuildContext context, {
    required UserProfileEntity profile,
  }) {
    final l10n = S.of(context);
    final Color emeraldAccent = context.appColors.success;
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
          color: AppColors.streakFlame,
        ),
      ],
      progressLabel: '${(ratio * 100).round()}%',
      progressValue: ratio,
      actionLabel: l10n.streakPageTitle,
      onAction: () => context.push(AppRoutes.streak),
    );
  }

  static void _showMetricDialog(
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
        backgroundColor: AppColors.transparent,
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
