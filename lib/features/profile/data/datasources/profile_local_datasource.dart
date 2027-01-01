import 'dart:convert';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import '../models/user_profile_model.dart';

class SocialAlertStateData {
  final bool friendRequestsInitialized;
  final bool duelsInitialized;
  final String? weekKey;
  final Set<String> seenFriendRequestIds;
  final Map<String, String> seenDuelStatuses;
  final Map<String, bool> duelOpponentLeadingState;

  const SocialAlertStateData({
    this.friendRequestsInitialized = false,
    this.duelsInitialized = false,
    this.weekKey,
    this.seenFriendRequestIds = const {},
    this.seenDuelStatuses = const {},
    this.duelOpponentLeadingState = const {},
  });

  factory SocialAlertStateData.fromMap(Map<String, dynamic> map) {
    final rawReqIds = map['seenFriendRequestIds'] as List<dynamic>? ?? const [];
    final rawDuelStatuses =
        map['seenDuelStatuses'] as Map<String, dynamic>? ?? const {};
    final rawLeadState =
        map['duelOpponentLeadingState'] as Map<String, dynamic>? ?? const {};

    return SocialAlertStateData(
      friendRequestsInitialized:
          map['friendRequestsInitialized'] as bool? ?? false,
      duelsInitialized: map['duelsInitialized'] as bool? ?? false,
      weekKey: map['weekKey'] as String?,
      seenFriendRequestIds: rawReqIds.whereType<String>().toSet(),
      seenDuelStatuses: {
        for (final entry in rawDuelStatuses.entries)
          if (entry.value is String) entry.key: entry.value as String,
      },
      duelOpponentLeadingState: {
        for (final entry in rawLeadState.entries)
          if (entry.value is bool) entry.key: entry.value as bool,
      },
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'friendRequestsInitialized': friendRequestsInitialized,
      'duelsInitialized': duelsInitialized,
      if (weekKey != null) 'weekKey': weekKey,
      'seenFriendRequestIds': seenFriendRequestIds.toList(),
      'seenDuelStatuses': seenDuelStatuses,
      'duelOpponentLeadingState': duelOpponentLeadingState,
    };
  }

  SocialAlertStateData copyWith({
    bool? friendRequestsInitialized,
    bool? duelsInitialized,
    String? weekKey,
    Set<String>? seenFriendRequestIds,
    Map<String, String>? seenDuelStatuses,
    Map<String, bool>? duelOpponentLeadingState,
  }) {
    return SocialAlertStateData(
      friendRequestsInitialized:
          friendRequestsInitialized ?? this.friendRequestsInitialized,
      duelsInitialized: duelsInitialized ?? this.duelsInitialized,
      weekKey: weekKey ?? this.weekKey,
      seenFriendRequestIds: seenFriendRequestIds ?? this.seenFriendRequestIds,
      seenDuelStatuses: seenDuelStatuses ?? this.seenDuelStatuses,
      duelOpponentLeadingState:
          duelOpponentLeadingState ?? this.duelOpponentLeadingState,
    );
  }
}

class ProfileCustomizationLocalData {
  final String? bio;
  final String? equippedTitleId;
  final String? equippedFrameId;
  final List<String> pinnedBadgeIds;
  final bool isPrivate;

  const ProfileCustomizationLocalData({
    this.bio,
    this.equippedTitleId,
    this.equippedFrameId,
    this.pinnedBadgeIds = const [],
    this.isPrivate = false,
  });

  factory ProfileCustomizationLocalData.fromMap(Map<String, dynamic> map) {
    final rawPinned = map['pinnedBadgeIds'] as List<dynamic>? ?? const [];
    return ProfileCustomizationLocalData(
      bio: map['bio'] as String?,
      equippedTitleId: map['equippedTitleId'] as String?,
      equippedFrameId: map['equippedFrameId'] as String?,
      pinnedBadgeIds: rawPinned.whereType<String>().toList(),
      isPrivate: map['isPrivate'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (bio != null) 'bio': bio,
      if (equippedTitleId != null) 'equippedTitleId': equippedTitleId,
      if (equippedFrameId != null) 'equippedFrameId': equippedFrameId,
      'pinnedBadgeIds': pinnedBadgeIds,
      'isPrivate': isPrivate,
    };
  }

  ProfileCustomizationLocalData copyWith({
    String? bio,
    bool clearBio = false,
    String? equippedTitleId,
    String? equippedFrameId,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  }) {
    return ProfileCustomizationLocalData(
      bio: clearBio ? null : (bio ?? this.bio),
      equippedTitleId: equippedTitleId ?? this.equippedTitleId,
      equippedFrameId: equippedFrameId ?? this.equippedFrameId,
      pinnedBadgeIds: pinnedBadgeIds ?? this.pinnedBadgeIds,
      isPrivate: isPrivate ?? this.isPrivate,
    );
  }
}

abstract class ProfileLocalDataSource {
  ProfileBundleModel? getCachedProfileBundle();
  Future<void> cacheProfileBundle(ProfileBundleModel bundle);
  Future<void> clearCachedProfile();
  String? getCustomDisplayName(String uid);
  Future<void> saveCustomDisplayName(String uid, String displayName);

  ProfileCustomizationLocalData getProfileCustomization(String uid);
  Future<void> saveProfileCustomization(
    String uid,
    ProfileCustomizationLocalData data,
  );

  List<String> getRivalUids(String uid);
  Future<void> saveRivalUids(String uid, List<String> uids);

  Set<String> getCheeredTodayUids(String uid, String dateKey);
  Future<void> markCheeredToday(String uid, String dateKey, String targetUid);

  Set<String> getDismissedDuelUids(String uid);
  Future<void> addDismissedDuelUid(String uid, String peerUid);
  Future<void> removeDismissedDuelUid(String uid, String peerUid);

  ({String? weekKey, int? rank, int? lastWeekRank}) getWeekRankState(String uid);
  Future<void> saveWeekRankState(
    String uid, {
    required String weekKey,
    int? currentRank,
    int? lastWeekRank,
  });

  SocialAlertStateData getSocialAlertState(String uid);
  Future<void> saveSocialAlertState(String uid, SocialAlertStateData state);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  static const String _cacheKey = 'cached_profile_bundle_v1';
  static const String _customNameKeyPrefix = 'custom_display_name_v1_';
  static const String _customizationKeyPrefix = 'profile_customization_v1_';
  static const String _rivalsKeyPrefix = 'profile_rivals_v1_';
  static const String _dismissedDuelsKeyPrefix = 'profile_dismissed_duels_v1_';
  static const String _cheersKeyPrefix = 'profile_cheers_v1_';
  static const String _weekRankKeyPrefix = 'profile_week_rank_v1_';
  static const String _socialAlertsKeyPrefix = 'profile_social_notif_state_v1_';
  final KeyValueStorage storage;

  ProfileLocalDataSourceImpl({required this.storage});

  @override
  ProfileBundleModel? getCachedProfileBundle() {
    try {
      final raw = storage.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return ProfileBundleModel.fromMap(decoded);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode cached profile bundle',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  @override
  Future<void> cacheProfileBundle(ProfileBundleModel bundle) async {
    try {
      await storage.setString(_cacheKey, jsonEncode(bundle.toMap()));
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to cache profile bundle locally',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<void> clearCachedProfile() async {
    await storage.remove(_cacheKey);
  }

  @override
  String? getCustomDisplayName(String uid) {
    final value = storage.getString('$_customNameKeyPrefix$uid')?.trim();
    return (value != null && value.isNotEmpty) ? value : null;
  }

  @override
  Future<void> saveCustomDisplayName(String uid, String displayName) async {
    await storage.setString('$_customNameKeyPrefix$uid', displayName.trim());
  }

  @override
  ProfileCustomizationLocalData getProfileCustomization(String uid) {
    try {
      final raw = storage.getString('$_customizationKeyPrefix$uid');
      if (raw == null || raw.isEmpty) {
        return const ProfileCustomizationLocalData();
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return ProfileCustomizationLocalData.fromMap(decoded);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode profile customization cache',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return const ProfileCustomizationLocalData();
    }
  }

  @override
  Future<void> saveProfileCustomization(
    String uid,
    ProfileCustomizationLocalData data,
  ) async {
    await storage.setString(
      '$_customizationKeyPrefix$uid',
      jsonEncode(data.toMap()),
    );
  }

  @override
  List<String> getRivalUids(String uid) {
    try {
      final raw = storage.getString('$_rivalsKeyPrefix$uid');
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<String>().toList();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode rival UIDs cache',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return const [];
    }
  }

  @override
  Future<void> saveRivalUids(String uid, List<String> uids) async {
    await storage.setString(
      '$_rivalsKeyPrefix$uid',
      jsonEncode(uids.toSet().toList()),
    );
  }

  @override
  Set<String> getDismissedDuelUids(String uid) {
    try {
      final raw = storage.getString('$_dismissedDuelsKeyPrefix$uid');
      if (raw == null || raw.isEmpty) return <String>{};
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<String>().toSet();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode dismissed duel UIDs cache',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return <String>{};
    }
  }

  @override
  Future<void> addDismissedDuelUid(String uid, String peerUid) async {
    final current = getDismissedDuelUids(uid).toSet()..add(peerUid);
    await storage.setString(
      '$_dismissedDuelsKeyPrefix$uid',
      jsonEncode(current.toList()),
    );
  }

  @override
  Future<void> removeDismissedDuelUid(String uid, String peerUid) async {
    final current = getDismissedDuelUids(uid).toSet()..remove(peerUid);
    await storage.setString(
      '$_dismissedDuelsKeyPrefix$uid',
      jsonEncode(current.toList()),
    );
  }

  @override
  Set<String> getCheeredTodayUids(String uid, String dateKey) {
    try {
      final raw = storage.getString('$_cheersKeyPrefix${uid}_$dateKey');
      if (raw == null || raw.isEmpty) return const {};
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<String>().toSet();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode cheered-today UIDs cache',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return const {};
    }
  }

  @override
  Future<void> markCheeredToday(
    String uid,
    String dateKey,
    String targetUid,
  ) async {
    final current = getCheeredTodayUids(uid, dateKey).toSet()..add(targetUid);
    await storage.setString(
      '$_cheersKeyPrefix${uid}_$dateKey',
      jsonEncode(current.toList()),
    );
  }

  @override
  ({String? weekKey, int? rank, int? lastWeekRank}) getWeekRankState(
    String uid,
  ) {
    try {
      final raw = storage.getString('$_weekRankKeyPrefix$uid');
      if (raw == null || raw.isEmpty) {
        return (weekKey: null, rank: null, lastWeekRank: null);
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return (
        weekKey: map['weekKey'] as String?,
        rank: (map['rank'] as num?)?.toInt(),
        lastWeekRank: (map['lastWeekRank'] as num?)?.toInt(),
      );
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode week rank state cache',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return (weekKey: null, rank: null, lastWeekRank: null);
    }
  }

  @override
  Future<void> saveWeekRankState(
    String uid, {
    required String weekKey,
    int? currentRank,
    int? lastWeekRank,
  }) async {
    await storage.setString(
      '$_weekRankKeyPrefix$uid',
      jsonEncode({
        'weekKey': weekKey,
        'rank': ?currentRank,
        'lastWeekRank': ?lastWeekRank,
      }),
    );
  }

  @override
  SocialAlertStateData getSocialAlertState(String uid) {
    try {
      final raw = storage.getString('$_socialAlertsKeyPrefix$uid');
      if (raw == null || raw.isEmpty) {
        return const SocialAlertStateData();
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return SocialAlertStateData.fromMap(map);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode social alert state cache',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return const SocialAlertStateData();
    }
  }

  @override
  Future<void> saveSocialAlertState(
    String uid,
    SocialAlertStateData state,
  ) async {
    await storage.setString(
      '$_socialAlertsKeyPrefix$uid',
      jsonEncode(state.toMap()),
    );
  }
}
