import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/page_entrance_transition.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../providers/profile_providers.dart';
import '../widgets/badges_section_card.dart';
import '../widgets/profile_celebration_helper.dart';
import '../widgets/profile_customization_sheet.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_skeleton_loader.dart';
import '../widgets/profile_ui_helpers.dart';
import '../widgets/share_profile_card_dialog.dart';
import '../widgets/streak_section_card.dart';
import '../widgets/weekly_quests_card.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();
  final ClickThrottler _customizeThrottler = ClickThrottler();
  final ClickThrottler _shareThrottler = ClickThrottler();
  final ClickThrottler _retryThrottler = ClickThrottler();
  bool _hasPlayedEntrance = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _customizeThrottler.dispose();
    _shareThrottler.dispose();
    _retryThrottler.dispose();
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _triggerEntranceOnce() {
    if (_hasPlayedEntrance) return;
    _hasPlayedEntrance = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _animationController.status == AnimationStatus.dismissed) {
        _animationController.forward();
      }
    });
  }

  Future<void> _showCustomizeSheet(UserProfileEntity profile) async {
    await _customizeThrottler.runAsync(() async {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final savedMsg = S.of(context).profileCustomizationSaved;

      final saved = await ProfileCustomizationSheet.show(
        context,
        profile: profile,
        onSave: ({
          String? displayName,
          String? bio,
          String? equippedTitleId,
          String? equippedFrameId,
          bool resetFrameToAuto = false,
          List<String>? pinnedBadgeIds,
          bool? isPrivate,
        }) => ref.read(profileNotifierProvider.notifier).updateCustomization(
          displayName: displayName,
          bio: bio,
          equippedTitleId: equippedTitleId,
          equippedFrameId: equippedFrameId,
          resetFrameToAuto: resetFrameToAuto,
          pinnedBadgeIds: pinnedBadgeIds,
          isPrivate: isPrivate,
        ),
      );

      if (saved == true && mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: Text(savedMsg),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);

    ProfileCelebrationHelper.attach(ref, context);

    ref.listen<Failure?>(
      profileNotifierProvider.select((s) => s.value?.activeFailure),
      (prev, nextFailure) {
        if (nextFailure != null && mounted) {
          final message = kReleaseMode
              ? l10n.somethingWentWrong
              : nextFailure.toMessage();
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: colorScheme.error,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: l10n.retry,
                textColor: colorScheme.onError,
                onPressed: () => _retryThrottler.runAsync(
                  () => ref
                      .read(profileNotifierProvider.notifier)
                      .refreshProfile(),
                ),
              ),
            ),
          );
          ref.read(profileNotifierProvider.notifier).clearActiveFailure();
        }
      },
    );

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
    final bool hasBundle = ref.watch(
      profileNotifierProvider.select((asyncVal) => asyncVal.value?.bundle != null),
    );

    if (hasBundle) {
      _triggerEntranceOnce();
    }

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
              MySliverAppBar(title: l10n.profilePageTitle),
              if (isInitialLoading)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverToBoxAdapter(child: ProfileSkeletonLoader()),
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
                      final errorText = kReleaseMode
                          ? l10n.somethingWentWrong
                          : (activeFailure?.toMessage() ??
                                l10n.unexpectedError);
                      return ErrorView(
                        asCard: false,
                        errorMessage: errorText,
                        onRetry: () => _retryThrottler.runAsync(
                          () => ref
                              .read(profileNotifierProvider.notifier)
                              .refreshProfile(),
                        ),
                      );
                    },
                  ),
                )
              else if (hasBundle)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _ProfileHeaderSlot(
                        animationController: _animationController,
                        onCustomizeTap: _showCustomizeSheet,
                        onShareTap: (profile) => _shareThrottler.run(
                          () => ShareProfileCardDialog.show(context, profile),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _ProfilePersonalJourneySection(
                        animationController: _animationController,
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderSlot extends ConsumerWidget {
  final AnimationController animationController;
  final Future<void> Function(UserProfileEntity profile) onCustomizeTap;
  final void Function(UserProfileEntity profile) onShareTap;

  const _ProfileHeaderSlot({
    required this.animationController,
    required this.onCustomizeTap,
    required this.onShareTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.profile),
    );
    if (profile == null) return const SizedBox.shrink();

    return PageEntranceTransition(
      animationController: animationController,
      index: 0,
      child: ProfileHeaderCard(
        profile: profile,
        onCustomizeTap: () => onCustomizeTap(profile),
        onShareTap: () => onShareTap(profile),
      ),
    );
  }
}

class _ProfilePersonalJourneySection extends ConsumerWidget {
  final AnimationController animationController;

  const _ProfilePersonalJourneySection({required this.animationController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.profile),
    );
    final duels = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.duels ?? const []),
    );
    if (profile == null) return const SizedBox.shrink();

    final activeDuelsCount = duels
        .where((d) => d.duel.status != DuelStatus.declined)
        .length;

    return Column(
      children: [
        PageEntranceTransition(
          animationController: animationController,
          index: 1,
          child: _ArenaShortcutCard(
            profile: profile,
            activeDuelsCount: activeDuelsCount,
            onTap: () => context.push(AppRoutes.leaderboard),
          ),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 2,
          child: WeeklyQuestsCard(quests: profile.weeklyQuests),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 3,
          child: StreakSectionCard(
            currentStreak: profile.currentStreak,
            bestStreak: profile.bestStreak,
            milestones: profile.streakMilestones,
          ),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 4,
          child: BadgesSectionCard(badges: profile.badges),
        ),
      ],
    );
  }
}

class _ArenaShortcutCard extends StatelessWidget {
  final UserProfileEntity profile;
  final int activeDuelsCount;
  final VoidCallback onTap;

  const _ArenaShortcutCard({
    required this.profile,
    required this.activeDuelsCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final rankLabel = profile.weeklyRank != null ? '#${profile.weeklyRank}' : '-';

    return NeuSurface(
      depth: NeuDepth.raised,
      onTap: onTap.throttle(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: AppRadius.cardRadius,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: leagueMeta.color.withValues(alpha: isDark ? 0.20 : 0.12),
              border: Border.all(
                color: leagueMeta.color.withValues(alpha: 0.42),
                width: 1.1,
              ),
              boxShadow: AppShadows.dotIndicator(isDark: isDark),
            ),
            child: SvgPicture.asset(leagueMeta.svgPath),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.leaderboardPageTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${leagueMeta.title} • $rankLabel • ${profile.weeklyXp} XP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (activeDuelsCount > 0) ...[
            const SizedBox(width: 8),
            NeuChip(
              label: '$activeDuelsCount',
              icon: Icons.sports_mma_rounded,
              color: leagueMeta.color,
            ),
          ],
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 15,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
