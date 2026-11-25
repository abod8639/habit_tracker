import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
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
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  static const String collectionName = 'public_profiles';
  static const Duration remoteTimeout = Duration(seconds: 10);

  final FirebaseFirestore? _firestoreInstance;

  ProfileRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestoreInstance = firestore;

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
}
