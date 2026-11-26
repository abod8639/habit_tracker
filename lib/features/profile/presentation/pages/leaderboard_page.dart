import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/page_entrance_transition.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/stats_neumorphic_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../providers/profile_providers.dart';
import '../widgets/duels_section_card.dart';
import '../widgets/leaderboard_section_card.dart';
import '../widgets/league_progress_card.dart';
import '../widgets/profile_celebration_helper.dart';

class LeaderboardPage extends ConsumerStatefulWidget {
  const LeaderboardPage({super.key});

  @override
  ConsumerState<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends ConsumerState<LeaderboardPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();
  bool _hasPlayedEntrance = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
  }

  @override
  void dispose() {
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

  Future<void> _navigateToLogin() async {
    final settingsStorage = ref.read(settingsStorageServiceProvider);
    await settingsStorage.setSkippedLogin(false);
    if (mounted) {
      context.go(AppRoutes.login);
    }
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
      profileNotifierProvider.select((s) => s.value?.bundle != null),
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
              MySliverAppBar(title: l10n.leaderboardPageTitle),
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
              else if (hasBundle)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _LeaderboardHeaderSlots(
                        animationController: _animationController,
                      ),
                      const SizedBox(height: 16),
                      _LeaderboardCardSlot(
                        animationController: _animationController,
                        onSignInTap: _navigateToLogin,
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

class _LeaderboardHeaderSlots extends ConsumerWidget {
  final AnimationController animationController;

  const _LeaderboardHeaderSlots({required this.animationController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.profile),
    );
    final nextRival = ref.watch(
      profileNotifierProvider.select((s) => s.value?.nextWeeklyRival),
    );
    final duels = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.duels ?? const []),
    );
    if (profile == null) return const SizedBox.shrink();

    final hasVisibleDuels = duels.any(
      (d) => d.duel.status != DuelStatus.declined,
    );

    return Column(
      children: [
        PageEntranceTransition(
          animationController: animationController,
          index: 0,
          child: LeagueProgressCard(
            profile: profile,
            nextRival: nextRival,
          ),
        ),
        if (hasVisibleDuels) ...[
          const SizedBox(height: 16),
          PageEntranceTransition(
            animationController: animationController,
            index: 1,
            child: DuelsSectionCard(
              duels: duels,
              currentUid: profile.uid,
              onRespondDuel: (duelId, accept) => ref
                  .read(profileNotifierProvider.notifier)
                  .respondToDuel(duelId: duelId, accept: accept),
            ),
          ),
        ],
      ],
    );
  }
}

class _LeaderboardCardSlot extends ConsumerWidget {
  final AnimationController animationController;
  final VoidCallback onSignInTap;

  const _LeaderboardCardSlot({
    required this.animationController,
    required this.onSignInTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProfileBundleEntity? bundle = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle),
    );
    final int selectedTab = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.selectedLeaderboardTab ?? 0,
      ),
    );
    final topTen = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.topTenLeaderboard ?? const [],
      ),
    );
    final outsideTopTen = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.currentUserOutsideTopTen,
      ),
    );
    if (bundle == null) return const SizedBox.shrink();

    return PageEntranceTransition(
      animationController: animationController,
      index: 2,
      child: LeaderboardSectionCard(
        entries: topTen,
        friends: bundle.rivalsLeaderboard
            .where((e) => !e.isCurrentUser)
            .toList(),
        currentUserOutsideTopTen: outsideTopTen,
        selectedTab: selectedTab,
        onTabChanged: (index) => ref
            .read(profileNotifierProvider.notifier)
            .selectLeaderboardTab(index),
        isGuest: bundle.profile.isGuest,
        isCloudSynced: bundle.isCloudSynced,
        onSignInTap: onSignInTap,
        currentUserProfile: bundle.profile,
        cheeredTodayUids: bundle.cheeredTodayUids,
        rivalUids: bundle.rivalsLeaderboard.map((e) => e.uid).toSet(),
        duels: bundle.duels,
        friendRequests: bundle.friendRequests,
        onAddRivalByCode: (code) => ref
            .read(profileNotifierProvider.notifier)
            .addRivalByCodeWithError(code),
        onAddRivalByUid: (uid) =>
            ref.read(profileNotifierProvider.notifier).addRivalByUid(uid),
        onRemoveRival: (uid) =>
            ref.read(profileNotifierProvider.notifier).removeRival(uid),
        onSendCheer: (uid) =>
            ref.read(profileNotifierProvider.notifier).sendCheer(uid),
        onChallengeDuel: (uid, name) => ref
            .read(profileNotifierProvider.notifier)
            .createDuel(opponentUid: uid, opponentName: name),
        onSendFriendRequest: (code) => ref
            .read(profileNotifierProvider.notifier)
            .sendFriendRequestWithError(code),
        onRespondToFriendRequest: (reqId, accept) => ref
            .read(profileNotifierProvider.notifier)
            .respondToFriendRequest(requestId: reqId, accept: accept),
        onCancelFriendRequest: (reqId) => ref
            .read(profileNotifierProvider.notifier)
            .cancelFriendRequest(reqId),
      ),
    );
  }
}
