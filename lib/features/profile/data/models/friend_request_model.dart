import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/friend_request_entity.dart';

class FriendRequestModel {
  final String id;
  final String senderUid;
  final String senderName;
  final String? senderPhotoUrl;
  final String senderFriendCode;
  final String targetUid;
  final String targetName;
  final String targetFriendCode;
  final FriendRequestStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const FriendRequestModel({
    required this.id,
    required this.senderUid,
    required this.senderName,
    this.senderPhotoUrl,
    required this.senderFriendCode,
    required this.targetUid,
    required this.targetName,
    required this.targetFriendCode,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory FriendRequestModel.fromEntity(FriendRequestEntity entity) {
    return FriendRequestModel(
      id: entity.id,
      senderUid: entity.senderUid,
      senderName: entity.senderName,
      senderPhotoUrl: entity.senderPhotoUrl,
      senderFriendCode: entity.senderFriendCode,
      targetUid: entity.targetUid,
      targetName: entity.targetName,
      targetFriendCode: entity.targetFriendCode,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  FriendRequestEntity toEntity() {
    return FriendRequestEntity(
      id: id,
      senderUid: senderUid,
      senderName: senderName,
      senderPhotoUrl: senderPhotoUrl,
      senderFriendCode: senderFriendCode,
      targetUid: targetUid,
      targetName: targetName,
      targetFriendCode: targetFriendCode,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  FriendRequestModel copyWith({
    String? id,
    String? senderUid,
    String? senderName,
    String? senderPhotoUrl,
    String? senderFriendCode,
    String? targetUid,
    String? targetName,
    String? targetFriendCode,
    FriendRequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FriendRequestModel(
      id: id ?? this.id,
      senderUid: senderUid ?? this.senderUid,
      senderName: senderName ?? this.senderName,
      senderPhotoUrl: senderPhotoUrl ?? this.senderPhotoUrl,
      senderFriendCode: senderFriendCode ?? this.senderFriendCode,
      targetUid: targetUid ?? this.targetUid,
      targetName: targetName ?? this.targetName,
      targetFriendCode: targetFriendCode ?? this.targetFriendCode,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory FriendRequestModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    DateTime? parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is DateTime) return raw;
      if (raw is String) return DateTime.tryParse(raw);
      return null;
    }

    return FriendRequestModel(
      id: (map['id'] as String?) ?? docId ?? '',
      senderUid: map['senderUid'] as String? ?? '',
      senderName: map['senderName'] as String? ?? 'Friend',
      senderPhotoUrl: map['senderPhotoUrl'] as String?,
      senderFriendCode: map['senderFriendCode'] as String? ?? '',
      targetUid: map['targetUid'] as String? ?? '',
      targetName: map['targetName'] as String? ?? 'User',
      targetFriendCode: map['targetFriendCode'] as String? ?? '',
      status: FriendRequestStatus.fromName(map['status'] as String?),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderUid': senderUid,
      'senderName': senderName,
      if (senderPhotoUrl != null) 'senderPhotoUrl': senderPhotoUrl,
      'senderFriendCode': senderFriendCode,
      'targetUid': targetUid,
      'targetName': targetName,
      'targetFriendCode': targetFriendCode,
      'status': status.name,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestoreCreateMap() {
    return {
      'id': id,
      'senderUid': senderUid,
      'senderName': senderName,
      'senderPhotoUrl': senderPhotoUrl,
      'senderFriendCode': senderFriendCode,
      'targetUid': targetUid,
      'targetName': targetName,
      'targetFriendCode': targetFriendCode,
      'status': FriendRequestStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
