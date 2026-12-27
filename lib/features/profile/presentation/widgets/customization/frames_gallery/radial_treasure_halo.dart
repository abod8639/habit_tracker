import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class RadialTreasureHalo extends StatelessWidget {
  final Color primaryColor;
  final Color secondaryColor;
  final double alpha;
  final double size;

  const RadialTreasureHalo({
    super.key,
    required this.primaryColor,
    required this.secondaryColor,
    required this.alpha,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            primaryColor.withValues(alpha: alpha.clamp(0.0, 1.0)),
            secondaryColor.withValues(alpha: (alpha * 0.45).clamp(0.0, 1.0)),
            AppColors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}
