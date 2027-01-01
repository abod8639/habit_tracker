import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/config/app_config.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/data/models/habit_ordering_utils.dart';
import 'package:habit_tracker/features/home/domain/utils/habit_date_utils.dart';
import '../utils/app_logger.dart';

class HabitHistoryCloudBundle {
  final Map<String, String> rates; // dateStr -> completionRate
  final Map<String, Map<String, bool>>
  completions; // dateStr -> {habitId: isCompleted}
  final Set<String> acknowledgedDates;

  const HabitHistoryCloudBundle({
    this.rates = const {},
    this.completions = const {},
    this.acknowledgedDates = const {},
  });
}

class HabitSyncResult {
  final List<HabitModel> mergedHabits;
  final List<String> acknowledgedTombstones;
  final Map<String, int> syncedHabitUpdatedAtMs;
  final String? resolvedStartDay;
  final bool didUploadChanges;

  const HabitSyncResult({
    required this.mergedHabits,
    this.acknowledgedTombstones = const [],
    this.syncedHabitUpdatedAtMs = const {},
    this.resolvedStartDay,
    this.didUploadChanges = false,
  });
}

class FirestoreService {
  static const int _maxBatchOps = 400;

  final FirebaseFirestore? _firestoreInstance;
  final FirebaseAuth? _authInstance;
  final Map<String, DateTime> _cloudCreatedAtCache = {};

  FirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestoreInstance = firestore,
       _authInstance = auth;

  FirebaseFirestore get _firestore =>
      _firestoreInstance ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authInstance ?? FirebaseAuth.instance;

  String? get _userId {
    try {
      return _auth.currentUser?.uid;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to retrieve currentUser from FirebaseAuth',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  // Check if user is logged in
  bool get isUserLoggedIn {
    try {
      return _userId != null;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to check isUserLoggedIn',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }

  // Get user start day from cloud
  Future<String?> getUserStartDay() async {
    if (!isUserLoggedIn || _userDoc == null) return null;
    try {
      final userDoc = await _userDoc!.get();
      final userData = userDoc.data() as Map<String, dynamic>?;
      return userData?['startDay'] as String?;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to fetch user startDay from Firestore',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  // Get user document reference
  DocumentReference? get _userDoc {
    if (_userId == null) return null;
    return _firestore.collection('users').doc(_userId);
  }

  // Get habits collection reference
  CollectionReference? get _habitsCollection {
    return _userDoc?.collection('habits');
  }

  // Get deleted habits collection reference
  CollectionReference? get _deletedHabitsCollection {
    return _userDoc?.collection('deleted_habits');
  }

  // Tombstone retention window (30 days) to prevent unbounded accumulation
  static const Duration tombstoneRetentionPeriod = Duration(days: 30);

  // Fetch only active tombstones within the retention window
  Future<QuerySnapshot?> _fetchActiveTombstones({
    Duration retention = tombstoneRetentionPeriod,
  }) async {
    if (!isUserLoggedIn || _deletedHabitsCollection == null) return null;

    try {
      final cutoff = Timestamp.fromDate(DateTime.now().subtract(retention));
      return await _deletedHabitsCollection!
          .where('deletedAt', isGreaterThanOrEqualTo: cutoff)
          .get();
    } catch (e, stack) {
      AppLogger.warning(
        'Filtered tombstone query failed, falling back to full scan',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      try {
        return await _deletedHabitsCollection!.get();
      } catch (fallbackError, fallbackStack) {
        AppLogger.error(
          'Full tombstone collection scan also failed',
          tag: 'FirestoreService',
          error: fallbackError,
          stackTrace: fallbackStack,
        );
        return null;
      }
    }
  }

  /// Garbage collection: Purges tombstones older than the retention period from Firestore
  Future<void> cleanupExpiredTombstones({
    Duration retention = tombstoneRetentionPeriod,
  }) async {
    if (!isUserLoggedIn || _deletedHabitsCollection == null) return;

    try {
      final cutoff = Timestamp.fromDate(DateTime.now().subtract(retention));
      final expiredSnapshot = await _deletedHabitsCollection!
          .where('deletedAt', isLessThan: cutoff)
          .limit(100)
          .get();

      if (expiredSnapshot.docs.isNotEmpty) {
        // Delete any matching orphan habit document in the same batch so an
        // expired tombstone can never resurrect a deleted habit.
        final batch = _firestore.batch();
        for (final doc in expiredSnapshot.docs) {
          if (_habitsCollection != null) {
            batch.delete(_habitsCollection!.doc(doc.id));
          }
          batch.delete(doc.reference);
          _cloudCreatedAtCache.remove(doc.id);
        }
        await batch.commit();
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Error cleaning up expired tombstones: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // Upload habits and metadata to Firestore (chunked to respect 500-op batch limit)
  Future<void> uploadHabits(
    List<HabitModel> habits, {
    String? startDay,
    Map<String, DateTime>? createdAtOverrides,
    bool hasExistingUserDoc = true,
    bool forceUpdateDisplayName = false,
  }) async {
    if (!isUserLoggedIn) return;

    try {
      final timestamp = FieldValue.serverTimestamp();

      // Build user metadata without clobbering a custom Firestore displayName
      final userData = <String, dynamic>{
        'lastSync': timestamp,
        'metadata': {
          'platform': 'flutter',
          'lastAppVersion': AppConfig.appVersion,
        },
      };

      final email = _auth.currentUser?.email;
      if (email != null && (!hasExistingUserDoc || email.isNotEmpty)) {
        userData['email'] = email;
      }

      if (!hasExistingUserDoc || forceUpdateDisplayName) {
        final displayName = _auth.currentUser?.displayName;
        if (displayName != null && displayName.trim().isNotEmpty) {
          userData['displayName'] = displayName.trim();
        }
      }

      if (startDay != null && HabitOrderingUtils.isValidDateKey(startDay)) {
        userData['startDay'] = startDay;
      }

      // First batch includes userDoc (1 op) + up to (_maxBatchOps - 1) habits
      final firstChunkSize = _maxBatchOps - 1;
      final totalHabits = habits.length;

      if (totalHabits == 0) {
        final batch = _firestore.batch();
        batch.set(_userDoc!, userData, SetOptions(merge: true));
        await batch.commit();
        return;
      }

      int offset = 0;
      bool wroteUserDoc = false;

      while (offset < totalHabits) {
        final chunkCap = wroteUserDoc ? _maxBatchOps : firstChunkSize;
        final end = (offset + chunkCap) > totalHabits
            ? totalHabits
            : offset + chunkCap;
        final chunk = habits.sublist(offset, end);

        final batch = _firestore.batch();
        if (!wroteUserDoc) {
          batch.set(_userDoc!, userData, SetOptions(merge: true));
          wroteUserDoc = true;
        }

        for (final habit in chunk) {
          final habitDoc = _habitsCollection!.doc(habit.id);
          final overrideCreatedAt =
              createdAtOverrides?[habit.id] ?? _cloudCreatedAtCache[habit.id];

          if (overrideCreatedAt != null) {
            batch.set(
              habitDoc,
              habit.toFirestore(createdAtOverride: overrideCreatedAt),
            );
          } else if (habit.hasExactCreatedAt) {
            batch.set(habitDoc, habit.toFirestore());
          } else {
            // Legacy local row without exact createdAtMs and no cached cloud
            // timestamp: use merge update omitting createdAt so Firestore keeps
            // the existing immutable createdAt untouched.
            batch.set(
              habitDoc,
              habit.toFirestore(includeCreatedAt: false),
              SetOptions(merge: true),
            );
          }
        }

        await batch.commit();
        offset = end;
      }
    } catch (e, stack) {
      AppLogger.error(
        'Failed to upload habits to Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        ServerException('Failed to upload habits to cloud', cause: e, stackTrace: stack),
        stack,
      );
    }
  }

  // Download habits from Firestore and populate exact createdAt cache
  Future<List<HabitModel>> downloadHabits() async {
    if (!isUserLoggedIn) return [];

    try {
      final snapshot = await _habitsCollection!.get();
      final now = DateTime.now();
      final habits = snapshot.docs.map((doc) {
        final habit = HabitModel.fromFirestore(doc);
        if (habit.hasExactCreatedAt) {
          _cloudCreatedAtCache[habit.id] = habit.createdAt;
        }
        if (habit.isCompleted) {
          final wasCompletedToday = (habit.completedAt != null &&
                  HabitDateUtils.isSameDay(habit.completedAt!, now)) ||
              (habit.completedAt == null &&
                  habit.updatedAt != null &&
                  HabitDateUtils.isSameDay(habit.updatedAt!, now));
          if (!wasCompletedToday) {
            return habit.copyWith(
              isCompleted: false,
              clearCompletedAt: true,
              isDirty: false,
            );
          }
        }
        return habit;
      }).toList();

      return HabitOrderingUtils.sortDeterministically(habits);
    } catch (e, stack) {
      AppLogger.error(
        'Failed to download habits from Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        ServerException('Failed to download habits from cloud', cause: e, stackTrace: stack),
        stack,
      );
    }
  }

  // Backward-compatible wrapper returning merged habits
  Future<List<HabitModel>> syncHabits(
    List<HabitModel> localHabits, {
    List<String> localTombstones = const [],
    String? localStartDay,
  }) async {
    final result = await syncHabitsWithResult(
      localHabits,
      localTombstones: localTombstones,
      localStartDay: localStartDay,
    );
    return result.mergedHabits;
  }

  /// Performs a full delta-aware habit sync with Firestore.
  ///
  /// - Preserves exact cloud `createdAt` millis for existing documents.
  /// - Deterministically sorts and re-indexes habits `0..n-1`.
  /// - Uploads ONLY new or actually modified habits (preserving LWW `updatedAt`).
  /// - Resolves `startDay` to the earliest valid date across cloud, persisted
  ///   local start day, and habit creation dates.
  /// - Propagates [ServerException] on failure so callers never show false success.
  Future<HabitSyncResult> syncHabitsWithResult(
    List<HabitModel> localHabits, {
    List<String> localTombstones = const [],
    String? localStartDay,
  }) async {
    if (!isUserLoggedIn) {
      return HabitSyncResult(
        mergedHabits: HabitOrderingUtils.sortDeterministically(localHabits),
        resolvedStartDay: localStartDay,
      );
    }

    try {
      final acknowledgedTombstones = <String>[];
      if (localTombstones.isNotEmpty) {
        final tombstoneSnapshot = List<String>.from(localTombstones.toSet());
        await deleteHabits(tombstoneSnapshot, rethrowOnError: true);
        acknowledgedTombstones.addAll(tombstoneSnapshot);
      }

      final results = await Future.wait([
        _userDoc!.get(),
        downloadHabits(),
        _fetchActiveTombstones(),
      ]);

      final userDoc = results[0] as DocumentSnapshot;
      final userData = userDoc.data() as Map<String, dynamic>?;
      final cloudStartDay = userData?['startDay'] as String?;
      final existingCloudDisplayName = userData?['displayName'] as String?;
      final hasCloudDisplayName = existingCloudDisplayName != null &&
          existingCloudDisplayName.trim().isNotEmpty;

      final List<HabitModel> cloudHabits = results[1] as List<HabitModel>;
      final QuerySnapshot? deletedSnapshot = results[2] as QuerySnapshot?;

      final deletedHabitsMap = {
        if (deletedSnapshot != null)
          for (var doc in deletedSnapshot.docs) doc.id: true,
        for (var id in acknowledgedTombstones) id: true,
      };
      final localMap = {for (var h in localHabits) h.id: h};
      final cloudMap = {for (var h in cloudHabits) h.id: h};
      final createdAtOverrides = <String, DateTime>{};

      final mergedUnordered = <HabitModel>[];
      final orphanCloudHabitIds = <String>[];
      final allIds = {...localMap.keys, ...cloudMap.keys};
      final now = DateTime.now();

      for (final id in allIds) {
        if (deletedHabitsMap.containsKey(id)) {
          if (cloudMap.containsKey(id)) {
            orphanCloudHabitIds.add(id);
          }
          continue;
        }

        final local = localMap[id];
        final cloud = cloudMap[id];

        if (cloud != null && cloud.hasExactCreatedAt) {
          createdAtOverrides[id] = cloud.createdAt;
          _cloudCreatedAtCache[id] = cloud.createdAt;
        }

        HabitModel selected;
        if (local == null) {
          selected = cloud!;
        } else if (cloud == null) {
          selected = local;
        } else {
          final localTime =
              local.updatedAt ?? local.completedAt ?? local.createdAt;
          final cloudTime =
              cloud.updatedAt ?? cloud.completedAt ?? cloud.createdAt;

          final localWins = localTime.isAfter(cloudTime) ||
              (localTime.isAtSameMomentAs(cloudTime) && local.isDirty);
          selected = (localWins ? local : cloud).copyWith(
            // Always preserve exact cloud createdAt to honor immutability rules.
            createdAt: cloud.hasExactCreatedAt
                ? cloud.createdAt
                : local.createdAt,
            hasExactCreatedAt:
                cloud.hasExactCreatedAt || local.hasExactCreatedAt,
            isDirty: localWins && local.isDirty,
          );
        }

        if (selected.isCompleted) {
          final wasCompletedToday = (selected.completedAt != null &&
                  HabitDateUtils.isSameDay(selected.completedAt!, now)) ||
              (selected.completedAt == null &&
                  selected.updatedAt != null &&
                  HabitDateUtils.isSameDay(selected.updatedAt!, now));

          if (!wasCompletedToday) {
            selected = selected.copyWith(
              isCompleted: false,
              clearCompletedAt: true,
            );
          }
        }

        mergedUnordered.add(selected);
      }

      // Deterministic sort + sequential 0..n-1 index normalization
      final sorted = HabitOrderingUtils.sortDeterministically(mergedUnordered);
      final normalizedResult = HabitOrderingUtils.normalizeIndices(sorted);
      final mergedHabits = normalizedResult.habits;

      // Determine ONLY the habits that actually need to be written to Firestore
      final habitsToUpload = <HabitModel>[];
      final syncedHabitUpdatedAtMs = <String, int>{};

      for (final habit in mergedHabits) {
        final cloud = cloudMap[habit.id];
        final needsUpload = cloud == null || !habit.hasSameCloudContent(cloud);
        if (needsUpload) {
          habitsToUpload.add(habit);
        }
        if (habit.isDirty && habit.updatedAt != null) {
          syncedHabitUpdatedAtMs[habit.id] =
              habit.updatedAt!.millisecondsSinceEpoch;
        }
      }

      // Resolve canonical earliest startDay
      final resolvedStartDay = HabitOrderingUtils.resolveEarliestStartDay(
        dateKeys: [cloudStartDay, localStartDay],
        habits: mergedHabits,
      );

      final shouldWriteUserStartDay = resolvedStartDay != null &&
          resolvedStartDay != cloudStartDay;

      final shouldUpload = habitsToUpload.isNotEmpty ||
          shouldWriteUserStartDay ||
          !userDoc.exists;

      if (orphanCloudHabitIds.isNotEmpty) {
        for (int i = 0; i < orphanCloudHabitIds.length; i += _maxBatchOps) {
          final end = (i + _maxBatchOps) > orphanCloudHabitIds.length
              ? orphanCloudHabitIds.length
              : i + _maxBatchOps;
          final batch = _firestore.batch();
          for (final id in orphanCloudHabitIds.sublist(i, end)) {
            batch.delete(_habitsCollection!.doc(id));
            _cloudCreatedAtCache.remove(id);
          }
          await batch.commit();
        }
      }

      if (shouldUpload) {
        await uploadHabits(
          habitsToUpload,
          startDay: shouldWriteUserStartDay ? resolvedStartDay : null,
          createdAtOverrides: createdAtOverrides,
          hasExistingUserDoc: userDoc.exists,
          forceUpdateDisplayName: !hasCloudDisplayName,
        );
      }

      final cleanMerged = mergedHabits.map((h) => h.copyWith(isDirty: false)).toList();

      unawaited(cleanupExpiredTombstones());

      return HabitSyncResult(
        mergedHabits: cleanMerged,
        acknowledgedTombstones: acknowledgedTombstones,
        syncedHabitUpdatedAtMs: syncedHabitUpdatedAtMs,
        resolvedStartDay: resolvedStartDay,
        didUploadChanges: habitsToUpload.isNotEmpty ||
            shouldWriteUserStartDay ||
            orphanCloudHabitIds.isNotEmpty,
      );
    } on ServerException {
      rethrow;
    } catch (e, stack) {
      AppLogger.warning(
        'Cloud habit sync failed: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        ServerException('Failed to sync habits with cloud', cause: e, stackTrace: stack),
        stack,
      );
    }
  }

  // Delete multiple habits from Firestore (with Tombstones), chunked <= 400 ops/batch
  Future<void> deleteHabits(
    List<String> habitIds, {
    bool rethrowOnError = false,
  }) async {
    if (!isUserLoggedIn || habitIds.isEmpty) return;

    try {
      // Each habit produces 2 operations (delete + tombstone set)
      const chunkSize = _maxBatchOps ~/ 2;
      for (int i = 0; i < habitIds.length; i += chunkSize) {
        final end = (i + chunkSize) > habitIds.length
            ? habitIds.length
            : i + chunkSize;
        final chunk = habitIds.sublist(i, end);

        final batch = _firestore.batch();
        for (final habitId in chunk) {
          batch.delete(_habitsCollection!.doc(habitId));
          batch.set(_deletedHabitsCollection!.doc(habitId), {
            'deletedAt': FieldValue.serverTimestamp(),
          });
          _cloudCreatedAtCache.remove(habitId);
        }
        await batch.commit();
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to batch delete habits from Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      if (rethrowOnError) {
        Error.throwWithStackTrace(
          ServerException('Failed to delete habits from cloud', cause: e, stackTrace: stack),
          stack,
        );
      }
    }
  }

  // Delete a habit from Firestore (with Tombstone)
  Future<void> deleteHabit(String habitId) async {
    await deleteHabits([habitId]);
  }

  // Upload individual habit completion or daily completion to Firestore
  Future<void> uploadHabitCompletion(
    String habitId,
    String date,
    bool isCompleted, {
    String? completionRate,
    bool rethrowOnError = false,
  }) async {
    if (!isUserLoggedIn) return;

    try {
      final docRef = _userDoc!.collection('habitHistory').doc(date);
      final updateData = <String, dynamic>{
        'date': date,
        'completions': {
          habitId: isCompleted,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (completionRate != null) {
        updateData['completionRate'] = completionRate;
      }
      await docRef.set(updateData, SetOptions(merge: true));
    } catch (e, stack) {
      AppLogger.warning(
        'Error uploading habit completion to Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      if (rethrowOnError) {
        Error.throwWithStackTrace(
          ServerException('Failed to upload habit completion to cloud', cause: e, stackTrace: stack),
          stack,
        );
      }
    }
  }

  // Upload habit history (Heatmap data + optional completions map)
  Future<void> uploadHabitHistory(
    String date,
    String completionRate, {
    Map<String, bool>? completions,
  }) async {
    if (!isUserLoggedIn) return;

    try {
      final data = <String, dynamic>{
        'date': date,
        'completionRate': completionRate,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (completions != null && completions.isNotEmpty) {
        data['completions'] = completions;
      }
      await _userDoc!
          .collection('habitHistory')
          .doc(date)
          .set(
            data,
            SetOptions(merge: true),
          );
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to upload habit history for date $date: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // Download comprehensive habit history bundle (both heatmap rates and per-habit completions)
  Future<HabitHistoryCloudBundle> downloadHabitHistoryBundle() async {
    if (!isUserLoggedIn) return const HabitHistoryCloudBundle();

    try {
      final snapshot = await _userDoc!.collection('habitHistory').get();
      final Map<String, String> rates = {};
      final Map<String, Map<String, bool>> completions = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final date = data['date'] as String? ?? doc.id;
        final rate = data['completionRate']?.toString();
        if (date.isNotEmpty && rate != null) {
          rates[date] = rate;
        }

        final rawComps = data['completions'];
        if (rawComps is Map) {
          final Map<String, bool> habitMap = {};
          rawComps.forEach((k, v) {
            habitMap[k.toString()] = v == true || v == 'true' || v == 1;
          });
          if (habitMap.isNotEmpty) {
            completions[date] = habitMap;
          }
        }
      }
      return HabitHistoryCloudBundle(
        rates: rates,
        completions: completions,
      );
    } catch (e, stack) {
      AppLogger.warning(
        'Error downloading habit history bundle: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      return const HabitHistoryCloudBundle();
    }
  }

  // Download habit history rates (Heatmap compatibility)
  Future<Map<String, String>> downloadHabitHistory() async {
    final bundle = await downloadHabitHistoryBundle();
    return bundle.rates;
  }

  // Theme Management
  Future<void> uploadTheme(
    String themeName,
    ThemeMode mode,
    bool useCustomBg,
    Color? customBgColor,
  ) async {
    if (!isUserLoggedIn) return;

    try {
      await _userDoc!.collection('settings').doc('theme').set({
        'themeName': themeName,
        'themeMode': mode.index,
        'useCustomBg': useCustomBg,
        'customBgColor': customBgColor?.toARGB32(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to upload theme to Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<Map<String, dynamic>?> downloadTheme() async {
    if (!isUserLoggedIn) return null;

    try {
      final doc = await _userDoc!.collection('settings').doc('theme').get();
      return doc.exists ? doc.data() as Map<String, dynamic> : null;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to download theme from Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  // AI Settings Management
  Future<void> uploadCustomApiKey(String apiKey) async {
    if (!isUserLoggedIn) return;

    try {
      await _userDoc!.collection('settings').doc('ai').set({
        'apiKey': apiKey,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to upload custom API key to Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<String?> downloadCustomApiKey() async {
    if (!isUserLoggedIn) return null;

    try {
      final doc = await _userDoc!.collection('settings').doc('ai').get();
      if (doc.exists) {
        final data = doc.data();
        return data?['apiKey'] as String?;
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to download custom API key from Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
    return null;
  }

  Future<void> deleteCustomApiKey() async {
    if (!isUserLoggedIn) return;

    try {
      await _userDoc!.collection('settings').doc('ai').delete();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to delete custom API key from Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // Sync full habit history including both daily rates and per-habit completions
  Future<HabitHistoryCloudBundle> syncHabitHistoryWithCompletions({
    required Map<String, String> localRates,
    required Map<String, Map<String, bool>> localCompletions,
    Set<String> dirtyDates = const {},
  }) async {
    if (!isUserLoggedIn) {
      return HabitHistoryCloudBundle(
        rates: localRates,
        completions: localCompletions,
      );
    }

    try {
      final cloudBundle = await downloadHabitHistoryBundle();

      // Merge daily completion rates: local wins for dirty dates or missing cloud keys
      final mergedRates = Map<String, String>.from(cloudBundle.rates);
      for (final entry in localRates.entries) {
        if (dirtyDates.contains(entry.key) ||
            !mergedRates.containsKey(entry.key)) {
          mergedRates[entry.key] = entry.value;
        }
      }

      // Merge per-habit completions: local wins on dirty dates (preserving
      // offline untoggles true -> false); cloud fills gaps otherwise.
      final mergedCompletions = <String, Map<String, bool>>{};
      for (final dateEntry in cloudBundle.completions.entries) {
        mergedCompletions[dateEntry.key] = Map<String, bool>.from(
          dateEntry.value,
        );
      }
      for (final dateEntry in localCompletions.entries) {
        final date = dateEntry.key;
        final localMap = dateEntry.value;
        final isDirtyDate = dirtyDates.contains(date);
        if (!mergedCompletions.containsKey(date)) {
          mergedCompletions[date] = Map<String, bool>.from(localMap);
        } else {
          final targetMap = mergedCompletions[date]!;
          for (final habitEntry in localMap.entries) {
            if (isDirtyDate) {
              targetMap[habitEntry.key] = habitEntry.value;
            } else {
              targetMap.putIfAbsent(habitEntry.key, () => habitEntry.value);
            }
          }
        }
      }

      final allDates = {...mergedRates.keys, ...mergedCompletions.keys};
      final List<Map<String, dynamic>> updates = [];
      final acknowledgedDates = <String>{};

      for (final date in allDates) {
        final cloudRate = cloudBundle.rates[date];
        final mergedRate = mergedRates[date];
        final cloudComps = cloudBundle.completions[date] ?? {};
        final mergedComps = mergedCompletions[date] ?? {};

        bool needsUpload = false;
        if (mergedRate != null && cloudRate != mergedRate) {
          needsUpload = true;
        }
        if (mergedComps.isNotEmpty) {
          for (final entry in mergedComps.entries) {
            if (cloudComps[entry.key] != entry.value) {
              needsUpload = true;
              break;
            }
          }
        }

        if (needsUpload) {
          updates.add({
            'date': date,
            'completionRate': ?mergedRate,
            if (mergedComps.isNotEmpty) 'completions': mergedComps,
          });
        } else if (dirtyDates.contains(date)) {
          acknowledgedDates.add(date);
        }
      }

      if (updates.isNotEmpty) {
        for (int i = 0; i < updates.length; i += _maxBatchOps) {
          final end = (i + _maxBatchOps) > updates.length
              ? updates.length
              : i + _maxBatchOps;
          final chunk = updates.sublist(i, end);
          final batch = _firestore.batch();
          for (final update in chunk) {
            final dateKey = update['date'] as String;
            final docRef = _userDoc!.collection('habitHistory').doc(dateKey);
            batch.set(
              docRef,
              {
                ...update,
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            );
          }
          await batch.commit();
          for (final update in chunk) {
            final dateKey = update['date'] as String;
            if (dirtyDates.contains(dateKey)) {
              acknowledgedDates.add(dateKey);
            }
          }
        }
      }

      return HabitHistoryCloudBundle(
        rates: mergedRates,
        completions: mergedCompletions,
        acknowledgedDates: acknowledgedDates,
      );
    } on ServerException {
      rethrow;
    } catch (e, stack) {
      AppLogger.warning(
        'Error syncing full habit history: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        ServerException('Failed to sync habit history with cloud', cause: e, stackTrace: stack),
        stack,
      );
    }
  }

  Future<Map<String, String>> syncHabitHistory(
    Map<String, String> localHistory,
  ) async {
    final bundle = await syncHabitHistoryWithCompletions(
      localRates: localHistory,
      localCompletions: const {},
    );
    return bundle.rates;
  }

  Future<DateTime?> getLastSyncTime() async {
    if (!isUserLoggedIn) return null;

    try {
      final doc = await _userDoc!.get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        final timestamp = data?['lastSync'] as Timestamp?;
        return timestamp?.toDate();
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to get last sync time: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
    return null;
  }

  Stream<List<HabitModel>> listenToHabits() {
    if (!isUserLoggedIn || _habitsCollection == null) {
      return Stream.value([]);
    }

    return _habitsCollection!.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => HabitModel.fromFirestore(doc)).toList();
    }).handleError((error, stackTrace) {
      AppLogger.warning(
        'Error in Firestore listenToHabits stream: $error',
        tag: 'FirestoreService',
        error: error,
        stackTrace: stackTrace,
      );
      return <HabitModel>[];
    });
  }

  Future<void> _deleteCollectionInChunks(CollectionReference collection) async {
    final snapshot = await collection.get();
    final docs = snapshot.docs;
    for (int i = 0; i < docs.length; i += _maxBatchOps) {
      final end = (i + _maxBatchOps) > docs.length
          ? docs.length
          : i + _maxBatchOps;
      final batch = _firestore.batch();
      for (final doc in docs.sublist(i, end)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<void> deleteAllUserData() async {
    if (!isUserLoggedIn) return;

    try {
      await _deleteCollectionInChunks(_habitsCollection!);
      await _deleteCollectionInChunks(_userDoc!.collection('habitHistory'));
      if (_deletedHabitsCollection != null) {
        await _deleteCollectionInChunks(_deletedHabitsCollection!);
      }
      await _deleteCollectionInChunks(_userDoc!.collection('settings'));
      await _deleteCollectionInChunks(_userDoc!.collection('badges'));
      await _deleteCollectionInChunks(_userDoc!.collection('rivals'));

      // Delete public profile if present
      await _firestore.collection('public_profiles').doc(_userId).delete();

      // Delete root user document
      await _userDoc!.delete();
      _cloudCreatedAtCache.clear();
    } catch (e, stack) {
      AppLogger.error(
        'Error deleting all user data from Firestore: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // Save FCM Token to user document
  Future<void> saveFcmToken(String token) async {
    if (!isUserLoggedIn || _userDoc == null) return;

    try {
      await _userDoc!.set({
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to save FCM token: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // Remove FCM Token from user document
  Future<void> removeFcmToken() async {
    if (!isUserLoggedIn || _userDoc == null) return;

    try {
      await _userDoc!.set({
        'fcmToken': FieldValue.delete(),
      }, SetOptions(merge: true));
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to remove FCM token: $e',
        tag: 'FirestoreService',
        error: e,
        stackTrace: stack,
      );
    }
  }
}
