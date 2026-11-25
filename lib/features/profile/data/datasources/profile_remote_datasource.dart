import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import '../models/badge_model.dart';
import '../models/leaderboard_entry_model.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<void> upsertPublicProfile(
    UserProfileModel profile, {
    required String weekKey,
  });

  Future<List<LeaderboardEntryModel>> fetchLeaderboard({
    required bool weekly,
    required String weekKey,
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
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  static const String collectionName = 'public_profiles';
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
    int limit = 30,
    String? currentUid,
  }) async {
    try {
      final orderField = weekly ? 'weeklyXp' : 'totalXp';
      final snapshot = await _profilesCollection
          .orderBy(orderField, descending: true)
          .limit(limit * 2)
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

      // Re-sort after weekKey normalization so stale weekly scores fall back cleanly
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
        'Failed to fetch leaderboard from Firestore: $e',
        tag: 'ProfileRemoteDataSource',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  CollectionReference<Map<String, dynamic>> _userBadgesCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('badges');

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

    final batch = _firestore.batch();
    final col = _userBadgesCollection(uid);
    for (final badge in deduplicated.values) {
      batch.set(col.doc(badge.id), badge.toFirestoreUnlockMap());
    }
    await batch.commit().timeout(remoteTimeout);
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
}
