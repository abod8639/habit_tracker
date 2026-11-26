import 'package:equatable/equatable.dart';
import 'leaderboard_entry_entity.dart';

enum DuelStatus {
  pending,
  active,
  declined;

  static DuelStatus fromName(String? value) {
    for (final status in DuelStatus.values) {
      if (status.name == value) return status;
    }
    return DuelStatus.pending;
  }
}

class DuelEntity extends Equatable {
  final String id;
  final String challengerUid;
  final String challengerName;
  final String opponentUid;
  final String opponentName;
  final String weekKey;
  final DuelStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DuelEntity({
    required this.id,
    required this.challengerUid,
    required this.challengerName,
    required this.opponentUid,
    required this.opponentName,
    required this.weekKey,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  static String deterministicId({
    required String weekKey,
    required String uidA,
    required String uidB,
  }) {
    final pair = [uidA, uidB]..sort();
    return '${weekKey}_${pair[0]}_${pair[1]}';
  }

  bool isChallenger(String uid) => challengerUid == uid;
  bool isIncomingFor(String uid) =>
      opponentUid == uid && status == DuelStatus.pending;

  String opponentUidFor(String myUid) =>
      challengerUid == myUid ? opponentUid : challengerUid;

  String opponentNameFor(String myUid) =>
      challengerUid == myUid ? opponentName : challengerName;

  DuelEntity copyWith({
    String? id,
    String? challengerUid,
    String? challengerName,
    String? opponentUid,
    String? opponentName,
    String? weekKey,
    DuelStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DuelEntity(
      id: id ?? this.id,
      challengerUid: challengerUid ?? this.challengerUid,
      challengerName: challengerName ?? this.challengerName,
      opponentUid: opponentUid ?? this.opponentUid,
      opponentName: opponentName ?? this.opponentName,
      weekKey: weekKey ?? this.weekKey,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    challengerUid,
    challengerName,
    opponentUid,
    opponentName,
    weekKey,
    status,
    createdAt,
    updatedAt,
  ];
}

class DuelViewEntity extends Equatable {
  final DuelEntity duel;
  final LeaderboardEntryEntity me;
  final LeaderboardEntryEntity opponent;

  const DuelViewEntity({
    required this.duel,
    required this.me,
    required this.opponent,
  });

  int get myWeeklyXp => me.weeklyXp;
  int get opponentWeeklyXp => opponent.weeklyXp;
  int get xpDifference => myWeeklyXp - opponentWeeklyXp;
  bool get isLeading => myWeeklyXp > opponentWeeklyXp;
  bool get isTied => myWeeklyXp == opponentWeeklyXp;

  @override
  List<Object?> get props => [duel, me, opponent];
}
