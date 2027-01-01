import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/components/my_drawer.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:habit_tracker/features/home/presentation/dialogs/habit_dialogs.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_state.dart';
import 'package:habit_tracker/features/home/presentation/widget/drawer_menu_button.dart';
import 'package:habit_tracker/features/home/presentation/widget/expanded_checkbox_list.dart';
import 'package:habit_tracker/features/home/presentation/widget/habit_list_skeleton.dart';
import 'package:habit_tracker/features/home/presentation/widget/monthly_summary.dart';
import 'package:habit_tracker/features/home/presentation/widget/my_fab.dart';
import 'package:habit_tracker/features/home/presentation/widget/no_habits_yet.dart';
import 'package:habit_tracker/features/profile/presentation/providers/profile_providers.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/profile_celebration_helper.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/social_alert_helper.dart';

class Tablet extends ConsumerWidget {
  const Tablet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ProfileCelebrationHelper.attach(ref, context);
    SocialAlertHelper.attach(ref, context);

    // Listen for failures and show floating SnackBar with retry
    ref.listen<Failure?>(
      habitNotifierProvider.select((s) => s.activeFailure),
      (previous, next) {
        if (next != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text(next.toMessage()),
              backgroundColor: Theme.of(context).colorScheme.error,
              action: SnackBarAction(
                label: S.of(context).retry,
                textColor: Theme.of(context).colorScheme.onError,
                onPressed: () {
                  ref.read(habitNotifierProvider.notifier).retry();
                },
              ),
              duration: const Duration(seconds: 4),
            ),
          );
          ref.read(habitNotifierProvider.notifier).clearActiveFailure();
        }
      },
    );

    final pendingFriendRequestsCount = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.pendingIncomingFriendRequestsCount ?? 0,
      ),
    );
    final pendingDuelsCount = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.pendingIncomingDuelsCount ?? 0,
      ),
    );
    final asyncHabit = ref.watch(asyncHabitProvider);

    return Scaffold(
      drawer: MyDrawer(
        pendingFriendRequestsCount: pendingFriendRequestsCount,
        pendingDuelsCount: pendingDuelsCount,
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Hero(
        tag: 'ai_button',
        child: MyfloatingActionButton(
          onPressed: () => HabitDialogs.showAdd(context, ref: ref),
        ),
      ),
      body: asyncHabit.when(
        loading: () => _buildContent(
          context,
          ref,
          const HabitState(),
          isLoading: true,
        ),
        error: (error, stackTrace) => ErrorView(
          errorMessage: error is Failure ? error.toMessage() : error.toString(),
          onRetry: () => ref.read(habitNotifierProvider.notifier).retry(),
        ),
        data: (habitState) => _buildContent(
          context,
          ref,
          habitState,
          isLoading: false,
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    HabitState habitState, {
    required bool isLoading,
  }) {
    final datasets = habitState.heatmapDateSet;

    return Stack(
      children: [
        Row(
          children: [
            // Middle: Monthly Summary
            Expanded(
              flex: ResponsiveUtils.isDesktop(context) ? 8 : 9,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Padding(
                  key: const ValueKey<String>('heatmap'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: MonthlySummary(
                    datasets: Map<DateTime, int>.from(datasets),
                    isLoading: isLoading,
                  ),
                ),
              ),
            ),

            Expanded(
              flex: ResponsiveUtils.isDesktop(context) ? 9 : 13,
              child: isLoading
                  ? const Padding(
                      padding: EdgeInsets.only(top: 40.0),
                      child: HabitListSkeleton(),
                    )
                  : habitState.habits.isEmpty
                  ? const NoHabitsYet()
                  : const CheckboxList(),
            ),
          ],
        ),
        if (!ResponsiveUtils.isDesktop(context))
          const PositionedDirectional(
            top: 10,
            start: 10,
            child: DrawerMenuButton(),
          ),
      ],
    );
  }
}
