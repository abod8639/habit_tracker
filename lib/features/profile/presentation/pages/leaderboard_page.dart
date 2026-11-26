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
import '../../domain/entities/rival_duel_entity.dart';
import '../providers/profile_providers.dart';
import '../widgets/duels_section_card.dart';
import '../widgets/leaderboard_section_card.dart';
import '../widgets/league_progress_card.dart';

class LeaderboardPage extends ConsumerStatefulWidget {
  const LeaderboardPage({super.key});

  @override
  ConsumerState<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends ConsumerState<LeaderboardPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(profileNotifierProvider.notifier).refreshProfile();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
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
    final asyncVal = ref.watch(profileNotifierProvider);
    final state = asyncVal.value ?? const ProfileState();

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

    final bool isInitialLoading =
        state.bundle == null && (asyncVal.isLoading || state.isLoading);
    final bool isFatalError =
        state.bundle == null && (asyncVal.hasError || state.hasError);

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
                  child: Center(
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
                                : (state.activeFailure?.toMessage() ??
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
                  ),
                )
              else if (state.bundle != null)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      PageEntranceTransition(
                        animationController: _animationController,
                        index: 0,
                        child: LeagueProgressCard(
                          profile: state.bundle!.profile,
                          nextRival: state.nextWeeklyRival,
                        ),
                      ),
                      if (state.bundle!.duels.any(
                        (d) => d.duel.status != DuelStatus.declined,
                      )) ...[
                        const SizedBox(height: 16),
                        PageEntranceTransition(
                          animationController: _animationController,
                          index: 1,
                          child: DuelsSectionCard(
                            duels: state.bundle!.duels,
                            currentUid: state.bundle!.profile.uid,
                            onRespondDuel: (duelId, accept) => ref
                                .read(profileNotifierProvider.notifier)
                                .respondToDuel(duelId: duelId, accept: accept),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      PageEntranceTransition(
                        animationController: _animationController,
                        index: 2,
                        child: LeaderboardSectionCard(
                          entries: state.topTenLeaderboard,
                          friends: state.bundle!.rivalsLeaderboard
                              .where((e) => !e.isCurrentUser)
                              .toList(),
                          currentUserOutsideTopTen:
                              state.currentUserOutsideTopTen,
                          selectedTab: state.selectedLeaderboardTab,
                          onTabChanged: (index) => ref
                              .read(profileNotifierProvider.notifier)
                              .selectLeaderboardTab(index),
                          isGuest: state.bundle!.profile.isGuest,
                          isCloudSynced: state.bundle!.isCloudSynced,
                          onSignInTap: _navigateToLogin,
                          currentUserProfile: state.bundle!.profile,
                          cheeredTodayUids: state.bundle!.cheeredTodayUids,
                          rivalUids: state.bundle!.rivalsLeaderboard
                              .map((e) => e.uid)
                              .toSet(),
                          duels: state.bundle!.duels,
                          friendRequests: state.bundle!.friendRequests,
                          onAddRivalByCode: (code) => ref
                              .read(profileNotifierProvider.notifier)
                              .addRivalByCodeWithError(code),
                          onAddRivalByUid: (uid) => ref
                              .read(profileNotifierProvider.notifier)
                              .addRivalByUid(uid),
                          onRemoveRival: (uid) => ref
                              .read(profileNotifierProvider.notifier)
                              .removeRival(uid),
                          onSendCheer: (uid) => ref
                              .read(profileNotifierProvider.notifier)
                              .sendCheer(uid),
                          onChallengeDuel: (uid, name) => ref
                              .read(profileNotifierProvider.notifier)
                              .createDuel(
                                opponentUid: uid,
                                opponentName: name,
                              ),
                          onSendFriendRequest: (code) => ref
                              .read(profileNotifierProvider.notifier)
                              .sendFriendRequestWithError(code),
                          onRespondToFriendRequest: (reqId, accept) => ref
                              .read(profileNotifierProvider.notifier)
                              .respondToFriendRequest(
                                requestId: reqId,
                                accept: accept,
                              ),
                          onCancelFriendRequest: (reqId) => ref
                              .read(profileNotifierProvider.notifier)
                              .cancelFriendRequest(reqId),
                        ),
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
