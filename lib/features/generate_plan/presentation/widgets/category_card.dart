import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import '../../domain/entities/category_entity.dart';
import 'neu_surface.dart';

/// Tactile Neumorphic category tile featuring a soft category-tinted glow,
/// glowing hero icon orb, archetype identity chip, and clear tap affordance.
class CategoryCard extends StatelessWidget {
  final PlanCategory category;
  final int questionCount;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.questionCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final color = category.color;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return NeuSurface(
      onTap: onTap,
      accentColor: color,
      borderRadius: AppRadius.cardRadius,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: AppRadius.cardRadius,
        child: Stack(
          children: [
            // ── Subtle category-tinted corner ambient glow ────────────────
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(
                    color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                    width: 1,
                  ),
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.55),
                    radius: 0.95,
                    colors: [
                      color.withValues(alpha: isDark ? 0.16 : 0.09),
                      color.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // ── Card Content ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Top: Archetype identity pill
                  NeuChip(
                    svgPath: category.badgeSvg,
                    label: category.archetypeTitle,
                    color: color,
                    fontSize: 10.5,
                  ),

                  const SizedBox(height: 12),

                  // Center: Hero Neumorphic Orb with radiant accent bloom
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                color.withValues(alpha: isDark ? 0.32 : 0.18),
                                color.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: AppShadows.bloom(
                              color: color,
                              isDark: isDark,
                              blur: 14,
                              spread: 0,
                              offset: const Offset(0, 3),
                            ),
                          ),
                          child: NeuOrb(
                            size: 54,
                            svgPath: category.badgeSvg,
                            preserveSvgColors: true,
                            color: color,
                            glow: true,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Category Title
                  Text(
                    category.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.2,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Quest Tagline
                  Expanded(
                    child: Center(
                      child: Text(
                        category.questTagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.2,
                          color: colorScheme.onSurface.withValues(alpha: 0.68),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Bottom: Question count badge + directional action cue
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.pillRadius,
                      color: color.withValues(alpha: isDark ? 0.16 : 0.09),
                      border: Border.all(
                        color: color.withValues(alpha: isDark ? 0.28 : 0.18),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.quiz_outlined, size: 12, color: color),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            isArabic
                                ? '$questionCount أسئلة • دقيقة'
                                : '$questionCount Qs • ~1m',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withValues(
                              alpha: isDark ? 0.26 : 0.16,
                            ),
                          ),
                          child: Icon(
                            isArabic
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            size: 10,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
