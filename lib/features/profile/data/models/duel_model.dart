import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/rival_duel_entity.dart';
import 'leaderboard_entry_model.dart';

class DuelModel {
  final String id;
  final String challengerUid;
  final String challengerName;
  final String opponentUid;
  final String opponentName;
  final String weekKey;
  final DuelStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DuelModel({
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

  factory DuelModel.fromEntity(DuelEntity entity) {
    return DuelModel(
      id: entity.id,
      challengerUid: entity.challengerUid,
      challengerName: entity.challengerName,
      opponentUid: entity.opponentUid,
      opponentName: entity.opponentName,
      weekKey: entity.weekKey,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  DuelEntity toEntity() {
    return DuelEntity(
      id: id,
      challengerUid: challengerUid,
      challengerName: challengerName,
      opponentUid: opponentUid,
      opponentName: opponentName,
      weekKey: weekKey,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory DuelModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    DateTime? parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is DateTime) return raw;
      if (raw is String) return DateTime.tryParse(raw);
      return null;
    }

    return DuelModel(
      id: (map['id'] as String?) ?? docId ?? '',
      challengerUid: map['challengerUid'] as String? ?? '',
      challengerName: map['challengerName'] as String? ?? 'Challenger',
      opponentUid: map['opponentUid'] as String? ?? '',
      opponentName: map['opponentName'] as String? ?? 'Opponent',
      weekKey: map['weekKey'] as String? ?? '',
      status: DuelStatus.fromName(map['status'] as String?),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'challengerUid': challengerUid,
      'challengerName': challengerName,
      'opponentUid': opponentUid,
      'opponentName': opponentName,
      'weekKey': weekKey,
      'status': status.name,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestoreCreateMap() {
    return {
      'id': id,
      'challengerUid': challengerUid,
      'challengerName': challengerName,
      'opponentUid': opponentUid,
      'opponentName': opponentName,
      'participants': [challengerUid, opponentUid],
      'weekKey': weekKey,
      'status': status.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class DuelViewModel {
  final DuelModel duel;
  final LeaderboardEntryModel me;
  final LeaderboardEntryModel opponent;

  const DuelViewModel({
    required this.duel,
    required this.me,
    required this.opponent,
  });

  factory DuelViewModel.fromEntity(DuelViewEntity entity) {
    return DuelViewModel(
      duel: DuelModel.fromEntity(entity.duel),
      me: LeaderboardEntryModel.fromEntity(entity.me),
      opponent: LeaderboardEntryModel.fromEntity(entity.opponent),
    );
  }

  DuelViewEntity toEntity() {
    return DuelViewEntity(
      duel: duel.toEntity(),
      me: me.toEntity(),
      opponent: opponent.toEntity(),
    );
  }

  factory DuelViewModel.fromMap(Map<String, dynamic> map) {
    return DuelViewModel(
      duel: DuelModel.fromMap(
        Map<String, dynamic>.from(map['duel'] as Map? ?? const {}),
      ),
      me: LeaderboardEntryModel.fromMap(
        Map<String, dynamic>.from(map['me'] as Map? ?? const {}),
      ),
      opponent: LeaderboardEntryModel.fromMap(
        Map<String, dynamic>.from(map['opponent'] as Map? ?? const {}),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {'duel': duel.toMap(), 'me': me.toMap(), 'opponent': opponent.toMap()};
  }
}
