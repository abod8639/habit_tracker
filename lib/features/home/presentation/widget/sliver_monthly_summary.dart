import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/features/home/presentation/widget/monthly_summary.dart';

class SliverMonthlySummary extends ConsumerWidget {
  const SliverMonthlySummary({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datasets = ref.watch(
      habitNotifierProvider.select((s) => s.heatmapDateSet),
    );
    final isInitialized = ref.watch(
      habitNotifierProvider.select((s) => s.isInitialized),
    );
    final isLoading = ref.watch(
      habitNotifierProvider.select((s) => s.isLoading),
    );

    final isHeatmapLoading = !isInitialized || (isLoading && datasets.isEmpty);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: MonthlySummary(
          datasets: Map<DateTime, int>.from(datasets),
          isLoading: isHeatmapLoading,
        ),
      ),
    );
  }
}
