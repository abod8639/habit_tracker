import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/habitstats_providers.dart';
import 'stats_neumorphic_utils.dart';

/// Completion rate pie chart widget.
/// Supports both full card view (for charts section) and compact hero well (for summary card row).
class CompletionPieChartCard extends ConsumerWidget {
  final bool isCompact;
  final bool expanded;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  const CompletionPieChartCard({
    super.key,
    this.isCompact = false,
    this.expanded = false,
    this.margin = EdgeInsets.zero,
    this.onTap,
  });

  const CompletionPieChartCard.compact({
    super.key,
    this.expanded = true,
    this.margin = const EdgeInsets.symmetric(horizontal: 4),
    this.onTap,
  }) : isCompact = true;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(
      habitStatsNotifierProvider.select((s) => s.value?.stats),
    );
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final isPhone = ResponsiveUtils.isPhone(context);
    final l10n = S.of(context);

    // Emerald & Teal semantic palette pairing harmoniously with Indigo & Amber
    final Color emeraldPrimary = isDark
        ? const Color(0xFF34D399)
        : const Color(0xFF10B981);
    final Color emeraldSecondary = isDark
        ? const Color(0xFF2DD4BF)
        : const Color(0xFF059669);

    // "Not yet" is an engraved neutral track, not an error (no shame).
    final Color incompleteColor = isDark
        ? Colors.black.withValues(alpha: 0.36)
        : const Color(0xFFA3B1C6).withValues(alpha: 0.36);

    final bool isEmpty = stats == null || stats.totalHabits <= 0;
    final int completedHabits = isEmpty ? 0 : stats.completedHabits;
    final int totalHabits = isEmpty ? 0 : stats.totalHabits;
    final int incompleteHabits = (totalHabits - completedHabits).clamp(
      0,
      totalHabits,
    );
    final double completionRate = isEmpty ? 0 : stats.completionRate;
    final bool isPerfect = !isEmpty && completionRate >= 100;
    final Color activeColor =
        isEmpty ? colorScheme.onSurfaceVariant : emeraldPrimary;

    // ── Compact Hero Mode for Summary Card Row ────────────────────────────
    if (isCompact) {
      final double progressRatio = isEmpty
          ? 0.0
          : (completionRate / 100.0).clamp(0.0, 1.0);

      final Widget well = SummaryMetricWell(
        semanticsLabel:
            '${l10n.completedLabel}: $completedHabits / $totalHabits (${completionRate.toStringAsFixed(0)}%)',
        accentColor: activeColor,
        haloSecondaryColor: emeraldSecondary,
        accentAlpha: isEmpty
            ? (isDark ? 0.02 : 0.01)
            : (isPerfect
                ? (isDark ? 0.11 : 0.06)
                : (isDark ? 0.065 : 0.035)),
        hoverAccentAlpha: isEmpty
            ? (isDark ? 0.02 : 0.01)
            : (isPerfect
                ? (isDark ? 0.14 : 0.08)
                : (isDark ? 0.10 : 0.055)),
        haloAlpha: isPerfect ? (isDark ? 0.24 : 0.15) : (isDark ? 0.16 : 0.10),
        haloSize: isPerfect ? 104 : 94,
        showHalo: !isEmpty,
        margin: margin,
        onTap: onTap,
        builder: (context, isPressed, isHovered) => Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Band 1: Inlaid watch-dial circular progress ring (56x56 slot)
            SizedBox(
              width: 56,
              height: 56,
              child: Center(
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.20)
                        : Colors.white.withValues(alpha: 0.55),
                    border: Border.all(
                      color: emeraldPrimary.withValues(
                        alpha: isPerfect ? 0.45 : (isEmpty ? 0.08 : 0.20),
                      ),
                      width: isPerfect ? 1.2 : 0.9,
                    ),
                    boxShadow: [
                      if (!isPressed)
                        ...AppShadows.buttonResting(isDark: isDark),
                      if (!isEmpty)
                        BoxShadow(
                          color: emeraldPrimary.withValues(
                            alpha: isPerfect
                                ? (isDark ? 0.28 : 0.18)
                                : (isDark ? 0.16 : 0.10),
                          ),
                          blurRadius: isPerfect ? 10 : 7,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          centerSpaceRadius: 18,
                          sectionsSpace:
                              (!isEmpty && incompleteHabits > 0) ? 2 : 0,
                          startDegreeOffset: -90,
                          sections: isEmpty
                              ? [
                                  PieChartSectionData(
                                    value: 1,
                                    showTitle: false,
                                    radius: 5.5,
                                    color: colorScheme.onSurface
                                        .withValues(alpha: 0.12),
                                  ),
                                ]
                              : [
                                  PieChartSectionData(
                                    value: completedHabits.toDouble(),
                                    showTitle: false,
                                    radius: 6.8,
                                    gradient: LinearGradient(
                                      colors: [
                                        emeraldPrimary,
                                        emeraldSecondary,
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                  if (incompleteHabits > 0)
                                    PieChartSectionData(
                                      value: incompleteHabits.toDouble(),
                                      showTitle: false,
                                      radius: 4.8,
                                      color: incompleteColor,
                                    ),
                                ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${completionRate.toStringAsFixed(0)}%',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                              color: isEmpty
                                  ? colorScheme.onSurfaceVariant
                                  : (isPerfect
                                      ? emeraldPrimary
                                      : colorScheme.onSurface),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: isPhone ? 10 : 12),

            // Band 2: Rich Ratio Typography with AnimatedSwitcher
            SummaryOdometerValue(
              valueKey: ValueKey<String>('$completedHabits/$totalHabits'),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$completedHabits',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: isPhone ? 22 : 25,
                        height: 1.05,
                        color: isEmpty
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                        letterSpacing: -0.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    TextSpan(
                      text: '/$totalHabits',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: isPhone ? 14.5 : 16.5,
                        height: 1.05,
                        color: colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.75),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(height: 6),

            // Band 3: Unified Micro Completion Track (8px slot)
            SizedBox(
              height: 8,
              child: Center(
                child: SummaryMicroProgressTrack(
                  progress: progressRatio,
                  active: !isEmpty,
                  startColor: emeraldPrimary,
                  endColor: emeraldSecondary,
                  minVisibleFraction: 0.10,
                ),
              ),
            ),
            const SizedBox(height: 9),

            // Band 4: Unified Emerald Accent Pill Label
            SummaryMetricPill(
              label: l10n.completedLabel,
              color: activeColor,
              active: !isEmpty,
            ),
          ],
        ),
      );

      return expanded ? Expanded(child: well) : well;
    }

    // ── Empty State for Full Card Mode ─────────────────────────────────────
    if (isEmpty) {
      return SoftCard(
        child: NeumorphicEmptyState(
          svgPath: 'assets/svg/habitstats/stat_pie_chart.svg',
          message: l10n.pieChartIsEmpty,
          height: 250,
        ),
      );
    }

    // ── Full Card Mode for Charts Section ──────────────────────────────────
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    centerSpaceRadius: 62,
                    sectionsSpace: incompleteHabits > 0 ? 3 : 0,
                    startDegreeOffset: -90,
                    sections: [
                      PieChartSectionData(
                        value: completedHabits.toDouble(),
                        showTitle: false,
                        radius: 20,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF34D399),
                            Color(0xFF059669),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      if (incompleteHabits > 0)
                        PieChartSectionData(
                          value: incompleteHabits.toDouble(),
                          showTitle: false,
                          radius: 17,
                          color: incompleteColor,
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${completionRate.toStringAsFixed(0)}%',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                        letterSpacing: -0.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      l10n.success,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Backward-compatible builder function delegating to [CompletionPieChartCard].
Widget buildPieChart() => const CompletionPieChartCard();