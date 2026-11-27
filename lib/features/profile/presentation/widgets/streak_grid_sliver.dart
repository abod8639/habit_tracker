import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'profile_ui_helpers.dart';
import 'streak_section_card.dart';

class StreakGridSliver extends StatelessWidget {
  final List<StreakDisplayItem> items;

  const StreakGridSliver({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final int crossAxisCount = ResponsiveUtils.isDesktop(context)
        ? 4
        : ResponsiveUtils.isTablet(context)
        ? 3
        : 2;

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 14,
        mainAxisSpacing: 18,
        childAspectRatio: 0.80,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = items[index];
          return _StreakGridTile(
            item: item,
            onTap: () =>
                StreakSectionCard.showStreakMilestoneDialog(context, item),
          );
        },
        childCount: items.length,
      ),
    );
  }
}

class _StreakGridTile extends StatelessWidget {
  final StreakDisplayItem item;
  final VoidCallback onTap;

  const _StreakGridTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final milestone = item.milestone;
    final meta = ProfileUiHelpers.badgeMeta(context, milestone.id);
    const Color flameOrange = AppColors.streakEmber;

    final String title = item.isSecretDistant
        ? l10n.streakMysteryTitle
        : meta.title;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RedditStreakMedallion(
            svgPath: meta.svgPath,
            size: 112,
            isUnlocked: milestone.isUnlocked,
            isNextTarget: item.isNextTarget,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: milestone.isUnlocked || item.isNextTarget
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          if (milestone.isUnlocked && milestone.unlockedAt != null)
            Text(
              StreakSectionCard.formatShortDate(milestone.unlockedAt!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: NeumorphicProgressBar(
                value: milestone.progress,
                height: 6,
                accentColor: flameOrange,
              ),
            ),
          ] else
            Text(
              '???',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.7,
                ),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
        ],
      ),
    );
  }
}
