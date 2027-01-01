import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_state.dart';

/// Result of processing a real-time friend requests, duels, or duel XP update.
class SocialAlertEvaluation {
  final SocialAlertSnapshot nextSnapshot;
  final List<SocialAlertEvent> alerts;

  const SocialAlertEvaluation({
    required this.nextSnapshot,
    this.alerts = const [],
  });
}

/// Pure, unit-testable detector implementing:
/// - Silent initial seeding ("new events only")
/// - Exact deduplication and pruning so re-sent requests/future overtakes alert again
/// - One-shot overtake detection per transition (leading/tied -> trailing)
abstract final class SocialAlertDetector {
  static const int maxSeenRequestIds = 200;

  static SocialAlertEvaluation processIncomingFriendRequests({
    required SocialAlertSnapshot current,
    required String myUid,
    required List<FriendRequestEntity> incomingPending,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final activeIncoming = incomingPending
        .where((r) => r.isIncomingFor(myUid))
        .toList();
    final activeIds = activeIncoming.map((r) => r.id).toSet();

    // First run ever: seed currently pending IDs silently without notifying.
    if (!current.friendRequestsInitialized) {
      return SocialAlertEvaluation(
        nextSnapshot: current.copyWith(
          friendRequestsInitialized: true,
          seenFriendRequestIds: _capIds(activeIds),
        ),
      );
    }

    final alerts = <SocialAlertEvent>[];
    for (final req in activeIncoming) {
      if (!current.seenFriendRequestIds.contains(req.id)) {
        alerts.add(
          SocialAlertEvent(
            kind: SocialAlertKind.friendRequestIncoming,
            entityId: req.id,
            peerName: req.senderName,
            peerCode: req.senderFriendCode,
            peerPhotoUrl: req.senderPhotoUrl,
            timestamp: timestamp,
          ),
        );
      }
    }

    // Prune resolved/declined/canceled requests so a later re-send notifies again.
    return SocialAlertEvaluation(
      nextSnapshot: current.copyWith(
        friendRequestsInitialized: true,
        seenFriendRequestIds: _capIds(activeIds),
      ),
      alerts: alerts,
    );
  }

  static SocialAlertEvaluation processDuels({
    required SocialAlertSnapshot current,
    required String myUid,
    required String weekKey,
    required List<DuelEntity> duels,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final currentWeekDuels = duels.where((d) => d.weekKey == weekKey).toList();
    final isNewWeek = current.weekKey != null && current.weekKey != weekKey;

    final nextStatuses = <String, String>{
      for (final d in currentWeekDuels) d.id: d.status.name,
    };

    // Prune lead state to duels present in the current week.
    final activeIds = currentWeekDuels.map((d) => d.id).toSet();
    final prunedLeadState = isNewWeek
        ? <String, bool>{}
        : <String, bool>{
            for (final entry in current.duelOpponentLeadingState.entries)
              if (activeIds.contains(entry.key)) entry.key: entry.value,
          };

    // First run ever (no prior snapshot): seed silently without notifying.
    if (!current.duelsInitialized) {
      return SocialAlertEvaluation(
        nextSnapshot: current.copyWith(
          duelsInitialized: true,
          weekKey: weekKey,
          seenDuelStatuses: nextStatuses,
          duelOpponentLeadingState: prunedLeadState,
        ),
      );
    }

    final previousStatuses =
        isNewWeek ? const <String, String>{} : current.seenDuelStatuses;
    final alerts = <SocialAlertEvent>[];

    for (final duel in currentWeekDuels) {
      final prevStatus = previousStatuses[duel.id];

      if (prevStatus == null) {
        // Brand-new duel arrived: notify only the opponent (never the challenger).
        if (duel.isIncomingFor(myUid)) {
          alerts.add(
            SocialAlertEvent(
              kind: SocialAlertKind.duelInviteIncoming,
              entityId: duel.id,
              peerName: duel.opponentNameFor(myUid),
              timestamp: timestamp,
            ),
          );
        }
        continue;
      }

      // Existing duel status changed: notify challenger on accept or decline.
      if (duel.isChallenger(myUid) && prevStatus == DuelStatus.pending.name) {
        if (duel.status == DuelStatus.active) {
          alerts.add(
            SocialAlertEvent(
              kind: SocialAlertKind.duelAccepted,
              entityId: duel.id,
              peerName: duel.opponentNameFor(myUid),
              timestamp: timestamp,
            ),
          );
        } else if (duel.status == DuelStatus.declined) {
          alerts.add(
            SocialAlertEvent(
              kind: SocialAlertKind.duelDeclined,
              entityId: duel.id,
              peerName: duel.opponentNameFor(myUid),
              timestamp: timestamp,
            ),
          );
        }
      }
    }

    return SocialAlertEvaluation(
      nextSnapshot: current.copyWith(
        duelsInitialized: true,
        weekKey: weekKey,
        seenDuelStatuses: nextStatuses,
        duelOpponentLeadingState: prunedLeadState,
      ),
      alerts: alerts,
    );
  }

  /// Evaluates whether an active duel opponent has overtaken the current user.
  /// Fires once on the transition from leading/tied (`false`) to trailing (`true`),
  /// and resets back to `false` when the user ties or regains the lead.
  static SocialAlertEvaluation processDuelXpUpdate({
    required SocialAlertSnapshot current,
    required String weekKey,
    required DuelEntity duel,
    required String opponentName,
    required int myWeeklyXp,
    required int opponentWeeklyXp,
    DateTime? now,
  }) {
    if (duel.status != DuelStatus.active || duel.weekKey != weekKey) {
      return SocialAlertEvaluation(nextSnapshot: current);
    }

    final timestamp = now ?? DateTime.now();
    final isOpponentAhead = opponentWeeklyXp > myWeeklyXp;
    final hasBaseline =
        current.weekKey == weekKey &&
        current.duelOpponentLeadingState.containsKey(duel.id);

    final nextLeadState = <String, bool>{
      if (current.weekKey == weekKey) ...current.duelOpponentLeadingState,
      duel.id: isOpponentAhead,
    };

    // No baseline yet (e.g., first observation of this active duel): seed silently
    // so we never send a false overtake alert when the opponent started ahead.
    if (!hasBaseline) {
      return SocialAlertEvaluation(
        nextSnapshot: current.copyWith(
          weekKey: weekKey,
          duelOpponentLeadingState: nextLeadState,
        ),
      );
    }

    final wasOpponentAhead = current.duelOpponentLeadingState[duel.id]!;
    if (!wasOpponentAhead && isOpponentAhead) {
      return SocialAlertEvaluation(
        nextSnapshot: current.copyWith(
          weekKey: weekKey,
          duelOpponentLeadingState: nextLeadState,
        ),
        alerts: [
          SocialAlertEvent(
            kind: SocialAlertKind.duelOvertaken,
            entityId: duel.id,
            peerName: opponentName,
            xpGap: opponentWeeklyXp - myWeeklyXp,
            timestamp: timestamp,
          ),
        ],
      );
    }

    return SocialAlertEvaluation(
      nextSnapshot: current.copyWith(
        weekKey: weekKey,
        duelOpponentLeadingState: nextLeadState,
      ),
    );
  }

  static Set<String> _capIds(Set<String> ids) {
    if (ids.length <= maxSeenRequestIds) return ids;
    return ids.skip(ids.length - maxSeenRequestIds).toSet();
  }
}
