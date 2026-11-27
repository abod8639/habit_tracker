import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/badge_entity.dart';
import 'profile_ui_helpers.dart';

/// Reddit-inspired Streak Showcase card for [ProfilePage]:
/// highlights the current streak flame, unlocks progress, a mysterious next
/// milestone silhouette, and unlocked gold-rimmed cosmic medallions.
class StreakSectionCard extends StatelessWidget {
  final int currentStreak;
  final int? bestStreak;
  final List<BadgeEntity> milestones;

  const StreakSectionCard({
    super.key,
    required this.currentStreak,
    this.bestStreak,
    required this.milestones,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);

    final orderedItems = buildOrderedStreakItems(milestones);
    final unlockedCount = milestones.where((m) => m.isUnlocked).length;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      l10n.streakSectionTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SvgNeuPill(
                      label: l10n.streakDayShort(currentStreak),
                      svgPath: ProfileUiHelpers.flameSvg,
                      color: AppColors.streakFlame,
                      iconSize: 14,
                    ),
                    if (bestStreak != null && bestStreak! > currentStreak)
                      NeuChip(
                        label:
                            '${l10n.profileBestStreak}: ${l10n.streakDayShort(bestStreak!)}',
                        color: context.appColors.success,
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  context.push(AppRoutes.streak);
                }.throttle(),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.streakViewAll,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.streakUnlockedCount(unlockedCount, milestones.length),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            height:
                175 *
                MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35),
            child: ListView.separated(padding: EdgeInsets.only(top: 8),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: orderedItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final item = orderedItems[index];
                return _StreakCarouselItem(
                  item: item,
                  onTap: () => showStreakMilestoneDialog(context, item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Orders milestones like Reddit:
  /// 1. Immediate next locked milestone (mysterious silhouette + progress bar)
  /// 2. Unlocked milestones (highest target first)
  /// 3. Remaining distant locked milestones (shrouded mystery orbs)
  static List<StreakDisplayItem> buildOrderedStreakItems(
    List<BadgeEntity> milestones,
  ) {
    final locked = milestones.where((m) => !m.isUnlocked).toList()
      ..sort((a, b) => a.targetValue.compareTo(b.targetValue));
    final unlocked = milestones.where((m) => m.isUnlocked).toList()
      ..sort((a, b) => b.targetValue.compareTo(a.targetValue));

    final List<StreakDisplayItem> result = [];
    if (locked.isNotEmpty) {
      result.add(
        StreakDisplayItem(
          milestone: locked.first,
          isNextTarget: true,
          isSecretDistant: false,
        ),
      );
    }

    for (final m in unlocked) {
      result.add(
        StreakDisplayItem(
          milestone: m,
          isNextTarget: false,
          isSecretDistant: false,
        ),
      );
    }

    for (final m in locked.skip(1)) {
      result.add(
        StreakDisplayItem(
          milestone: m,
          isNextTarget: false,
          isSecretDistant: true,
        ),
      );
    }

    return result;
  }

  static void showStreakMilestoneDialog(
    BuildContext context,
    StreakDisplayItem item,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final milestone = item.milestone;
    final meta = ProfileUiHelpers.badgeMeta(context, milestone.id);

    final String title = item.isSecretDistant
        ? l10n.streakMysteryTitle
        : meta.title;
    final String description = item.isSecretDistant
        ? l10n.streakMysteryDesc
        : meta.description;
    const Color flameOrange = AppColors.streakFlame;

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
              color: milestone.isUnlocked
                  ? AppColors.warningDark.withValues(alpha: 0.55)
                  : ThemeUtils.subtleBorderColor(isDark),
              width: 1.4,
            ),
            boxShadow: AppShadows.softCard(isDark: isDark),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RedditStreakMedallion(
                  svgPath: meta.svgPath,
                  size: 108,
                  isUnlocked: milestone.isUnlocked,
                  isNextTarget: item.isNextTarget,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (item.isNextTarget)
                  NeuChip(
                    label: l10n.streakNextMilestone,
                    color: flameOrange,
                  )
                else if (milestone.isUnlocked)
                  SvgNeuPill(
                    label: l10n.badgeUnlockedStatus,
                    svgPath: 'assets/svg/badges/badge_perfect_day.svg',
                    color: dialogContext.appColors.success,
                  )
              else
                SvgNeuPill(
                  label: l10n.badgeLockedStatus,
                  svgPath: ProfileUiHelpers.lockSvg,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              const SizedBox(height: 12),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (!milestone.isUnlocked && !item.isSecretDistant) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.streakDaysProgress(
                    milestone.currentValue,
                    milestone.targetValue,
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: flameOrange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                NeumorphicProgressBar(
                  value: milestone.progress,
                  height: 8,
                  accentColor: flameOrange,
                ),
              ],
              if (milestone.isUnlocked && milestone.unlockedAt != null) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      ProfileUiHelpers.flameSvg,
                      width: 14,
                      height: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatShortDate(milestone.unlockedAt!, context),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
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
      ),
    );
  }

  static String formatShortDate(DateTime date, [BuildContext? context]) {
    if (context != null) {
      final localizations = Localizations.of<MaterialLocalizations>(
        context,
        MaterialLocalizations,
      );
      if (localizations != null) {
        return localizations.formatShortDate(date);
      }
    }
    final yr = (date.year % 100).toString().padLeft(2, '0');
    return '${date.month}/${date.day}/$yr';
  }
}

class StreakDisplayItem {
  final BadgeEntity milestone;
  final bool isNextTarget;
  final bool isSecretDistant;

  const StreakDisplayItem({
    required this.milestone,
    required this.isNextTarget,
    required this.isSecretDistant,
  });
}

class _StreakCarouselItem extends StatelessWidget {
  final StreakDisplayItem item;
  final VoidCallback onTap;

  const _StreakCarouselItem({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final milestone = item.milestone;
    final meta = ProfileUiHelpers.badgeMeta(context, milestone.id);
    const Color flameOrange = AppColors.streakEmber;

    final String label = item.isSecretDistant
        ? l10n.streakMysteryTitle
        : meta.title;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.wellRadius,
      child: SizedBox(
        width: 100,
        child: Column(
          children: [
            RedditStreakMedallion(
              svgPath: meta.svgPath,
              size: 98,
              isUnlocked: milestone.isUnlocked,
              isNextTarget: item.isNextTarget,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: milestone.isUnlocked || item.isNextTarget
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            if (milestone.isUnlocked && milestone.unlockedAt != null)
              Text(
                StreakSectionCard.formatShortDate(
                  milestone.unlockedAt!,
                  context,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else if (item.isNextTarget) ...[
              Text(
                l10n.streakDaysProgress(
                  milestone.currentValue,
                  milestone.targetValue,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              NeumorphicProgressBar(
                value: milestone.progress,
                height: 5,
                accentColor: flameOrange,
              ),
            ] else
              Text(
                '???',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.7,
                  ),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
