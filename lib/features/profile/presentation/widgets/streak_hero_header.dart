import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'profile_ui_helpers.dart';

class StreakHeroHeader extends StatelessWidget {
  final int currentStreak;

  const StreakHeroHeader({super.key, required this.currentStreak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.isDark;
    final appColors = context.appColors;
    const Color flameAmber = AppColors.streakAmber;

    final List<int> windowDays;
    if (currentStreak <= 0) {
      windowDays = const [0, 1, 2, 3, 4];
    } else if (currentStreak == 1) {
      windowDays = const [1, 2, 3, 4, 5];
    } else {
      windowDays = [
        currentStreak - 2,
        currentStreak - 1,
        currentStreak,
        currentStreak + 1,
        currentStreak + 2,
      ];
    }

    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$currentStreak',
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.onSurface,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SvgPicture.asset(
                ProfileUiHelpers.flameSvg,
                width: 44,
                height: 44,
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 76,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final int litCount = windowDays
                    .where((d) => d > 0 && d <= currentStreak)
                    .length;
                final double stepWidth = constraints.maxWidth / 5;
                final double barSpan = stepWidth * 4;
                final double litRatio = litCount <= 1
                    ? 0.0
                    : ((litCount - 1) / 4).clamp(0.0, 1.0);

                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: 19,
                      left: stepWidth / 2,
                      right: stepWidth / 2,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.pillRadius,
                          color: appColors.debossedSurface,
                        ),
                      ),
                    ),
                    if (litRatio > 0)
                      PositionedDirectional(
                        top: 19,
                        start: stepWidth / 2,
                        width: barSpan * litRatio,
                        child: Container(
                          height: 8,
                          decoration: const BoxDecoration(
                            borderRadius: AppRadius.pillRadius,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.warningDark,
                                AppColors.streakFlame,
                              ],
                            ),
                          ),
                        ),
                      ),
                    Row(
                      children: windowDays.map((day) {
                        final bool isLit = day > 0 && day <= currentStreak;
                        final bool isCurrent = day == currentStreak;
                        return Expanded(
                          child: Column(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: isCurrent
                                    ? BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isLit
                                              ? flameAmber
                                              : theme
                                                    .colorScheme
                                                    .onSurfaceVariant
                                                    .withValues(alpha: 0.4),
                                          width: 2.2,
                                        ),
                                      )
                                    : null,
                                padding: EdgeInsets.all(isCurrent ? 3 : 0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: isLit
                                        ? const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              AppColors.streakGold,
                                              AppColors.streakFlame,
                                            ],
                                          )
                                        : null,
                                    color: isLit
                                        ? null
                                        : appColors.debossedSurface,
                                    boxShadow: isLit
                                        ? AppShadows.bloom(
                                            color: flameAmber,
                                            isDark: isDark,
                                            blur: 8,
                                            spread: 0.2,
                                          )
                                        : AppShadows.wellDual(isDark: isDark),
                                  ),
                                  padding: const EdgeInsets.all(9),
                                  child: SvgPicture.asset(
                                    ProfileUiHelpers.flameSvg,
                                    colorFilter: isLit
                                        ? null
                                        : ColorFilter.mode(
                                            theme.colorScheme.onSurfaceVariant
                                                .withValues(alpha: 0.4),
                                            BlendMode.srcIn,
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$day',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: isCurrent || isLit
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isLit || isCurrent
                                      ? flameAmber
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
