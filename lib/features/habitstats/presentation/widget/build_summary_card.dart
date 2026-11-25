import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_pie_chart.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_streak_badge.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_total_habits_stat_card.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/habitstats_providers.dart';
// import 'package:habit_tracker/core/theme/app_radius.dart';
// import 'package:habit_tracker/generated/l10n.dart';
// import 'stats_neumorphic_utils.dart';

/// Summary overview card displaying a cohesive header and three aligned
/// Neumorphic wells for Total Habits, Completion Rate, and Active Streak.
class SummaryCard extends ConsumerWidget {
  final VoidCallback? onTotalTap;
  final VoidCallback? onCompletionTap;
  final VoidCallback? onStreakTap;

  const SummaryCard({
    super.key,
    this.onTotalTap,
    this.onCompletionTap,
    this.onStreakTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(
      habitStatsNotifierProvider.select((s) => s.value?.stats),
    );
    if (stats == null) return const SizedBox.shrink();

    // final theme = Theme.of(context);
    // final colorScheme = theme.colorScheme;
    // final textTheme = theme.textTheme;
    // final isDark = theme.brightness == Brightness.dark;
    final isPhone = ResponsiveUtils.isPhone(context);
    // final l10n = S.of(context);
    final double gap = isPhone ? 8.0 : 12.0;

    // final bool hasHabits = stats.totalHabits > 0;
    // final bool isPerfect = hasHabits && stats.completionRate >= 100;
    // final Color statusAccent = isPerfect
    //     ? (isDark ? const Color(0xFF34D399) : const Color(0xFF10B981))
    //     : colorScheme.primary;

    return SoftCard(
      padding: EdgeInsets.all(isPhone ? 12 : 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // // ── Unified Summary Header ─────────────────────────────────────────
          // Padding(
          //   padding: EdgeInsets.only(
          //     left: 2,
          //     right: 2,
          //     bottom: isPhone ? 10 : 14,
          //   ),
          //   child: Row(
          //     children: [
          //       // Tri-accent spectrum dots echoing the 3 metric wells
          //       Row(
          //         mainAxisSize: MainAxisSize.min,
          //         children: [
          //           _SpectrumDot(
          //             color: isDark
          //                 ? const Color(0xFF818CF8)
          //                 : const Color(0xFF6366F1),
          //           ),
          //           const SizedBox(width: 4),
          //           _SpectrumDot(
          //             color: isDark
          //                 ? const Color(0xFF34D399)
          //                 : const Color(0xFF10B981),
          //           ),
          //           const SizedBox(width: 4),
          //           _SpectrumDot(
          //             color: isDark
          //                 ? const Color(0xFFFFB74D)
          //                 : const Color(0xFFF57C00),
          //           ),
          //         ],
          //       ),
          //       const SizedBox(width: 9),
          //       Expanded(
          //         child: Text(
          //           l10n.summary,
          //           maxLines: 1,
          //           overflow: TextOverflow.ellipsis,
          //           style: textTheme.titleSmall?.copyWith(
          //             fontWeight: FontWeight.w800,
          //             fontSize: isPhone ? 14 : 15.5,
          //             color: colorScheme.onSurface,
          //             letterSpacing: 0.1,
          //           ),
          //         ),
          //       ),
          //       Container(
          //         padding: const EdgeInsets.symmetric(
          //           horizontal: 10,
          //           vertical: 4,
          //         ),
          //         decoration: StatsNeumorphicTheme.badgeDecoration(
          //           context,
          //           color: hasHabits
          //               ? statusAccent
          //               : colorScheme.onSurfaceVariant,
          //           borderRadius: AppRadius.pill,
          //         ),
          //         child: Text(
          //           hasHabits
          //               ? '${stats.completedHabits}/${stats.totalHabits} • ${stats.completionRate.toStringAsFixed(0)}%'
          //               : '0%',
          //           style: textTheme.labelSmall?.copyWith(
          //             fontSize: 11,
          //             fontWeight: FontWeight.w800,
          //             color: hasHabits
          //                 ? statusAccent
          //                 : colorScheme.onSurfaceVariant,
          //             fontFeatures: const [FontFeature.tabularFigures()],
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),

          // ── Three Aligned Metric Wells ─────────────────────────────────────
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 10,
                  child: TotalHabitsStatCard(
                    totalHabits: stats.totalHabits,
                    completedHabits: stats.completedHabits,
                    onTap: onTotalTap,
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  flex: 11,
                  child: CompletionPieChartCard.compact(
                    expanded: false,
                    margin: EdgeInsets.zero,
                    onTap: onCompletionTap,
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  flex: 10,
                  child: StreakStatCard(
                    streak: stats.streak,
                    onTap: onStreakTap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// class _SpectrumDot extends StatelessWidget {
//   final Color color;

//   const _SpectrumDot({required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 6,
//       height: 6,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: color,
//         boxShadow: [
//           BoxShadow(
//             color: color.withValues(alpha: 0.45),
//             blurRadius: 4,
//           ),
//         ],
//       ),
//     );
//   }
// }
