import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/init/app_initializer.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/generated/l10n.dart';
import '../../data/datasources/profile_score_calculator.dart';
import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/rival_duel_entity.dart';
import 'profile_providers.dart';
import 'social_alert_detector.dart';

class ProfileNotifier extends AsyncNotifier<ProfileState> {
  static const Duration cloudSyncDebounce = Duration(seconds: 2);

  bool _isDisposed = false;
  Future<void>? _activeRefresh;
  bool _needsFollowUpRefresh = false;
  Timer? _cloudSyncTimer;

  String? _listeningUid;
  String? _listeningWeekKey;
  StreamSubscription<List<FriendRequestEntity>>? _friendRequestsSub;
  StreamSubscription<List<DuelEntity>>? _duelsSub;
  final Map<String, StreamSubscription<LeaderboardEntryEntity?>>
  _activeDuelOpponentSubs = {};
  final Map<String, DuelEntity> _latestActiveDuels = {};

  /// Keyed in-flight guard preventing duplicate concurrent mutations
  /// (e.g., rapid double-taps on cheer, duel, friend request, or save).
  final Set<String> _inFlightMutations = <String>{};

  bool isMutationInFlight(String key) => _inFlightMutations.contains(key);

  @override
  FutureOr<ProfileState> build() {
    _isDisposed = false;
    _needsFollowUpRefresh = false;
    _inFlightMutations.clear();

    ref.onDispose(() {
      _isDisposed = true;
      _activeRefresh = null;
      _needsFollowUpRefresh = false;
      _inFlightMutations.clear();
      _cloudSyncTimer?.cancel();
      _cloudSyncTimer = null;
      _cancelSocialSubscriptions();
    });

    // Reactively recalculate local XP, level, and badges when habits change,
    // then sync the updated public score to Firestore after a short debounce.
    ref.listen(habitNotifierProvider, (previous, next) {
      if (previous?.habits != next.habits ||
          previous?.heatmapDateSet != next.heatmapDateSet) {
        unawaited(refreshProfile(syncRemote: false));
        _scheduleCloudSync();
      }
    });

    // Re-sync when auth user signs in or out
    ref.listen(authNotifierProvider, (previous, next) {
      final prevUid = previous?.value?.currentUser?.uid;
      final nextUid = next.value?.currentUser?.uid;
      if (prevUid != nextUid) {
        _configureSocialSubscriptions(nextUid);
        unawaited(refreshProfile(syncRemote: true));
      }
    });

    final initialUid = ref.read(authNotifierProvider).value?.currentUser?.uid;
    _configureSocialSubscriptions(initialUid);

    final useCase = ref.read(getProfileBundleUseCaseProvider);
    final cached = useCase.getCached();
    if (cached != null) {
      Future<void>(() {
        if (!_isDisposed) {
          unawaited(refreshProfile(syncRemote: true));
        }
      });
      return ProfileState(bundle: cached, isLoading: false);
    }

    return _loadInitial();
  }

  Future<ProfileState> _loadInitial() async {
    final useCase = ref.read(getProfileBundleUseCaseProvider);
    final result = await useCase(syncRemote: false);
    if (!_isDisposed) {
      // Schedule cloud refresh on the event queue so build() finishes setting
      // the local bundle in state before refreshProfile reads state.value.
      Future<void>(() {
        if (!_isDisposed) {
          unawaited(refreshProfile(syncRemote: true));
        }
      });
    }
    return result.fold(
      (failure) => ProfileState(activeFailure: failure, isLoading: false),
      (bundle) => ProfileState(bundle: bundle, isLoading: false),
    );
  }

  Future<void> refreshProfile({bool syncRemote = true}) async {
    if (_isDisposed || !state.hasValue) return;
    if (_activeRefresh != null) {
      _needsFollowUpRefresh = true;
      return _activeRefresh;
    }

    final completer = Completer<void>();
    _activeRefresh = completer.future;

    try {
      final current = state.value ?? const ProfileState();
      if (current.bundle == null) {
        state = AsyncData(current.copyWith(isLoading: true, clearFailure: true));
      }

      final useCase = ref.read(getProfileBundleUseCaseProvider);
      final result = await useCase(syncRemote: syncRemote);
      if (_isDisposed) return;

      result.fold(
        (failure) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(isLoading: false, activeFailure: failure),
          );
        },
        (bundle) {
          final latest = state.value ?? const ProfileState();
          final celebration = _detectCelebration(latest.bundle, bundle);
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              clearFailure: true,
              pendingCelebration: celebration,
            ),
          );
        },
      );
    } catch (e, stack) {
      if (!_isDisposed) {
        final failure = NetworkErrorHandler.handle(e, stack);
        final latest = state.value ?? const ProfileState();
        state = AsyncData(
          latest.copyWith(isLoading: false, activeFailure: failure),
        );
      }
    } finally {
      _activeRefresh = null;
      if (!completer.isCompleted) completer.complete();
      if (_needsFollowUpRefresh && !_isDisposed) {
        _needsFollowUpRefresh = false;
        unawaited(refreshProfile(syncRemote: false));
      }
    }
  }

  void selectLeaderboardTab(int index) {
    final current = state.value;
    if (current == null || current.selectedLeaderboardTab == index) return;
    state = AsyncData(current.copyWith(selectedLeaderboardTab: index));
  }

  void _scheduleCloudSync() {
    if (_isDisposed) return;
    final user = ref.read(authNotifierProvider).value?.currentUser;
    if (user == null) return;

    _cloudSyncTimer?.cancel();
    _cloudSyncTimer = Timer(cloudSyncDebounce, () {
      if (!_isDisposed) {
        unawaited(refreshProfile(syncRemote: true));
      }
    });
  }

  void clearActiveFailure() {
    final current = state.value;
    if (current == null || !current.hasError) return;
    state = AsyncData(current.copyWith(clearFailure: true));
  }

  void clearPendingCelebration() {
    final current = state.value;
    if (current == null || current.pendingCelebration == null) return;
    state = AsyncData(current.copyWith(clearCelebration: true));
  }

  void clearPendingSocialAlert() {
    final current = state.value;
    if (current == null || current.pendingSocialAlert == null) return;
    state = AsyncData(current.copyWith(clearSocialAlert: true));
  }

  void _cancelSocialSubscriptions() {
    unawaited(_friendRequestsSub?.cancel());
    _friendRequestsSub = null;
    unawaited(_duelsSub?.cancel());
    _duelsSub = null;
    for (final sub in _activeDuelOpponentSubs.values) {
      unawaited(sub.cancel());
    }
    _activeDuelOpponentSubs.clear();
    _latestActiveDuels.clear();
    _listeningUid = null;
    _listeningWeekKey = null;
  }

  void _configureSocialSubscriptions(String? uid) {
    final cleanUid = uid?.trim();
    if (cleanUid == null || cleanUid.isEmpty || cleanUid == 'guest') {
      _cancelSocialSubscriptions();
      return;
    }

    final weekKey = ProfileScoreCalculator.weekKeyFor(DateTime.now());
    if (_listeningUid == cleanUid && _listeningWeekKey == weekKey) return;

    _cancelSocialSubscriptions();
    _listeningUid = cleanUid;
    _listeningWeekKey = weekKey;

    final repo = ref.read(profileRepositoryProvider);

    _friendRequestsSub = repo
        .watchIncomingFriendRequests(cleanUid)
        .listen(
          (incoming) => _handleIncomingFriendRequests(cleanUid, incoming),
          onError: (Object e, StackTrace stack) {
            AppLogger.warning(
              'Friend request listener error: $e',
              tag: 'ProfileNotifier',
              error: e,
              stackTrace: stack,
            );
          },
        );

    _duelsSub = repo
        .watchDuelsForUser(uid: cleanUid, weekKey: weekKey)
        .listen(
          (duels) => _handleDuelsStream(cleanUid, weekKey, duels),
          onError: (Object e, StackTrace stack) {
            AppLogger.warning(
              'Duels listener error: $e',
              tag: 'ProfileNotifier',
              error: e,
              stackTrace: stack,
            );
          },
        );
  }

  Future<void> _handleIncomingFriendRequests(
    String myUid,
    List<FriendRequestEntity> incoming,
  ) async {
    if (_isDisposed || _listeningUid != myUid) return;

    final repo = ref.read(profileRepositoryProvider);
    final currentSnapshot = repo.getSocialAlertSnapshot(myUid);
    final evaluation = SocialAlertDetector.processIncomingFriendRequests(
      current: currentSnapshot,
      myUid: myUid,
      incomingPending: incoming,
    );
    await repo.saveSocialAlertSnapshot(myUid, evaluation.nextSnapshot);
    if (_isDisposed || _listeningUid != myUid) return;

    final latest = state.value;
    if (latest?.bundle != null && latest!.bundle!.profile.uid == myUid) {
      final outgoing = latest.bundle!.friendRequests
          .where((r) => r.isOutgoingFor(myUid))
          .toList();
      final merged = [...incoming, ...outgoing];
      state = AsyncData(
        latest.copyWith(
          bundle: latest.bundle!.copyWith(friendRequests: merged),
        ),
      );
    }

    if (evaluation.alerts.isNotEmpty) {
      _dispatchSocialAlerts(evaluation.alerts);
    }
  }

  Future<void> _handleDuelsStream(
    String myUid,
    String weekKey,
    List<DuelEntity> duels,
  ) async {
    if (_isDisposed || _listeningUid != myUid) return;

    final repo = ref.read(profileRepositoryProvider);
    final currentSnapshot = repo.getSocialAlertSnapshot(myUid);
    final evaluation = SocialAlertDetector.processDuels(
      current: currentSnapshot,
      myUid: myUid,
      weekKey: weekKey,
      duels: duels,
    );
    await repo.saveSocialAlertSnapshot(myUid, evaluation.nextSnapshot);
    if (_isDisposed || _listeningUid != myUid) return;

    final latest = state.value;
    final bundle = latest?.bundle;
    final hasMembershipChange =
        bundle != null &&
        bundle.profile.uid == myUid &&
        (duels.length != bundle.duels.length ||
            duels.any((d) {
              final existing = bundle.duels
                  .where((v) => v.duel.id == d.id)
                  .firstOrNull;
              return existing == null || existing.duel.status != d.status;
            }));

    if (hasMembershipChange) {
      // Update statuses immediately so badges respond instantly, then refresh full peer profiles.
      final updatedViews = <DuelViewEntity>[
        for (final view in bundle.duels)
          if (duels.any((d) => d.id == view.duel.id))
            DuelViewEntity(
              duel: duels.firstWhere((d) => d.id == view.duel.id),
              me: view.me,
              opponent: view.opponent,
            ),
      ];
      state = AsyncData(
        latest!.copyWith(bundle: bundle.copyWith(duels: updatedViews)),
      );
      unawaited(refreshProfile(syncRemote: true));
    }

    if (evaluation.alerts.isNotEmpty) {
      _dispatchSocialAlerts(evaluation.alerts);
    }

    _syncActiveDuelOpponentListeners(myUid, weekKey, duels);
  }

  void _syncActiveDuelOpponentListeners(
    String myUid,
    String weekKey,
    List<DuelEntity> duels,
  ) {
    final activeDuels = duels
        .where((d) => d.status == DuelStatus.active && d.weekKey == weekKey)
        .toList();
    final activeIds = activeDuels.map((d) => d.id).toSet();

    // Cancel listeners for duels that are no longer active.
    final toRemove = _activeDuelOpponentSubs.keys
        .where((id) => !activeIds.contains(id))
        .toList();
    for (final id in toRemove) {
      unawaited(_activeDuelOpponentSubs.remove(id)?.cancel());
      _latestActiveDuels.remove(id);
    }

    final repo = ref.read(profileRepositoryProvider);
    for (final duel in activeDuels) {
      _latestActiveDuels[duel.id] = duel;
      if (_activeDuelOpponentSubs.containsKey(duel.id)) continue;

      final opponentUid = duel.opponentUidFor(myUid);
      if (opponentUid.isEmpty || opponentUid == 'guest') continue;

      _activeDuelOpponentSubs[duel.id] = repo
          .watchPublicProfile(
            uid: opponentUid,
            weekKey: weekKey,
            currentUid: myUid,
          )
          .listen(
            (opponentEntry) {
              if (opponentEntry == null) return;
              final activeDuel = _latestActiveDuels[duel.id];
              if (activeDuel == null) return;
              unawaited(
                _handleActiveDuelOpponentUpdate(
                  myUid: myUid,
                  weekKey: weekKey,
                  duel: activeDuel,
                  opponentEntry: opponentEntry,
                ),
              );
            },
            onError: (Object e, StackTrace stack) {
              AppLogger.warning(
                'Duel opponent stream error for ${duel.id}: $e',
                tag: 'ProfileNotifier',
                error: e,
                stackTrace: stack,
              );
            },
          );
    }
  }

  Future<void> _handleActiveDuelOpponentUpdate({
    required String myUid,
    required String weekKey,
    required DuelEntity duel,
    required LeaderboardEntryEntity opponentEntry,
  }) async {
    if (_isDisposed || _listeningUid != myUid) return;

    final latest = state.value;
    final bundle = latest?.bundle;
    if (bundle == null || bundle.profile.uid != myUid) return;

    final myWeeklyXp = bundle.profile.weeklyXp;
    final opponentWeeklyXp = opponentEntry.weeklyXp;

    final repo = ref.read(profileRepositoryProvider);
    final currentSnapshot = repo.getSocialAlertSnapshot(myUid);
    final evaluation = SocialAlertDetector.processDuelXpUpdate(
      current: currentSnapshot,
      weekKey: weekKey,
      duel: duel,
      opponentName: opponentEntry.displayName.isNotEmpty
          ? opponentEntry.displayName
          : duel.opponentNameFor(myUid),
      myWeeklyXp: myWeeklyXp,
      opponentWeeklyXp: opponentWeeklyXp,
    );
    await repo.saveSocialAlertSnapshot(myUid, evaluation.nextSnapshot);
    if (_isDisposed || _listeningUid != myUid) return;

    // Keep displayed duel XP fresh without full profile reload.
    final latestState = state.value;
    final latestBundle = latestState?.bundle;
    if (latestBundle != null) {
      final updatedDuels = [
        for (final view in latestBundle.duels)
          if (view.duel.id == duel.id)
            DuelViewEntity(
              duel: view.duel,
              me: view.me,
              opponent: opponentEntry,
            )
          else
            view,
      ];
      state = AsyncData(
        latestState!.copyWith(
          bundle: latestBundle.copyWith(duels: updatedDuels),
        ),
      );
    }

    if (evaluation.alerts.isNotEmpty) {
      _dispatchSocialAlerts(evaluation.alerts);
    }
  }

  void _dispatchSocialAlerts(List<SocialAlertEvent> alerts) {
    if (_isDisposed || alerts.isEmpty) return;

    // Surface latest alert in-app via floating banner.
    final latestState = state.value;
    if (latestState != null) {
      state = AsyncData(latestState.copyWith(pendingSocialAlert: alerts.last));
    }

    // Show OS notification for each new alert localized to app language.
    final notificationService = AppInitializer.notificationService;
    if (notificationService == null) return;

    for (final alert in alerts) {
      final content = _localizedNotificationContent(alert);
      if (content == null) continue;
      unawaited(
        notificationService.showSocialNotification(
          dedupKey: alert.dedupKey,
          title: content.title,
          body: content.body,
          payloadData: content.payload,
        ),
      );
    }
  }

  ({String title, String body, Map<String, dynamic> payload})?
  _localizedNotificationContent(SocialAlertEvent alert) {
    try {
      final l10n = S.current;
      switch (alert.kind) {
        case SocialAlertKind.friendRequestIncoming:
          return (
            title: l10n.friendRequestNotifTitle,
            body: l10n.friendRequestNotifBody(alert.peerName),
            payload: {
              'type': 'friend_request',
              'requestId': alert.entityId,
            },
          );
        case SocialAlertKind.duelInviteIncoming:
          return (
            title: l10n.duelInviteNotifTitle,
            body: l10n.duelInviteNotifBody(alert.peerName),
            payload: {'type': 'duel', 'duelId': alert.entityId},
          );
        case SocialAlertKind.duelAccepted:
          return (
            title: l10n.duelAcceptedNotifTitle,
            body: l10n.duelAcceptedNotifBody(alert.peerName),
            payload: {'type': 'duel', 'duelId': alert.entityId},
          );
        case SocialAlertKind.duelDeclined:
          return (
            title: l10n.duelDeclinedNotifTitle,
            body: l10n.duelDeclinedNotifBody(alert.peerName),
            payload: {'type': 'duel', 'duelId': alert.entityId},
          );
        case SocialAlertKind.duelOvertaken:
          return (
            title: l10n.duelOvertakenNotifTitle(alert.peerName),
            body: l10n.duelOvertakenNotifBody(alert.xpGap ?? 0),
            payload: {'type': 'duel', 'duelId': alert.entityId},
          );
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Localization unavailable for social notification: $e',
        tag: 'ProfileNotifier',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  Future<bool> updateDisplayName(String displayName) {
    return _applyBundleMutation(
      'updateDisplayName',
      () => ref.read(updateDisplayNameUseCaseProvider)(displayName),
    );
  }

  Future<bool> updateCustomization({
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    bool resetFrameToAuto = false,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  }) {
    return _applyBundleMutation(
      'updateCustomization',
      () => ref.read(updateProfileCustomizationUseCaseProvider)(
        displayName: displayName,
        bio: bio,
        equippedTitleId: equippedTitleId,
        equippedFrameId: equippedFrameId,
        resetFrameToAuto: resetFrameToAuto,
        pinnedBadgeIds: pinnedBadgeIds,
        isPrivate: isPrivate,
      ),
    );
  }

  Future<bool> addRivalByCode(String friendCode) {
    return _applyBundleMutation(
      'addRivalByCode',
      () => ref.read(addRivalByCodeUseCaseProvider)(friendCode),
    );
  }

  /// Adds a rival by friend code and returns `null` on success or an error
  /// message string on failure (for inline dialog feedback).
  Future<String?> addRivalByCodeWithError(String friendCode) async {
    const key = 'addRivalByCode';
    if (_isDisposed || _inFlightMutations.contains(key)) return null;
    _inFlightMutations.add(key);

    try {
      final result = await ref.read(addRivalByCodeUseCaseProvider)(friendCode);
      if (_isDisposed) return null;

      return result.fold<String?>(
        (failure) => failure.toMessage(),
        (bundle) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              clearFailure: true,
            ),
          );
          return null;
        },
      );
    } finally {
      _inFlightMutations.remove(key);
    }
  }

  Future<bool> addRivalByUid(String rivalUid) {
    return _applyBundleMutation(
      'addRivalByUid:$rivalUid',
      () => ref.read(addRivalByUidUseCaseProvider)(rivalUid),
    );
  }

  Future<bool> removeRival(String rivalUid) {
    return _applyBundleMutation(
      'removeRival:$rivalUid',
      () => ref.read(removeRivalUseCaseProvider)(rivalUid),
    );
  }

  Future<bool> sendCheer(String targetUid) {
    return _applyBundleMutation(
      'sendCheer:$targetUid',
      () => ref.read(sendCheerUseCaseProvider)(targetUid),
    );
  }

  Future<bool> createDuel({
    required String opponentUid,
    required String opponentName,
  }) {
    return _applyBundleMutation(
      'createDuel:$opponentUid',
      () => ref.read(createDuelUseCaseProvider)(
        opponentUid: opponentUid,
        opponentName: opponentName,
      ),
    );
  }

  Future<bool> respondToDuel({
    required String duelId,
    required bool accept,
  }) {
    return _applyBundleMutation(
      'respondToDuel:$duelId',
      () => ref.read(respondToDuelUseCaseProvider)(
        duelId: duelId,
        accept: accept,
      ),
    );
  }

  Future<bool> sendFriendRequest(String friendCode) {
    return _applyBundleMutation(
      'sendFriendRequest',
      () => ref.read(sendFriendRequestUseCaseProvider)(friendCode),
    );
  }

  Future<String?> sendFriendRequestWithError(String friendCode) async {
    const key = 'sendFriendRequest';
    if (_isDisposed || _inFlightMutations.contains(key)) return null;
    _inFlightMutations.add(key);

    try {
      final result = await ref.read(sendFriendRequestUseCaseProvider)(
        friendCode,
      );
      if (_isDisposed) return null;

      return result.fold<String?>(
        (failure) => failure.toMessage(),
        (bundle) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              clearFailure: true,
            ),
          );
          return null;
        },
      );
    } finally {
      _inFlightMutations.remove(key);
    }
  }

  Future<bool> respondToFriendRequest({
    required String requestId,
    required bool accept,
  }) {
    return _applyBundleMutation(
      'respondToFriendRequest:$requestId',
      () => ref.read(respondToFriendRequestUseCaseProvider)(
        requestId: requestId,
        accept: accept,
      ),
    );
  }

  Future<bool> cancelFriendRequest(String requestId) {
    return _applyBundleMutation(
      'cancelFriendRequest:$requestId',
      () => ref.read(cancelFriendRequestUseCaseProvider)(requestId),
    );
  }

  Future<bool> _applyBundleMutation(
    String mutationKey,
    Future<Either<Failure, ProfileBundleEntity>> Function() action,
  ) async {
    if (_isDisposed || _inFlightMutations.contains(mutationKey)) return false;
    _inFlightMutations.add(mutationKey);

    try {
      final current = state.value;
      if (current != null) {
        state = AsyncData(current.copyWith(isMutating: true));
      }

      final result = await action();
      if (_isDisposed) return false;

      return result.fold<bool>(
        (failure) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(isMutating: false, activeFailure: failure),
          );
          return false;
        },
        (bundle) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              isMutating: false,
              clearFailure: true,
            ),
          );
          return true;
        },
      );
    } finally {
      _inFlightMutations.remove(mutationKey);
    }
  }

  ProfileCelebrationEvent? _detectCelebration(
    ProfileBundleEntity? previous,
    ProfileBundleEntity next,
  ) {
    if (previous == null) return null;
    if (previous.profile.uid != next.profile.uid) return null;

    final int xpDelta = next.profile.totalXp - previous.profile.totalXp;
    final int? newLevel = next.profile.level > previous.profile.level
        ? next.profile.level
        : null;

    final LeagueTier? promotedLeague =
        next.profile.league.index > previous.profile.league.index
        ? next.profile.league
        : null;

    final int? rankImprovedTo =
        (previous.profile.weeklyRank != null &&
            next.profile.weeklyRank != null &&
            next.profile.weeklyRank! < previous.profile.weeklyRank!)
        ? next.profile.weeklyRank
        : null;

    final int? newBestStreak =
        (previous.profile.bestStreak > 0 &&
            next.profile.bestStreak > previous.profile.bestStreak)
        ? next.profile.bestStreak
        : null;

    final previouslyUnlocked = previous.profile.badges
        .where((b) => b.isUnlocked)
        .map((b) => b.id)
        .toSet();
    final newlyUnlocked = next.profile.badges
        .where((b) => b.isUnlocked && !previouslyUnlocked.contains(b.id))
        .toList();

    final String? badgeId = newlyUnlocked.isNotEmpty
        ? newlyUnlocked.first.id
        : null;

    final prevUnlockedFrames = ProfileCustomization.unlockedFramesForProfile(
      previous.profile,
    ).map((f) => f.id).toSet();
    final newlyUnlockedFrames = ProfileCustomization.unlockedFramesForProfile(
      next.profile,
    ).where((f) => !prevUnlockedFrames.contains(f.id)).toList();
    newlyUnlockedFrames.sort((a, b) => b.tierOrder.compareTo(a.tierOrder));
    final String? frameId = newlyUnlockedFrames.isNotEmpty
        ? newlyUnlockedFrames.first.id
        : null;

    if (xpDelta <= 0 &&
        newLevel == null &&
        badgeId == null &&
        frameId == null &&
        promotedLeague == null &&
        rankImprovedTo == null &&
        newBestStreak == null) {
      return null;
    }

    return ProfileCelebrationEvent(
      xpGained: xpDelta > 0 ? xpDelta : 0,
      totalXp: next.profile.totalXp,
      currentLevel: next.profile.level,
      newLevel: newLevel,
      unlockedBadgeId: badgeId,
      unlockedFrameId: frameId,
      promotedLeague: promotedLeague,
      rankImprovedTo: rankImprovedTo,
      newBestStreak: newBestStreak,
      timestamp: DateTime.now(),
    );
  }
}
