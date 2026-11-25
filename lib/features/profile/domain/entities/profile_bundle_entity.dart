import 'package:equatable/equatable.dart';
import 'leaderboard_entry_entity.dart';
import 'user_profile_entity.dart';

class ProfileBundleEntity extends Equatable {
  final UserProfileEntity profile;
  final List<LeaderboardEntryEntity> weeklyLeaderboard;
  final List<LeaderboardEntryEntity> allTimeLeaderboard;
  final bool isCloudSynced;

  const ProfileBundleEntity({
    required this.profile,
    this.weeklyLeaderboard = const [],
    this.allTimeLeaderboard = const [],
    this.isCloudSynced = false,
  });

  ProfileBundleEntity copyWith({
    UserProfileEntity? profile,
    List<LeaderboardEntryEntity>? weeklyLeaderboard,
    List<LeaderboardEntryEntity>? allTimeLeaderboard,
    bool? isCloudSynced,
  }) {
    return ProfileBundleEntity(
      profile: profile ?? this.profile,
      weeklyLeaderboard: weeklyLeaderboard ?? this.weeklyLeaderboard,
      allTimeLeaderboard: allTimeLeaderboard ?? this.allTimeLeaderboard,
      isCloudSynced: isCloudSynced ?? this.isCloudSynced,
    );
  }

  @override
  List<Object?> get props => [
    profile,
    weeklyLeaderboard,
    allTimeLeaderboard,
    isCloudSynced,
  ];
}
