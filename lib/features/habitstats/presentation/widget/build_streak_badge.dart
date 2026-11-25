import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'stats_neumorphic_utils.dart';

/// Bespoke Neumorphic well for Streak featuring dynamic flame aura tiers,
/// a 5-ember momentum meter, and unified accent pill styling.
class StreakStatCard extends StatelessWidget {
  final int streak;
  final VoidCallback? onTap;
  final bool expanded;
  final EdgeInsetsGeometry margin;

  const StreakStatCard({
    super.key,
    required this.streak,
    this.onTap,
    this.expanded = false,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final isPhone = ResponsiveUtils.isPhone(context);
    final l10n = S.of(context);

    final bool hasStreak = streak > 0;
    final bool isHotStreak = streak >= 7;

    final Color flameColor = isDark
        ? (isHotStreak ? const Color(0xFFFFB74D) : const Color(0xFFFFA726))
        : (isHotStreak ? const Color(0xFFEF6C00) : const Color(0xFFF57C00));
    final Color emberSecondary = isDark
        ? const Color(0xFFFF7043)
        : const Color(0xFFFF9800);

    final Color activeColor =
        hasStreak ? flameColor : colorScheme.onSurfaceVariant;

    final Color baseColor = theme.cardColor;
    final Color orbStart = isDark
        ? (Color.lerp(baseColor, Colors.white, 0.07) ?? baseColor)
        : (Color.lerp(baseColor, Colors.white, 0.78) ?? baseColor);
    final Color orbEnd = isDark
        ? (Color.lerp(baseColor, Colors.black, 0.25) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFA3B1C6), 0.14) ?? baseColor);

    final double orbSize = isPhone ? 44.0 : 46.0;
    final double iconSize = isPhone ? 24.0 : 26.0;
    final int litEmbers = streak.clamp(0, 5);

    final Widget card = SummaryMetricWell(
      semanticsLabel: '${l10n.streak}: ${l10n.streakDay(streak)}',
      accentColor: activeColor,
      haloSecondaryColor: emberSecondary,
      accentAlpha: hasStreak
          ? (isHotStreak
              ? (isDark ? 0.10 : 0.06)
              : (isDark ? 0.06 : 0.035))
          : (isDark ? 0.02 : 0.01),
      hoverAccentAlpha: hasStreak
          ? (isHotStreak
              ? (isDark ? 0.13 : 0.08)
              : (isDark ? 0.09 : 0.055))
          : (isDark ? 0.02 : 0.01),
      haloAlpha: isHotStreak ? (isDark ? 0.24 : 0.15) : (isDark ? 0.16 : 0.10),
      haloSize: isHotStreak ? 102 : 90,
      showHalo: hasStreak,
      margin: margin,
      onTap: onTap,
      builder: (context, isPressed, isHovered) => Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Band 1: Double-ring radiant flame emblem (56x56 slot)
          SizedBox(
            height: 56,
            width: 56,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: activeColor.withValues(
                      alpha: hasStreak ? (isHotStreak ? 0.38 : 0.22) : 0.08,
                    ),
                    width: 1.0,
                  ),
                ),
                child: Container(
                  width: orbSize,
                  height: orbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.alphaBlend(
                          activeColor.withValues(
                            alpha: hasStreak ? (isDark ? 0.16 : 0.10) : 0.03,
                          ),
                          orbStart,
                        ),
                        orbEnd,
                      ],
                    ),
                    boxShadow: [
                      if (!isPressed)
                        ...AppShadows.buttonResting(isDark: isDark),
                      if (hasStreak)
                        BoxShadow(
                          color: flameColor.withValues(
                            alpha: isHotStreak
                                ? (isDark ? 0.34 : 0.22)
                                : (isDark ? 0.22 : 0.14),
                          ),
                          blurRadius: isHotStreak ? 12 : 8,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/svg/badges/streak_flame.svg',
                      width: iconSize,
                      height: iconSize,
                      colorFilter: hasStreak
                          ? null
                          : ColorFilter.mode(
                              colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.55),
                              BlendMode.srcIn,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: isPhone ? 10 : 12),

          // Band 2: Animated Tabular Streak Count
          SummaryOdometerValue(
            valueKey: ValueKey<int>(streak),
            child: Text(
              '$streak',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: isPhone ? 22 : 25,
                height: 1.05,
                color: hasStreak
                    ? (isDark
                        ? const Color(0xFFFFCC80)
                        : const Color(0xFFE65100))
                    : colorScheme.onSurfaceVariant,
                letterSpacing: -0.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 6),

          // Band 3: 5-Ember Momentum Strip (8px slot)
          SizedBox(
            height: 8,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (index) {
                  final bool isLit = index < litEmbers;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: isLit ? 8.5 : 5,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.pillRadius,
                      color: isLit
                          ? flameColor
                          : colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.20),
                      boxShadow: isLit
                          ? [
                              BoxShadow(
                                color: flameColor.withValues(alpha: 0.45),
                                blurRadius: 3,
                              ),
                            ]
                          : null,
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 9),

          // Band 4: Unified Warm Streak Accent Pill Label
          SummaryMetricPill(
            label: l10n.streak,
            color: activeColor,
            active: hasStreak,
          ),
        ],
      ),
    );

    return expanded ? Expanded(child: card) : card;
  }
}

/// Reusable streak indicator badge with flame icon and dynamic radiant styling.
class StreakBadge extends StatelessWidget {
  final int streak;

  const StreakBadge({
    super.key,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    final bool hasStreak = streak > 0;
    const Color streakColor = Color(0xFFFF9800);
    final Color badgeColor =
        hasStreak ? streakColor : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: StatsNeumorphicTheme.badgeDecoration(
        context,
        color: hasStreak ? streakColor : colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/svg/badges/streak_flame.svg',
            width: 18,
            height: 18,
            colorFilter: hasStreak
                ? null
                : ColorFilter.mode(badgeColor, BlendMode.srcIn),
          ),
          const SizedBox(width: 5),
          Text(
            S.of(context).streakDay(streak),
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: hasStreak
                  ? (isDark
                      ? const Color(0xFFFFB74D)
                      : const Color(0xFFE65100))
                  : colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Backward-compatible builder function delegating to [StreakBadge].
Widget buildStreakBadge(int streak) => StreakBadge(streak: streak);
