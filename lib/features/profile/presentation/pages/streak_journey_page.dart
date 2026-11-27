import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/components/build_loading_screen.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/profile_providers.dart';
import '../widgets/streak_grid_sliver.dart';
import '../widgets/streak_hero_header.dart';
import '../widgets/streak_section_card.dart';

/// Dedicated Streak Journey page displaying:
/// - Hero streak counter + flame SVG + 5-day connected timeline strip
/// - Responsive grid with next silhouette, gold-rimmed cosmic unlocks,
///   and shrouded future milestones.
class StreakJourneyPage extends ConsumerStatefulWidget {
  const StreakJourneyPage({super.key});

  @override
  ConsumerState<StreakJourneyPage> createState() => _StreakJourneyPageState();
}

class _StreakJourneyPageState extends ConsumerState<StreakJourneyPage> {
  final FocusNode _focusNode = FocusNode();
  final ClickThrottler _retryThrottler = ClickThrottler();

  @override
  void dispose() {
    _retryThrottler.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                  child: buildLoadingScreen(),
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
                      return ErrorView(
                        asCard: false,
                        errorMessage: kReleaseMode
                            ? l10n.somethingWentWrong
                            : (activeFailure?.toMessage() ??
                                  l10n.unexpectedError),
                        onRetry: () => _retryThrottler.runAsync(
                          () => ref
                              .read(profileNotifierProvider.notifier)
                              .refreshProfile(),
                        ),
                      );
                    },
                  ),
                )
              else if (profile != null) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: StreakHeroHeader(
                      currentStreak: profile.currentStreak,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  sliver: StreakGridSliver(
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
