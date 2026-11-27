import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/shimmer_effect.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';

class ProfileSkeletonLoader extends StatelessWidget {
  const ProfileSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final placeholderColor = context.appColors.debossedSurface;

    Widget bar({double? width, double height = 14}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: placeholderColor,
          borderRadius: AppRadius.pillRadius,
        ),
      );
    }

    return ShimmerEffect(
      child: Column(
        children: [
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: placeholderColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(width: 140, height: 18),
                          const SizedBox(height: 10),
                          bar(width: 190, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                bar(height: 10),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(
                      child: NeuSurface(
                        depth: NeuDepth.inset,
                        height: 56,
                        borderRadius: AppRadius.wellRadius,
                        child: SizedBox.shrink(),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: NeuSurface(
                        depth: NeuDepth.inset,
                        height: 56,
                        borderRadius: AppRadius.wellRadius,
                        child: SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(width: 160, height: 16),
                const SizedBox(height: 16),
                bar(height: 44),
                const SizedBox(height: 12),
                bar(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
