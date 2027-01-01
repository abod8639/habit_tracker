import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../models/badge_model.dart';
import '../models/duel_model.dart';
import '../models/friend_request_model.dart';
import '../models/leaderboard_entry_model.dart';
import '../models/user_profile_model.dart';
import 'profile_local_datasource.dart';

abstract class ProfileRemoteDataSource {
  Future<void> upsertPublicProfile(
    UserProfileModel profile, {
    required String weekKey,
  });

  Future<List<LeaderboardEntryModel>> fetchLeaderboard({
    required bool weekly,
    required String weekKey,
    LeagueTier? league,
    int limit = 30,
    String? currentUid,
  });

  Future<Map<String, DateTime>> fetchUnlockedBadgeDates({required String uid});

  Future<void> upsertUnlockedBadges({
    required String uid,
    required List<BadgeModel> badges,
  });

  Future<String?> fetchUserDisplayName({required String uid});

  Future<void> updateUserDisplayName({
    required String uid,
    required String displayName,
  });

  Future<ProfileCustomizationLocalData?> fetchUserCustomization({
    required String uid,
  });

  Future<void> updateUserCustomization({
    required String uid,
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  });

  Future<LeaderboardEntryModel?> fetchProfileByFriendCode({
    required String friendCode,
    required String weekKey,
    String? currentUid,
  });

  Future<List<LeaderboardEntryModel>> fetchProfilesByUids({
    required List<String> uids,
    required String weekKey,
    String? currentUid,
  });

  Future<List<String>> fetchRivalUids({required String uid});

  Future<void> addRival({required String uid, required String rivalUid});

  Future<void> removeRival({required String uid, required String rivalUid});

  Future<int> fetchCheerCount({required String uid});

  Future<void> sendDailyCheer({
    required String targetUid,
    required String senderUid,
    required String dateKey,
  });

  Future<bool> hasCheeredToday({
    required String targetUid,
    required String senderUid,
    required String dateKey,
  });

  Future<List<DuelModel>> fetchDuelsForUser({
    required String uid,
    required String weekKey,
  });

  Future<void> createDuel(DuelModel duel);

  Future<void> respondToDuel({
    required String duelId,
    required DuelStatus status,
  });

  Future<List<FriendRequestModel>> fetchFriendRequestsForUser({
    required String uid,
  });

  Future<void> sendFriendRequest(FriendRequestModel request);

  Future<void> respondToFriendRequest({
    required String requestId,
    required FriendRequestStatus status,
  });

  Future<void> cancelFriendRequest({required String requestId});

  Stream<List<FriendRequestModel>> watchIncomingFriendRequests({
    required String uid,
  });

  Stream<List<DuelModel>> watchDuelsForUser({
    required String uid,
    required String weekKey,
  });

  Stream<LeaderboardEntryModel?> watchPublicProfile({
    required String uid,
    required String weekKey,
    String? currentUid,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  static const String collectionName = 'public_profiles';
  static const String duelsCollectionName = 'duels';
  static const String friendRequestsCollectionName = 'friend_requests';
  static const Duration remoteTimeout = Duration(seconds: 10);

  final FirebaseFirestore? _firestoreInstance;
  final FirebaseAuth? _authInstance;

  ProfileRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestoreInstance = firestore,
       _authInstance = auth;

  FirebaseFirestore get _firestore =>
      _firestoreInstance ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _profilesCollection =>
      _firestore.collection(collectionName);

  CollectionReference<Map<String, dynamic>> get _duelsCollection =>
      _firestore.collection(duelsCollectionName);

  CollectionReference<Map<String, dynamic>> get _friendRequestsCollection =>
      _firestore.collection(friendRequestsCollectionName);

  @override
  Future<void> upsertPublicProfile(
    UserProfileModel profile, {
    required String weekKey,
  }) async {
    if (profile.isGuest || profile.uid.isEmpty || profile.uid == 'guest') {
      return;
    }

    final payload = profile.toPublicFirestoreMap(weekKey: weekKey)
      ..['updatedAt'] = FieldValue.serverTimestamp();

    await _profilesCollection
        .doc(profile.uid)
        .set(payload, SetOptions(merge: true))
        .timeout(remoteTimeout);
  }

  @override
  Future<List<LeaderboardEntryModel>> fetchLeaderboard({
    required bool weekly,
    required String weekKey,
    LeagueTier? league,
    int limit = 30,
    String? currentUid,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _profilesCollection;
      if (weekly) {
        query = query.where('weekKey', isEqualTo: weekKey);
      }
      if (league != null) {
        query = query.where('league', isEqualTo: league.name);
      }
      final orderField = weekly ? 'weeklyXp' : 'totalXp';
      final snapshot = await query
          .orderBy(orderField, descending: true)
          .limit(limit)
          .get()
          .timeout(remoteTimeout);

      final entries = snapshot.docs
          .map(
            (doc) => LeaderboardEntryModel.fromMap(
              doc.data(),
              docId: doc.id,
              currentUid: currentUid,
              currentWeekKey: weekKey,
            ),
          )
          .toList();

      entries.sort((a, b) {
        final primary = weekly
            ? b.weeklyXp.compareTo(a.weeklyXp)
            : b.totalXp.compareTo(a.totalXp);
        if (primary != 0) return primary;
        return b.totalXp.compareTo(a.totalXp);
      });

      final capped = entries.take(limit).toList();
      return [
        for (int i = 0; i < capped.length; i++)
          capped[i].copyWith(rank: i + 1),
      ];
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to fetch leaderboard from Firestore with targeted query, trying fallback: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );

      // Resilient fallback: If composite indexes are building or missing,
      // query by single orderField and filter in memory so the app never fails into Local Mode.
      if (weekly || league != null) {
        try {
          final orderField = weekly ? 'weeklyXp' : 'totalXp';
          final fallbackSnapshot = await _profilesCollection
              .orderBy(orderField, descending: true)
              .limit(limit * 2)
              .get()
              .timeout(remoteTimeout);

          final entries = fallbackSnapshot.docs
              .map(
                (doc) => LeaderboardEntryModel.fromMap(
                  doc.data(),
                  docId: doc.id,
                  currentUid: currentUid,
                  currentWeekKey: weekKey,
                ),
              )
              .where((e) => !weekly || e.weeklyXp > 0)
              .where((e) => league == null || e.league == league)
              .toList();

          entries.sort((a, b) {
            final primary = weekly
                ? b.weeklyXp.compareTo(a.weeklyXp)
                : b.totalXp.compareTo(a.totalXp);
            if (primary != 0) return primary;
            return b.totalXp.compareTo(a.totalXp);
          });

          final capped = entries.take(limit).toList();
          return [
            for (int i = 0; i < capped.length; i++)
              capped[i].copyWith(rank: i + 1),
          ];
        } catch (e, stack) {
          AppLogger.warning(
            'Leaderboard fallback query failed',
            tag: 'ProfileRemoteDataSource',
            error: e,
            stackTrace: stack,
          );
        }
      }

      rethrow;
    }
  }

  CollectionReference<Map<String, dynamic>> _userBadgesCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('badges');

  CollectionReference<Map<String, dynamic>> _userRivalsCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('rivals');

  CollectionReference<Map<String, dynamic>> _profileCheersCollection(
    String uid,
  ) => _profilesCollection.doc(uid).collection('cheers');

  @override
  Future<Map<String, DateTime>> fetchUnlockedBadgeDates({
    required String uid,
  }) async {
    if (uid.isEmpty || uid == 'guest') return const {};

    final snapshot = await _userBadgesCollection(uid).get().timeout(remoteTimeout);
    final result = <String, DateTime>{};

    for (final doc in snapshot.docs) {
      final badge = BadgeModel.fromFirestoreUnlockMap(
        doc.data(),
        docId: doc.id,
      );
      if (badge.id.isNotEmpty && badge.unlockedAt != null) {
        result[badge.id] = badge.unlockedAt!;
      }
    }

    return result;
  }

  @override
  Future<void> upsertUnlockedBadges({
    required String uid,
    required List<BadgeModel> badges,
  }) async {
    if (uid.isEmpty || uid == 'guest' || badges.isEmpty) return;

    final deduplicated = <String, BadgeModel>{};
    for (final badge in badges) {
      if (!badge.isUnlocked || badge.unlockedAt == null || badge.id.isEmpty) {
        continue;
      }
      final existing = deduplicated[badge.id];
      if (existing == null ||
          badge.unlockedAt!.isBefore(existing.unlockedAt!)) {
        deduplicated[badge.id] = badge;
      }
    }

    if (deduplicated.isEmpty) return;

    final col = _userBadgesCollection(uid);

    // Fetch existing unlocked badge IDs to avoid re-writing immutable unlockedAt
    // timestamps (firestore.rules enforces unlockedAt immutability on update).
    Set<String> existingIds = const {};
    try {
      final existingSnap = await col.get().timeout(remoteTimeout);
      existingIds = existingSnap.docs.map((d) => d.id).toSet();
    } catch (e, stack) {
      AppLogger.warning(
        'Could not fetch existing cloud badges before upsert; proceeding carefully: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
    }

    final toWrite = deduplicated.values
        .where((b) => !existingIds.contains(b.id))
        .toList();
    if (toWrite.isEmpty) return;

    const maxBatchOps = 400;
    for (int i = 0; i < toWrite.length; i += maxBatchOps) {
      final end = (i + maxBatchOps) > toWrite.length
          ? toWrite.length
          : i + maxBatchOps;
      final batch = _firestore.batch();
      for (final badge in toWrite.sublist(i, end)) {
        batch.set(col.doc(badge.id), badge.toFirestoreUnlockMap());
      }
      await batch.commit().timeout(remoteTimeout);
    }
  }

  @override
  Future<String?> fetchUserDisplayName({required String uid}) async {
    if (uid.isEmpty || uid == 'guest') return null;

    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .get()
        .timeout(remoteTimeout);
    final raw = doc.data()?['displayName'] as String?;
    final trimmed = raw?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  @override
  Future<void> updateUserDisplayName({
    required String uid,
    required String displayName,
  }) async {
    if (uid.isEmpty || uid == 'guest') return;
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return;

    await _firestore
        .collection('users')
        .doc(uid)
        .set({'displayName': trimmed}, SetOptions(merge: true))
        .timeout(remoteTimeout);

    try {
      final auth =
          _authInstance ??
          (Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null);
      final currentUser = auth?.currentUser;
      if (currentUser != null && currentUser.uid == uid) {
        await currentUser.updateDisplayName(trimmed).timeout(remoteTimeout);
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Updated Firestore displayName, but FirebaseAuth updateDisplayName failed: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<ProfileCustomizationLocalData?> fetchUserCustomization({
    required String uid,
  }) async {
    if (uid.isEmpty || uid == 'guest') return null;

    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('profile')
        .get()
        .timeout(remoteTimeout);
    final data = doc.data();
    if (data == null) return null;
    return ProfileCustomizationLocalData.fromMap(data);
  }

  @override
  Future<void> updateUserCustomization({
    required String uid,
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  }) async {
    if (uid.isEmpty || uid == 'guest') return;

    if (displayName != null && displayName.trim().isNotEmpty) {
      await updateUserDisplayName(uid: uid, displayName: displayName);
    }

    final payload = <String, dynamic>{
      'bio': bio?.trim(),
      'equippedTitleId': equippedTitleId,
      'equippedFrameId': equippedFrameId,
      'pinnedBadgeIds': ?pinnedBadgeIds,
      'isPrivate': ?isPrivate,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('profile')
        .set(payload, SetOptions(merge: true))
        .timeout(remoteTimeout);
  }

  @override
  Future<LeaderboardEntryModel?> fetchProfileByFriendCode({
    required String friendCode,
    required String weekKey,
    String? currentUid,
  }) async {
    String normalized = friendCode
        .trim()
        .toUpperCase()
        .replaceAll('-', '')
        .replaceAll(' ', '');
    if (normalized.startsWith('CODE:')) {
      normalized = normalized.substring(5).trim();
    }
    if (normalized.startsWith('كود:')) {
      normalized = normalized.substring(4).trim();
    }
    if (!normalized.startsWith('HT') && normalized.length == 6) {
      normalized = 'HT$normalized';
    }
    if (normalized.isEmpty) return null;

    try {
      final snapshot = await _profilesCollection
          .where('friendCode', isEqualTo: normalized)
          .limit(1)
          .get()
          .timeout(remoteTimeout);
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        return LeaderboardEntryModel.fromMap(
          doc.data(),
          docId: doc.id,
          currentUid: currentUid,
          currentWeekKey: weekKey,
        );
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Direct friendCode query failed: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
    }

    // Fallback 1: Check by direct docId / UID (if user entered a UID instead of friend code)
    try {
      final byDoc = await _profilesCollection
          .doc(friendCode.trim())
          .get()
          .timeout(remoteTimeout);
      if (byDoc.exists && byDoc.data() != null) {
        return LeaderboardEntryModel.fromMap(
          byDoc.data()!,
          docId: byDoc.id,
          currentUid: currentUid,
          currentWeekKey: weekKey,
        );
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Friend code direct document lookup failed',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
    }

    // Fallback 2: Check all public profiles by matching computed friendCode.
    // Since friendCode is deterministically derived from UID (ProfileCustomization.friendCodeForUid),
    // older public profile documents in Firestore may not have the explicit 'friendCode' field
    // populated yet if the user hasn't synced with the new app version.
    try {
      final allSnapshot = await _profilesCollection
          .limit(100)
          .get()
          .timeout(remoteTimeout);
      for (final doc in allSnapshot.docs) {
        final data = doc.data();
        final rawCode = (data['friendCode'] as String?)?.trim().toUpperCase();
        final computedCode = ProfileCustomization.friendCodeForUid(doc.id).toUpperCase();
        if (rawCode == normalized || computedCode == normalized) {
          return LeaderboardEntryModel.fromMap(
            data,
            docId: doc.id,
            currentUid: currentUid,
            currentWeekKey: weekKey,
          );
        }
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Fallback friend code scan failed: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
    }

    return null;
  }

  @override
  Future<List<LeaderboardEntryModel>> fetchProfilesByUids({
    required List<String> uids,
    required String weekKey,
    String? currentUid,
  }) async {
    final cleanUids = uids.where((u) => u.trim().isNotEmpty).toSet().toList();
    if (cleanUids.isEmpty) return const [];

    final entries = <LeaderboardEntryModel>[];
    // Firestore `whereIn` supports up to 10 items per query (safe across all SDK versions)
    for (int i = 0; i < cleanUids.length; i += 10) {
      final chunk = cleanUids.sublist(
        i,
        (i + 10) > cleanUids.length ? cleanUids.length : (i + 10),
      );
      final snapshot = await _profilesCollection
          .where(FieldPath.documentId, whereIn: chunk)
          .get()
          .timeout(remoteTimeout);
      for (final doc in snapshot.docs) {
        entries.add(
          LeaderboardEntryModel.fromMap(
            doc.data(),
            docId: doc.id,
            currentUid: currentUid,
            currentWeekKey: weekKey,
          ),
        );
      }
    }

    entries.sort((a, b) {
      final cmp = b.weeklyXp.compareTo(a.weeklyXp);
      if (cmp != 0) return cmp;
      return b.totalXp.compareTo(a.totalXp);
    });

    return [
      for (int i = 0; i < entries.length; i++)
        entries[i].copyWith(rank: i + 1),
    ];
  }

  @override
  Future<List<String>> fetchRivalUids({required String uid}) async {
    if (uid.isEmpty || uid == 'guest') return const [];
    final snapshot = await _userRivalsCollection(uid).get().timeout(remoteTimeout);
    return snapshot.docs.map((d) => d.id).toList();
  }

  @override
  Future<void> addRival({required String uid, required String rivalUid}) async {
    if (uid.isEmpty || uid == 'guest' || rivalUid.isEmpty || uid == rivalUid) {
      return;
    }
    await _userRivalsCollection(uid)
        .doc(rivalUid)
        .set({
          'rivalUid': rivalUid,
          'addedAt': FieldValue.serverTimestamp(),
        })
        .timeout(remoteTimeout);
  }

  @override
  Future<void> removeRival({
    required String uid,
    required String rivalUid,
  }) async {
    if (uid.isEmpty || uid == 'guest' || rivalUid.isEmpty) return;
    await _userRivalsCollection(uid)
        .doc(rivalUid)
        .delete()
        .timeout(remoteTimeout);
    try {
      await _friendRequestsCollection
          .doc('${uid}_$rivalUid')
          .delete()
          .timeout(remoteTimeout);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to delete outgoing friend request during rival removal',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
    }
    try {
      await _friendRequestsCollection
          .doc('${rivalUid}_$uid')
          .delete()
          .timeout(remoteTimeout);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to delete incoming friend request during rival removal',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<int> fetchCheerCount({required String uid}) async {
    if (uid.isEmpty || uid == 'guest') return 0;
    final agg = await _profileCheersCollection(uid)
        .count()
        .get()
        .timeout(remoteTimeout);
    return agg.count ?? 0;
  }

  @override
  Future<void> sendDailyCheer({
    required String targetUid,
    required String senderUid,
    required String dateKey,
  }) async {
    if (targetUid.isEmpty ||
        senderUid.isEmpty ||
        senderUid == 'guest' ||
        targetUid == senderUid) {
      return;
    }
    final cheerDocId = '${senderUid}_$dateKey';
    await _profileCheersCollection(targetUid)
        .doc(cheerDocId)
        .set({
          'senderUid': senderUid,
          'dateKey': dateKey,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .timeout(remoteTimeout);
  }

  @override
  Future<bool> hasCheeredToday({
    required String targetUid,
    required String senderUid,
    required String dateKey,
  }) async {
    if (targetUid.isEmpty || senderUid.isEmpty || senderUid == 'guest') {
      return false;
    }
    final doc = await _profileCheersCollection(targetUid)
        .doc('${senderUid}_$dateKey')
        .get()
        .timeout(remoteTimeout);
    return doc.exists;
  }

  @override
  Future<List<DuelModel>> fetchDuelsForUser({
    required String uid,
    required String weekKey,
  }) async {
    if (uid.isEmpty || uid == 'guest') return const [];
    try {
      final snapshot = await _duelsCollection
          .where('participants', arrayContains: uid)
          .where('weekKey', isEqualTo: weekKey)
          .get()
          .timeout(remoteTimeout);
      return snapshot.docs
          .map((doc) => DuelModel.fromMap(doc.data(), docId: doc.id))
          .toList();
    } catch (e, stack) {
      AppLogger.warning(
        'Dual-filter duel fetch failed, trying single-filter fallback: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
      try {
        final snapshot = await _duelsCollection
            .where('participants', arrayContains: uid)
            .get()
            .timeout(remoteTimeout);
        return snapshot.docs
            .map((doc) => DuelModel.fromMap(doc.data(), docId: doc.id))
            .where((d) => d.weekKey == weekKey)
            .toList();
      } catch (e, stack) {
        AppLogger.warning(
          'Fallback duels query failed',
          tag: 'ProfileRemoteDataSource',
          error: e,
          stackTrace: stack,
        );
        return const [];
      }
    }
  }

  @override
  Future<void> createDuel(DuelModel duel) async {
    if (duel.challengerUid.isEmpty ||
        duel.opponentUid.isEmpty ||
        duel.challengerUid == duel.opponentUid) {
      return;
    }
    await _duelsCollection
        .doc(duel.id)
        .set(duel.toFirestoreCreateMap())
        .timeout(remoteTimeout);
  }

  @override
  Future<void> respondToDuel({
    required String duelId,
    required DuelStatus status,
  }) async {
    if (duelId.isEmpty) return;
    await _duelsCollection
        .doc(duelId)
        .update({
          'status': status.name,
          'updatedAt': FieldValue.serverTimestamp(),
        })
        .timeout(remoteTimeout);
  }

  @override
  Future<List<FriendRequestModel>> fetchFriendRequestsForUser({
    required String uid,
  }) async {
    if (uid.isEmpty || uid == 'guest') return const [];
    try {
      final incomingFuture = _friendRequestsCollection
          .where('targetUid', isEqualTo: uid)
          .where('status', isEqualTo: 'pending')
          .get()
          .timeout(remoteTimeout);
      final outgoingFuture = _friendRequestsCollection
          .where('senderUid', isEqualTo: uid)
          .where('status', isEqualTo: 'pending')
          .get()
          .timeout(remoteTimeout);

      final results = await Future.wait([incomingFuture, outgoingFuture]);
      final docs = [...results[0].docs, ...results[1].docs];
      return docs
          .map((doc) => FriendRequestModel.fromMap(doc.data(), docId: doc.id))
          .toList();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to fetch friend requests: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
      return const [];
    }
  }

  @override
  Future<void> sendFriendRequest(FriendRequestModel request) async {
    if (request.senderUid.isEmpty ||
        request.targetUid.isEmpty ||
        request.senderUid == request.targetUid) {
      return;
    }
    await _friendRequestsCollection
        .doc(request.id)
        .set(request.toFirestoreCreateMap())
        .timeout(remoteTimeout);
  }

  @override
  Future<void> respondToFriendRequest({
    required String requestId,
    required FriendRequestStatus status,
  }) async {
    if (requestId.isEmpty) return;
    await _friendRequestsCollection
        .doc(requestId)
        .update({
          'status': status.name,
          'updatedAt': FieldValue.serverTimestamp(),
        })
        .timeout(remoteTimeout);
  }

  @override
  Future<void> cancelFriendRequest({required String requestId}) async {
    if (requestId.isEmpty) return;
    await _friendRequestsCollection
        .doc(requestId)
        .delete()
        .timeout(remoteTimeout);
  }

  @override
  Stream<List<FriendRequestModel>> watchIncomingFriendRequests({
    required String uid,
  }) {
    if (uid.isEmpty || uid == 'guest') {
      return const Stream.empty();
    }
    return _friendRequestsCollection
        .where('targetUid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FriendRequestModel.fromMap(doc.data(), docId: doc.id))
              .toList(),
        )
        .handleError((Object e, StackTrace stack) {
          AppLogger.warning(
            'Incoming friend requests stream error: $e',
            tag: 'ProfileRemoteDataSource',
            error: e,
            stackTrace: stack,
          );
        });
  }

  @override
  Stream<List<DuelModel>> watchDuelsForUser({
    required String uid,
    required String weekKey,
  }) {
    if (uid.isEmpty || uid == 'guest' || weekKey.isEmpty) {
      return const Stream.empty();
    }
    return _duelsCollection
        .where('participants', arrayContains: uid)
        .where('weekKey', isEqualTo: weekKey)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DuelModel.fromMap(doc.data(), docId: doc.id))
              .toList(),
        )
        .handleError((Object e, StackTrace stack) {
          AppLogger.warning(
            'Duels stream error: $e',
            tag: 'ProfileRemoteDataSource',
            error: e,
            stackTrace: stack,
          );
        });
  }

  @override
  Stream<LeaderboardEntryModel?> watchPublicProfile({
    required String uid,
    required String weekKey,
    String? currentUid,
  }) {
    if (uid.isEmpty || uid == 'guest') {
      return const Stream.empty();
    }
    return _profilesCollection
        .doc(uid)
        .snapshots()
        .map((doc) {
          final data = doc.data();
          if (!doc.exists || data == null) return null;
          return LeaderboardEntryModel.fromMap(
            data,
            docId: doc.id,
            currentUid: currentUid,
            currentWeekKey: weekKey,
          );
        })
        .handleError((Object e, StackTrace stack) {
          AppLogger.warning(
            'Public profile stream error for $uid: $e',
            tag: 'ProfileRemoteDataSource',
            error: e,
            stackTrace: stack,
          );
        });
  }
}
