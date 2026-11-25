import 'dart:math' as math;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'stats_neumorphic_utils.dart';

/// Bespoke Neumorphic well for Total Habits featuring a live 3x3 glowing
/// habit matrix visualization, unified micro-momentum bar, and indigo identity.
class TotalHabitsStatCard extends StatelessWidget {
  final int totalHabits;

  /// Optional completed count to distinguish completed vs pending tiles in the 3x3 matrix.
  final int? completedHabits;

  /// Optional accent override; defaults to a refined Indigo that pairs with Emerald & Amber.
  final Color? accentColor;

  final VoidCallback? onTap;
  final bool expanded;
  final EdgeInsetsGeometry margin;

  const TotalHabitsStatCard({
    super.key,
    required this.totalHabits,
    this.completedHabits,
    this.accentColor,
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

    final bool hasHabits = totalHabits > 0;
    final Color primaryAccent = accentColor ??
        (isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1));
    final Color secondaryAccent = isDark
        ? const Color(0xFF38BDF8)
        : const Color(0xFF8B5CF6);

    final Color activeColor =
        hasHabits ? primaryAccent : colorScheme.onSurfaceVariant;

    final int litCount = totalHabits.clamp(0, 9);
    final int? doneCount = completedHabits?.clamp(0, litCount);
    final bool hasOverflow = totalHabits > 9;
    final double ratio = hasHabits
        ? ((completedHabits ?? totalHabits) / totalHabits).clamp(0.0, 1.0)
        : 0.0;

    final Widget card = SummaryMetricWell(
      semanticsLabel: '${l10n.total}: $totalHabits',
      accentColor: activeColor,
      haloSecondaryColor: secondaryAccent,
      accentAlpha: hasHabits ? (isDark ? 0.065 : 0.035) : (isDark ? 0.02 : 0.01),
      hoverAccentAlpha:
          hasHabits ? (isDark ? 0.11 : 0.06) : (isDark ? 0.02 : 0.01),
      haloAlpha: isDark ? 0.18 : 0.11,
      showHalo: hasHabits,
      margin: margin,
      onTap: onTap,
      backgroundLayers: [
        PositionedDirectional(
          bottom: -8,
          end: -8,
          child: Transform.rotate(
            angle: -math.pi / 12,
            child: Opacity(
              opacity: hasHabits ? (isDark ? 0.065 : 0.055) : 0.03,
              child: SvgPicture.asset(
                'assets/svg/habitstats/stat_total.svg',
                width: 44,
                height: 44,
                colorFilter: ColorFilter.mode(activeColor, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ],
      builder: (context, isPressed, isHovered) => Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Band 1: Hero Emblem (56x56 slot)
          SizedBox(
            height: 56,
            width: 56,
            child: Center(
              child: _HabitMatrixEmblem(
                litCount: litCount,
                doneCount: doneCount,
                hasOverflow: hasOverflow,
                primaryColor: primaryAccent,
                secondaryColor: secondaryAccent,
                isDark: isDark,
                isPhone: isPhone,
                isPressed: isPressed,
              ),
            ),
          ),
          SizedBox(height: isPhone ? 10 : 12),

          // Band 2: Animated Tabular Count
          SummaryOdometerValue(
            valueKey: ValueKey<int>(totalHabits),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$totalHabits',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: isPhone ? 22 : 25,
                    height: 1.05,
                    color: hasHabits
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                    letterSpacing: -0.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  maxLines: 1,
                ),
                if (hasOverflow)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 1.5,
                      top: 1,
                    ),
                    child: Text(
                      '+',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: primaryAccent,
                        height: 1.0,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Band 3: Unified Micro Momentum Bar (8px slot)
          SizedBox(
            height: 8,
            child: Center(
              child: SummaryMicroProgressTrack(
                progress: ratio,
                active: hasHabits,
                startColor: primaryAccent,
                endColor: secondaryAccent,
              ),
            ),
          ),
          const SizedBox(height: 9),

          // Band 4: Unified Accent Pill Label
          SummaryMetricPill(
            label: l10n.total,
            color: activeColor,
            active: hasHabits,
          ),
        ],
      ),
    );

    return expanded ? Expanded(child: card) : card;
  }
}

/// Tactile 3x3 miniature Neumorphic habit board.
/// Lights up tiles proportionally to active habits (and highlights completed ones if provided).
class _HabitMatrixEmblem extends StatelessWidget {
  final int litCount;
  final int? doneCount;
  final bool hasOverflow;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isDark;
  final bool isPhone;
  final bool isPressed;

  const _HabitMatrixEmblem({
    required this.litCount,
    required this.doneCount,
    required this.hasOverflow,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isDark,
    required this.isPhone,
    required this.isPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.cardColor;
    final bool hasHabits = litCount > 0;

    final double boardSize = isPhone ? 52.0 : 54.0;
    final double tileSize = isPhone ? 10.0 : 10.8;
    final double tileGap = isPhone ? 3.0 : 3.2;

    final Color trayStart = isDark
        ? (Color.lerp(baseColor, Colors.black, 0.28) ?? baseColor)
        : (Color.lerp(baseColor, const Color(0xFFA3B1C6), 0.16) ?? baseColor);
    final Color trayEnd = isDark
        ? (Color.lerp(baseColor, Colors.white, 0.05) ?? baseColor)
        : (Color.lerp(baseColor, Colors.white, 0.85) ?? baseColor);

    return SizedBox(
      width: boardSize,
      height: boardSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: boardSize,
            height: boardSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [trayStart, trayEnd],
              ),
              border: Border.all(
                color: hasHabits
                    ? primaryColor.withValues(alpha: isDark ? 0.28 : 0.20)
                    : theme.colorScheme.onSurface.withValues(alpha: 0.08),
                width: 1.0,
              ),
              boxShadow: [
                if (!isPressed) ...AppShadows.buttonResting(isDark: isDark),
                if (hasHabits)
                  BoxShadow(
                    color: primaryColor.withValues(
                      alpha: isDark ? 0.18 : 0.10,
                    ),
                    blurRadius: 9,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (row) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: row < 2 ? tileGap : 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (col) {
                        final int index = row * 3 + col;
                        final bool isLit = index < litCount;
                        final bool isCompletedTile =
                            doneCount == null ? isLit : index < doneCount!;

                        final double t = index / 8.0;
                        final Color tileColor = Color.lerp(
                              primaryColor,
                              secondaryColor,
                              t,
                            ) ??
                            primaryColor;

                        return Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: col < 2 ? tileGap : 0,
                          ),
                          child: AnimatedContainer(
                            duration: Duration(
                              milliseconds: 180 + (index * 24),
                            ),
                            curve: Curves.easeOutCubic,
                            width: tileSize,
                            height: tileSize,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3.5),
                              gradient: isLit && isCompletedTile
                                  ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color.lerp(
                                              tileColor,
                                              Colors.white,
                                              isDark ? 0.18 : 0.22,
                                            ) ??
                                            tileColor,
                                        tileColor,
                                      ],
                                    )
                                  : null,
                              color: !isLit
                                  ? (isDark
                                      ? Colors.black.withValues(alpha: 0.26)
                                      : const Color(0xFFA3B1C6)
                                          .withValues(alpha: 0.28))
                                  : (!isCompletedTile
                                      ? tileColor.withValues(
                                          alpha: isDark ? 0.28 : 0.22,
                                        )
                                      : null),
                              border: Border.all(
                                color: isLit
                                    ? (isCompletedTile
                                        ? Colors.white.withValues(
                                            alpha: isDark ? 0.22 : 0.45,
                                          )
                                        : tileColor.withValues(
                                            alpha: isDark ? 0.70 : 0.60,
                                          ))
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.04)
                                        : Colors.white.withValues(alpha: 0.50)),
                                width: isLit && !isCompletedTile ? 1.0 : 0.6,
                              ),
                              boxShadow: isLit && isCompletedTile
                                  ? [
                                      BoxShadow(
                                        color: tileColor.withValues(
                                          alpha: isDark ? 0.45 : 0.30,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),
            ),
          ),

          // Small "+" indicator badge when user has more than 9 habits
          if (hasOverflow)
            PositionedDirectional(
              top: -4,
              end: -4,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [primaryColor, secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: baseColor,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.4),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '+',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
