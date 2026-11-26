import 'package:equatable/equatable.dart';
import 'friend_request_entity.dart';
import 'leaderboard_entry_entity.dart';
import 'rival_duel_entity.dart';
import 'user_profile_entity.dart';

class ProfileBundleEntity extends Equatable {
  final UserProfileEntity profile;
  final List<LeaderboardEntryEntity> weeklyLeaderboard;
  final List<LeaderboardEntryEntity> allTimeLeaderboard;
  final List<LeaderboardEntryEntity> leagueLeaderboard;
  final List<LeaderboardEntryEntity> rivalsLeaderboard;
  final List<DuelViewEntity> duels;
  final List<FriendRequestEntity> friendRequests;
  final Set<String> cheeredTodayUids;
  final bool isCloudSynced;

  const ProfileBundleEntity({
    required this.profile,
    this.weeklyLeaderboard = const [],
    this.allTimeLeaderboard = const [],
    this.leagueLeaderboard = const [],
    this.rivalsLeaderboard = const [],
    this.duels = const [],
    this.friendRequests = const [],
    this.cheeredTodayUids = const {},
    this.isCloudSynced = false,
  });

  List<FriendRequestEntity> get incomingFriendRequests => friendRequests
      .where((r) => r.isIncomingFor(profile.uid))
      .toList();

  List<FriendRequestEntity> get outgoingFriendRequests => friendRequests
      .where((r) => r.isOutgoingFor(profile.uid))
      .toList();

  int get pendingRequestsCount => incomingFriendRequests.length;

  ProfileBundleEntity copyWith({
    UserProfileEntity? profile,
    List<LeaderboardEntryEntity>? weeklyLeaderboard,
    List<LeaderboardEntryEntity>? allTimeLeaderboard,
    List<LeaderboardEntryEntity>? leagueLeaderboard,
    List<LeaderboardEntryEntity>? rivalsLeaderboard,
    List<DuelViewEntity>? duels,
    List<FriendRequestEntity>? friendRequests,
    Set<String>? cheeredTodayUids,
    bool? isCloudSynced,
  }) {
    return ProfileBundleEntity(
      profile: profile ?? this.profile,
      weeklyLeaderboard: weeklyLeaderboard ?? this.weeklyLeaderboard,
      allTimeLeaderboard: allTimeLeaderboard ?? this.allTimeLeaderboard,
      leagueLeaderboard: leagueLeaderboard ?? this.leagueLeaderboard,
      rivalsLeaderboard: rivalsLeaderboard ?? this.rivalsLeaderboard,
      duels: duels ?? this.duels,
      friendRequests: friendRequests ?? this.friendRequests,
      cheeredTodayUids: cheeredTodayUids ?? this.cheeredTodayUids,
      isCloudSynced: isCloudSynced ?? this.isCloudSynced,
    );
  }

  @override
  List<Object?> get props => [
    profile,
    weeklyLeaderboard,
    allTimeLeaderboard,
    leagueLeaderboard,
    rivalsLeaderboard,
    duels,
    friendRequests,
    cheeredTodayUids,
    isCloudSynced,
  ];
}
