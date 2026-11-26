import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/stats_neumorphic_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_ui_helpers.dart';
import '../widgets/streak_section_card.dart';

/// Dedicated Reddit-inspired Streak Journey page displaying:
/// - Hero streak counter + flame SVG + 5-day connected timeline strip
/// - 2-column grid with mysterious next silhouette, gold-rimmed cosmic unlocks,
///   and shrouded future milestones.
class StreakJourneyPage extends ConsumerStatefulWidget {
  const StreakJourneyPage({super.key});

  @override
  ConsumerState<StreakJourneyPage> createState() => _StreakJourneyPageState();
}

class _StreakJourneyPageState extends ConsumerState<StreakJourneyPage> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);

    final bool isInitialLoading = ref.watch(
      profileNotifierProvider.select((asyncVal) {
        final state = asyncVal.value;
        return state?.bundle == null &&
            (asyncVal.isLoading || (state?.isLoading ?? false));
      }),
    );
    final bool isFatalError = ref.watch(
      profileNotifierProvider.select((asyncVal) {
        final state = asyncVal.value;
        return state?.bundle == null &&
            (asyncVal.hasError || (state?.hasError ?? false));
      }),
    );
    final profile = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.profile),
    );

    return KeyboardListener(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: (KeyEvent event) => AppKeyboardShortcuts.handlePageKey(event),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: RefreshIndicator(
          onRefresh: () =>
              ref.read(profileNotifierProvider.notifier).refreshProfile(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              MySliverAppBar(title: l10n.streakPageTitle),
              if (isInitialLoading)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: StatsNeumorphicTheme.wellDecoration(
                        context,
                        borderRadius: AppRadius.dialog,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.8,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                )
              else if (isFatalError)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Consumer(
                    builder: (context, ref, _) {
                      final activeFailure = ref.watch(
                        profileNotifierProvider.select(
                          (s) => s.value?.activeFailure,
                        ),
                      );
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 56,
                                color: colorScheme.error,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                kReleaseMode
                                    ? l10n.somethingWentWrong
                                    : (activeFailure?.toMessage() ??
                                          l10n.unexpectedError),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 20),
                              NeumorphicButton(
                                text: l10n.retry,
                                width: 160,
                                height: 48,
                                onPressed: () => ref
                                    .read(profileNotifierProvider.notifier)
                                    .refreshProfile(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              else if (profile != null) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: _HeroStreakHeader(
                      currentStreak: profile.currentStreak,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  sliver: _StreakGridSliver(
                    items: StreakSectionCard.buildOrderedStreakItems(
                      profile.streakMilestones,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 36)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStreakHeader extends StatelessWidget {
  final int currentStreak;

  const _HeroStreakHeader({required this.currentStreak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const Color flameAmber = Color(0xFFFF8F00);

    // Build 5-day sliding window centered around currentStreak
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
              Text(
                '$currentStreak',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.onSurface,
                  height: 1.0,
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

          // 5-Step Connected Timeline Strip (Reddit style)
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
                    // Background track connecting circles
                    Positioned(
                      top: 19,
                      left: stepWidth / 2,
                      right: stepWidth / 2,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.pillRadius,
                          color: ThemeUtils.debossedSurfaceColor(
                            theme.cardColor,
                            isDark,
                          ),
                        ),
                      ),
                    ),
                    // Active glowing amber connector bar
                    if (litRatio > 0)
                      PositionedDirectional(
                        top: 19,
                        start: stepWidth / 2,
                        width: barSpan * litRatio,
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: AppRadius.pillRadius,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFFF6D00)],
                            ),
                          ),
                        ),
                      ),
                    // 5 Flame Nodes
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
                                              : theme.colorScheme.onSurfaceVariant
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
                                              Color(0xFFFFB300),
                                              Color(0xFFFF6D00),
                                            ],
                                          )
                                        : null,
                                    color: isLit
                                        ? null
                                        : ThemeUtils.debossedSurfaceColor(
                                            theme.cardColor,
                                            isDark,
                                          ),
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

class _StreakGridSliver extends StatelessWidget {
  final List<StreakDisplayItem> items;

  const _StreakGridSliver({required this.items});

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 18,
        childAspectRatio: 0.80,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = items[index];
          return _StreakGridTile(
            item: item,
            onTap: () =>
                StreakSectionCard.showStreakMilestoneDialog(context, item),
          );
        },
        childCount: items.length,
      ),
    );
  }
}

class _StreakGridTile extends StatelessWidget {
  final StreakDisplayItem item;
  final VoidCallback onTap;

  const _StreakGridTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final milestone = item.milestone;
    final meta = ProfileUiHelpers.badgeMeta(context, milestone.id);
    const Color flameOrange = Color(0xFFFF5722);

    final String title = item.isSecretDistant
        ? l10n.streakMysteryTitle
        : meta.title;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RedditStreakMedallion(
            svgPath: meta.svgPath,
            size: 112,
            isUnlocked: milestone.isUnlocked,
            isNextTarget: item.isNextTarget,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: milestone.isUnlocked || item.isNextTarget
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          if (milestone.isUnlocked && milestone.unlockedAt != null)
            Text(
              StreakSectionCard.formatShortDate(milestone.unlockedAt!),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else if (item.isNextTarget) ...[
            Text(
              l10n.streakDaysProgress(
                milestone.currentValue,
                milestone.targetValue,
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: NeumorphicProgressBar(
                value: milestone.progress,
                height: 6,
                accentColor: flameOrange,
              ),
            ),
          ] else
            Text(
              '???',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.7,
                ),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
        ],
      ),
    );
  }
}
