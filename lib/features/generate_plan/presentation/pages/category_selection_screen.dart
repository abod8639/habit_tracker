import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/components/page_entrance_transition.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/generated/l10n.dart';
import '../../domain/entities/category_entity.dart';
import '../providers/plan_generator_providers.dart';
import '../widgets/category_card.dart';
import '../widgets/neu_surface.dart';

class CategorySelectionScreen extends ConsumerWidget {
  const CategorySelectionScreen({super.key});

  void _selectAndNavigate(
    BuildContext context,
    WidgetRef ref,
    PlanCategory category,
  ) {
    ref.read(planGeneratorNotifierProvider.notifier).selectCategory(category);
    context.push(AppRoutes.questionnaire);
  }

  void _pickMysteryCategory(BuildContext context, WidgetRef ref) {
    final random = Random();
    final categories = PlanCategory.values;
    final picked = categories[random.nextInt(categories.length)];
    _selectAndNavigate(context, ref, picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final textScale = MediaQuery.textScalerOf(
      context,
    ).scale(1.0).clamp(1.0, 1.35);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          MySliverAppBar(title: S.current.generatePlan),

          // ── Hero Header & Step Indicator ────────────────────────────────
          SliverToBoxAdapter(
            child: PageEntranceTransition(
              index: 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: NeuChip(
                            icon: Icons.auto_awesome_rounded,
                            color: colorScheme.primary,
                            label: isArabic
                                ? 'خطة شخصية مبنية على إجاباتك'
                                : 'A personal plan built from your answers',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: AppRadius.pillRadius,
                            color: colorScheme.primary.withValues(
                              alpha: isDark ? 0.16 : 0.10,
                            ),
                            border: Border.all(
                              color: colorScheme.primary.withValues(
                                alpha: isDark ? 0.28 : 0.18,
                              ),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            isArabic ? '1 / 3' : 'Step 1/3',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Call to Quest Title
                    Text(
                      isArabic
                          ? 'اختر مسار تحولك القادم'
                          : S.current.generatePlanTitle,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                        letterSpacing: -0.3,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Quest Subtitle
                    Text(
                      isArabic
                          ? 'خطة مبنية على دوافعك الذاتية؛ نصمم لك 3-4 عادات متوازنة تضمن الاستمرار بدون إجهاد قوة الإرادة.'
                          : S.current.generatePlanSubtitle,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: colorScheme.onSurface.withValues(alpha: 0.68),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Responsive Category Grid ────────────────────────────────────
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.crossAxisExtent;
              final crossAxisCount = width >= 620 ? 4 : 2;
              final double cardHeight = (width < 380 ? 228.0 : 220.0) *
                  (1.0 + (textScale - 1.0) * 0.45);

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    mainAxisExtent: cardHeight,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final category = PlanCategory.values[index];
                    return PageEntranceTransition(
                      index: index + 1,
                      child: CategoryCard(
                        category: category,
                        questionCount: ref
                            .read(getQuestionsUseCaseProvider)(category)
                            .length,
                        onTap: () => _selectAndNavigate(context, ref, category),
                      ),
                    );
                  }, childCount: PlanCategory.values.length),
                ),
              );
            },
          ),

          // ── Mystery Quest Picker (CD7: Unpredictability & Curiosity) ────
          SliverToBoxAdapter(
            child: SafeArea(
              top: false,
              child: PageEntranceTransition(
                index: PlanCategory.values.length + 1,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
                  child: NeuSurface(
                    onTap: () => _pickMysteryCategory(context, ref),
                    accentColor: colorScheme.primary,
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: AppRadius.cardRadius,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(
                            color: colorScheme.primary.withValues(
                              alpha: isDark ? 0.24 : 0.14,
                            ),
                            width: 1,
                          ),
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                            colors: [
                              colorScheme.primary.withValues(
                                alpha: isDark ? 0.10 : 0.05,
                              ),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              NeuOrb(
                                size: 46,
                                svgPath: 'assets/svg/dice.svg',
                                preserveSvgColors: true,
                                depth: NeuDepth.inset,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isArabic
                                          ? 'لست متأكداً من أين تبدأ؟'
                                          : 'Not sure where to begin?',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      isArabic
                                          ? 'دع التطبيق يختار لك مسار البداية'
                                          : 'Let the app pick a starting path for you',
                                      style: TextStyle(
                                        fontSize: 11.8,
                                        color: colorScheme.onSurface.withValues(
                                          alpha: 0.68,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colorScheme.primary.withValues(
                                    alpha: isDark ? 0.20 : 0.12,
                                  ),
                                ),
                                child: Icon(
                                  isArabic
                                      ? Icons.arrow_back_ios_new_rounded
                                      : Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
