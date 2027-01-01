import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/components/build_loading_screen.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/components/network_guard_wrapper.dart';
import 'package:habit_tracker/core/components/page_entrance_transition.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../providers/profile_providers.dart';
import '../widgets/duels_section_card.dart';
import '../widgets/friend_requests_sheet.dart';
import '../widgets/leaderboard/arena_hero_card.dart';
import '../widgets/leaderboard/arena_motivators_card.dart';
import '../widgets/leaderboard_section_card.dart';
import '../widgets/league_progress_card.dart';
import '../widgets/dialogs/add_rival_dialog.dart';
import '../widgets/profile_celebration_helper.dart';
import '../widgets/profile_customization_sheet.dart';
import '../widgets/share_profile_card_dialog.dart';
import '../widgets/social_alert_helper.dart';

class LeaderboardPage extends ConsumerStatefulWidget {
  final int? initialTab;
  final bool openFriendRequestsOnStart;
  final bool scrollToDuelsOnStart;
  final String? highlightDuelId;

  const LeaderboardPage({
    super.key,
    this.initialTab,
    this.openFriendRequestsOnStart = false,
    this.scrollToDuelsOnStart = false,
    this.highlightDuelId,
  });

  @override
  ConsumerState<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends ConsumerState<LeaderboardPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();
  final ClickThrottler _actionThrottler = ClickThrottler();
  final GlobalKey _duelsSectionKey = GlobalKey();
  bool _hasPlayedEntrance = false;
  bool _didHandleInitialAction = false;
  String? _activeHighlightedDuelId;
  Timer? _highlightClearTimer;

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
    _highlightClearTimer?.cancel();
    _actionThrottler.dispose();
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleInitialActionIfNeeded(ProfileBundleEntity bundle) {
    if (_didHandleInitialAction) return;
    final hasAction =
        widget.initialTab != null ||
        widget.openFriendRequestsOnStart ||
        widget.scrollToDuelsOnStart;
    if (!hasAction) {
      _didHandleInitialAction = true;
      return;
    }
    _didHandleInitialAction = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(profileNotifierProvider.notifier);

      if (widget.initialTab != null) {
        notifier.selectLeaderboardTab(widget.initialTab!.clamp(0, 3));
      }

      if (widget.openFriendRequestsOnStart && !bundle.profile.isGuest) {
        notifier.selectLeaderboardTab(3);
        final currentBundle =
            ref.read(profileNotifierProvider).value?.bundle ?? bundle;
        final currentFriends = currentBundle.rivalsLeaderboard
            .where((e) => !e.isCurrentUser)
            .toList();
        unawaited(
          FriendRequestsSheet.show(
            context,
            friends: currentFriends,
            requests: currentBundle.friendRequests,
            currentUid: currentBundle.profile.uid,
            initialTab: 1,
            onRespond: (reqId, accept) => notifier.respondToFriendRequest(
              requestId: reqId,
              accept: accept,
            ),
            onCancel: (reqId) => notifier.cancelFriendRequest(reqId),
            onRemoveFriend: (uid) => notifier.removeRival(uid),
            onAddFriendTap: () {
              Navigator.of(context).pop();
              unawaited(
                AddRivalDialog.show(
                  context,
                  onAdd: (code) => notifier.sendFriendRequestWithError(code),
                ),
              );
            },
          ),
        );
      } else if (widget.scrollToDuelsOnStart) {
        if (widget.highlightDuelId != null &&
            widget.highlightDuelId!.isNotEmpty) {
          setState(() => _activeHighlightedDuelId = widget.highlightDuelId);
          _highlightClearTimer?.cancel();
          _highlightClearTimer = Timer(const Duration(seconds: 2), () {
            if (mounted) {
              setState(() => _activeHighlightedDuelId = null);
            }
          });
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final duelsContext = _duelsSectionKey.currentContext;
          if (duelsContext != null) {
            unawaited(
              Scrollable.ensureVisible(
                duelsContext,
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                alignment: 0.15,
              ),
            );
          }
        });
      }
    });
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
    await _actionThrottler.runAsync(() async {
      final settingsStorage = ref.read(settingsStorageServiceProvider);
      await settingsStorage.setSkippedLogin(false);
      if (mounted) {
        context.go(AppRoutes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);

    ProfileCelebrationHelper.attach(ref, context);
    SocialAlertHelper.attach(ref, context);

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
    final bool isGuest = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.bundle?.profile.isGuest ?? true,
      ),
    );

    if (hasBundle) {
      _triggerEntranceOnce();
      final currentBundle = ref.read(profileNotifierProvider).value?.bundle;
      if (currentBundle != null) {
        _handleInitialActionIfNeeded(currentBundle);
      }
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
                        onRetry: () => _actionThrottler.runAsync(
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
                      NetworkGuardWrapper(
                        requiresInternet: !isGuest,
                        hasCachedData: true,
                        onRetry: () => ref
                            .read(profileNotifierProvider.notifier)
                            .refreshProfile(),
                        child: Column(
                          children: [
                            _LeaderboardHeaderSlots(
                              animationController: _animationController,
                              duelsSectionKey: _duelsSectionKey,
                              highlightedDuelId: _activeHighlightedDuelId,
                            ),
                            const SizedBox(height: 16),
                            _LeaderboardCardSlot(
                              animationController: _animationController,
                              onSignInTap: _navigateToLogin,
                            ),
                          ],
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

class _LeaderboardHeaderSlots extends ConsumerWidget {
  final AnimationController animationController;
  final GlobalKey duelsSectionKey;
  final String? highlightedDuelId;

  const _LeaderboardHeaderSlots({
    required this.animationController,
    required this.duelsSectionKey,
    this.highlightedDuelId,
  });

  Future<void> _openCustomize(
    BuildContext context,
    WidgetRef ref,
    UserProfileEntity profile,
  ) async {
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

    if (saved == true && context.mounted) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(savedMsg),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  LeaderboardEntryEntity? _resolveSuggestedOpponent(
    ProfileBundleEntity bundle,
    NextRivalChallenge? nextRival,
  ) {
    if (nextRival != null && !nextRival.rival.isCurrentUser) {
      return nextRival.rival;
    }
    for (final entry in bundle.rivalsLeaderboard) {
      if (!entry.isCurrentUser) return entry;
    }
    for (final entry in bundle.weeklyLeaderboard) {
      if (!entry.isCurrentUser) return entry;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle),
    );
    final nextRival = ref.watch(
      profileNotifierProvider.select((s) => s.value?.nextWeeklyRival),
    );
    if (bundle == null) return const SizedBox.shrink();

    final profile = bundle.profile;
    final duels = bundle.duels;
    final hasVisibleDuels = duels.any(
      (d) => d.duel.status != DuelStatus.declined,
    );
    final suggestedOpponent = _resolveSuggestedOpponent(bundle, nextRival);

    return Column(
      children: [
        PageEntranceTransition(
          animationController: animationController,
          index: 0,
          child: ArenaHeroCard(
            profile: profile,
            onShareTap: () => ShareProfileCardDialog.show(context, profile),
            onCustomizeTap: () => _openCustomize(context, ref, profile),
          ),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 1,
          child: ArenaMotivatorsCard(
            profile: profile,
            hasActiveDuels: hasVisibleDuels,
            suggestedOpponent: suggestedOpponent,
            onChallengeDuel: (uid, name) async {
              final ok = await ref
                  .read(profileNotifierProvider.notifier)
                  .createDuel(opponentUid: uid, opponentName: name);
              if (ok && context.mounted) {
                final l10n = S.of(context);
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.duelSentSuccess),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
              return ok;
            },
          ),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 2,
          child: LeagueProgressCard(
            profile: profile,
            nextRival: nextRival,
          ),
        ),
        if (hasVisibleDuels) ...[
          const SizedBox(height: 16),
          PageEntranceTransition(
            animationController: animationController,
            index: 3,
            child: DuelsSectionCard(
              key: duelsSectionKey,
              duels: duels,
              currentUid: profile.uid,
              highlightedDuelId: highlightedDuelId,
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
      index: 4,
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
