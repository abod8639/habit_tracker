import 'dart:convert';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/my_drawer.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/services/notification_service.dart';
import 'package:habit_tracker/features/home/presentation/widget/curved_bottom_nav_bar.dart';
import 'package:habit_tracker/features/profile/domain/entities/friend_request_entity.dart';
import 'package:habit_tracker/features/profile/domain/entities/rival_duel_entity.dart';
import 'package:habit_tracker/features/profile/domain/repositories/profile_repository.dart';
import 'package:habit_tracker/features/profile/presentation/providers/profile_state.dart';
import 'package:habit_tracker/features/profile/presentation/providers/social_alert_detector.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const myUid = 'user_me';
  const friendUid = 'user_friend';
  const weekKey = '2027-W01';

  FriendRequestEntity makeRequest(String senderUid, {String name = 'Ali'}) {
    return FriendRequestEntity(
      id: FriendRequestEntity.deterministicId(
        senderUid: senderUid,
        targetUid: myUid,
      ),
      senderUid: senderUid,
      senderName: name,
      senderFriendCode: 'HT123456',
      targetUid: myUid,
      targetName: 'Me',
      targetFriendCode: 'HT654321',
      status: FriendRequestStatus.pending,
    );
  }

  DuelEntity makeDuel({
    required String challengerUid,
    required String opponentUid,
    required DuelStatus status,
    String duelWeekKey = weekKey,
  }) {
    return DuelEntity(
      id: DuelEntity.deterministicId(
        weekKey: duelWeekKey,
        uidA: challengerUid,
        uidB: opponentUid,
      ),
      challengerUid: challengerUid,
      challengerName: challengerUid == myUid ? 'Me' : 'Omar',
      opponentUid: opponentUid,
      opponentName: opponentUid == myUid ? 'Me' : 'Omar',
      weekKey: duelWeekKey,
      status: status,
    );
  }

  group('SocialAlertDetector — Friend Requests', () {
    test('seeds initial pending requests silently without alerting', () {
      final res = SocialAlertDetector.processIncomingFriendRequests(
        current: const SocialAlertSnapshot(),
        myUid: myUid,
        incomingPending: [makeRequest(friendUid)],
      );

      expect(res.alerts, isEmpty);
      expect(res.nextSnapshot.friendRequestsInitialized, isTrue);
      expect(
        res.nextSnapshot.seenFriendRequestIds,
        contains('${friendUid}_$myUid'),
      );
    });

    test('alerts once for newly arriving request and deduplicates repeats', () {
      final seeded = SocialAlertDetector.processIncomingFriendRequests(
        current: const SocialAlertSnapshot(),
        myUid: myUid,
        incomingPending: const [],
      ).nextSnapshot;

      final first = SocialAlertDetector.processIncomingFriendRequests(
        current: seeded,
        myUid: myUid,
        incomingPending: [makeRequest(friendUid, name: 'Sara')],
      );
      expect(first.alerts, hasLength(1));
      expect(first.alerts.first.kind, SocialAlertKind.friendRequestIncoming);
      expect(first.alerts.first.peerName, 'Sara');

      final second = SocialAlertDetector.processIncomingFriendRequests(
        current: first.nextSnapshot,
        myUid: myUid,
        incomingPending: [makeRequest(friendUid, name: 'Sara')],
      );
      expect(second.alerts, isEmpty);
    });

    test('prunes resolved request so a later re-send alerts again', () {
      final afterFirst = SocialAlertDetector.processIncomingFriendRequests(
        current: const SocialAlertSnapshot(friendRequestsInitialized: true),
        myUid: myUid,
        incomingPending: [makeRequest(friendUid)],
      );
      expect(afterFirst.alerts, hasLength(1));

      final afterDecline = SocialAlertDetector.processIncomingFriendRequests(
        current: afterFirst.nextSnapshot,
        myUid: myUid,
        incomingPending: const [],
      );
      expect(afterDecline.nextSnapshot.seenFriendRequestIds, isEmpty);

      final afterResend = SocialAlertDetector.processIncomingFriendRequests(
        current: afterDecline.nextSnapshot,
        myUid: myUid,
        incomingPending: [makeRequest(friendUid)],
      );
      expect(afterResend.alerts, hasLength(1));
    });
  });

  group('SocialAlertDetector — 1v1 Duels', () {
    test('seeds existing duels silently without alerting', () {
      final duel = makeDuel(
        challengerUid: friendUid,
        opponentUid: myUid,
        status: DuelStatus.pending,
      );
      final res = SocialAlertDetector.processDuels(
        current: const SocialAlertSnapshot(),
        myUid: myUid,
        weekKey: weekKey,
        duels: [duel],
      );
      expect(res.alerts, isEmpty);
      expect(res.nextSnapshot.duelsInitialized, isTrue);
      expect(res.nextSnapshot.seenDuelStatuses[duel.id], 'pending');
    });

    test('alerts recipient for incoming duel invite but never challenger', () {
      final seeded = const SocialAlertSnapshot(
        duelsInitialized: true,
        weekKey: weekKey,
      );

      final incoming = SocialAlertDetector.processDuels(
        current: seeded,
        myUid: myUid,
        weekKey: weekKey,
        duels: [
          makeDuel(
            challengerUid: friendUid,
            opponentUid: myUid,
            status: DuelStatus.pending,
          ),
        ],
      );
      expect(incoming.alerts, hasLength(1));
      expect(incoming.alerts.first.kind, SocialAlertKind.duelInviteIncoming);

      final outgoing = SocialAlertDetector.processDuels(
        current: seeded,
        myUid: myUid,
        weekKey: weekKey,
        duels: [
          makeDuel(
            challengerUid: myUid,
            opponentUid: friendUid,
            status: DuelStatus.pending,
          ),
        ],
      );
      expect(outgoing.alerts, isEmpty);
    });

    test('alerts challenger when duel transitions pending -> active/declined', () {
      final pending = makeDuel(
        challengerUid: myUid,
        opponentUid: friendUid,
        status: DuelStatus.pending,
      );
      final seeded = SocialAlertDetector.processDuels(
        current: const SocialAlertSnapshot(
          duelsInitialized: true,
          weekKey: weekKey,
        ),
        myUid: myUid,
        weekKey: weekKey,
        duels: [pending],
      ).nextSnapshot;

      final accepted = SocialAlertDetector.processDuels(
        current: seeded,
        myUid: myUid,
        weekKey: weekKey,
        duels: [pending.copyWith(status: DuelStatus.active)],
      );
      expect(accepted.alerts, hasLength(1));
      expect(accepted.alerts.first.kind, SocialAlertKind.duelAccepted);

      final declined = SocialAlertDetector.processDuels(
        current: seeded,
        myUid: myUid,
        weekKey: weekKey,
        duels: [pending.copyWith(status: DuelStatus.declined)],
      );
      expect(declined.alerts, hasLength(1));
      expect(declined.alerts.first.kind, SocialAlertKind.duelDeclined);
    });

    test('overtake fires once on transition and re-arms after regaining lead', () {
      final activeDuel = makeDuel(
        challengerUid: myUid,
        opponentUid: friendUid,
        status: DuelStatus.active,
      );

      // Baseline where user is leading (100 vs 80) -> silent seed
      final baseline = SocialAlertDetector.processDuelXpUpdate(
        current: const SocialAlertSnapshot(weekKey: weekKey),
        weekKey: weekKey,
        duel: activeDuel,
        opponentName: 'Omar',
        myWeeklyXp: 100,
        opponentWeeklyXp: 80,
      );
      expect(baseline.alerts, isEmpty);
      expect(baseline.nextSnapshot.duelOpponentLeadingState[activeDuel.id], isFalse);

      // Opponent overtakes (100 vs 120) -> alert with gap 20
      final overtaken = SocialAlertDetector.processDuelXpUpdate(
        current: baseline.nextSnapshot,
        weekKey: weekKey,
        duel: activeDuel,
        opponentName: 'Omar',
        myWeeklyXp: 100,
        opponentWeeklyXp: 120,
      );
      expect(overtaken.alerts, hasLength(1));
      expect(overtaken.alerts.first.kind, SocialAlertKind.duelOvertaken);
      expect(overtaken.alerts.first.xpGap, 20);

      // Opponent gains more while already ahead (100 vs 150) -> no duplicate alert
      final stillBehind = SocialAlertDetector.processDuelXpUpdate(
        current: overtaken.nextSnapshot,
        weekKey: weekKey,
        duel: activeDuel,
        opponentName: 'Omar',
        myWeeklyXp: 100,
        opponentWeeklyXp: 150,
      );
      expect(stillBehind.alerts, isEmpty);

      // User ties (150 vs 150) -> re-arms state to false
      final tied = SocialAlertDetector.processDuelXpUpdate(
        current: stillBehind.nextSnapshot,
        weekKey: weekKey,
        duel: activeDuel,
        opponentName: 'Omar',
        myWeeklyXp: 150,
        opponentWeeklyXp: 150,
      );
      expect(tied.alerts, isEmpty);
      expect(tied.nextSnapshot.duelOpponentLeadingState[activeDuel.id], isFalse);

      // Opponent overtakes again (150 vs 160) -> alerts again
      final secondOvertake = SocialAlertDetector.processDuelXpUpdate(
        current: tied.nextSnapshot,
        weekKey: weekKey,
        duel: activeDuel,
        opponentName: 'Omar',
        myWeeklyXp: 150,
        opponentWeeklyXp: 160,
      );
      expect(secondOvertake.alerts, hasLength(1));
      expect(secondOvertake.alerts.first.xpGap, 10);
    });

    test('no false overtake alert when opponent was already ahead on baseline', () {
      final activeDuel = makeDuel(
        challengerUid: myUid,
        opponentUid: friendUid,
        status: DuelStatus.active,
      );

      final baseline = SocialAlertDetector.processDuelXpUpdate(
        current: const SocialAlertSnapshot(weekKey: weekKey),
        weekKey: weekKey,
        duel: activeDuel,
        opponentName: 'Omar',
        myWeeklyXp: 40,
        opponentWeeklyXp: 120,
      );
      expect(baseline.alerts, isEmpty);
      expect(baseline.nextSnapshot.duelOpponentLeadingState[activeDuel.id], isTrue);
    });
  });

  group('NotificationService — Social Deep-Link Payloads', () {
    final service = NotificationService.forTesting();

    test('resolves friend_request payload to rivals tab with openRequests=1', () {
      final route = service.resolveRouteFromPayload(
        jsonEncode({'type': 'friend_request', 'requestId': 'a_b'}),
      );
      expect(route, '${AppRoutes.leaderboard}?tab=rivals&openRequests=1');
    });

    test('resolves duel payload with and without duelId', () {
      final withId = service.resolveRouteFromPayload(
        jsonEncode({'type': 'duel', 'duelId': '2027-W01_a_b'}),
      );
      expect(
        withId,
        '${AppRoutes.leaderboard}?scrollTo=duels&duelId=2027-W01_a_b',
      );

      final withoutId = service.resolveRouteFromPayload(
        jsonEncode({'type': 'duel'}),
      );
      expect(withoutId, '${AppRoutes.leaderboard}?scrollTo=duels');
    });

    test('accepts explicit leaderboard route with query parameters', () {
      final route = service.resolveRouteFromPayload(
        jsonEncode({'route': '/leaderboard?tab=rivals&openRequests=1'}),
      );
      expect(route, '/leaderboard?tab=rivals&openRequests=1');
    });
  });

  group('Separate Social Badges — CurvedBottomNavBar & MyDrawer', () {
    Widget wrap(Widget child) {
      return MaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Scaffold(body: child),
      );
    }

    testWidgets('CurvedBottomNavBar shows two distinct badges and caps at 9+', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          CurvedBottomNavBar(
            onAddHabit: () {},
            pendingFriendRequestsCount: 3,
            pendingDuelsCount: 12,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('nav_badge_friend_requests')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('nav_badge_duels')), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('9+'), findsOneWidget);
    });

    testWidgets('MyDrawer hides badges when zero and shows both when positive', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const MyDrawer()));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('drawer_badge_friend_requests')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('drawer_badge_duels')), findsNothing);

      await tester.pumpWidget(
        wrap(
          const MyDrawer(
            pendingFriendRequestsCount: 2,
            pendingDuelsCount: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('drawer_badge_friend_requests')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('drawer_badge_duels')), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });
  });
}
