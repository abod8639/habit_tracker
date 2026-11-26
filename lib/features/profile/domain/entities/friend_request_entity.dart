import 'package:equatable/equatable.dart';

enum FriendRequestStatus {
  pending,
  accepted,
  declined;

  static FriendRequestStatus fromName(String? value) {
    for (final status in FriendRequestStatus.values) {
      if (status.name == value) return status;
    }
    return FriendRequestStatus.pending;
  }
}

class FriendRequestEntity extends Equatable {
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

  const FriendRequestEntity({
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

  static String deterministicId({
    required String senderUid,
    required String targetUid,
  }) {
    return '${senderUid.trim()}_${targetUid.trim()}';
  }

  bool get isPending => status == FriendRequestStatus.pending;
  bool get isAccepted => status == FriendRequestStatus.accepted;
  bool get isDeclined => status == FriendRequestStatus.declined;

  bool isIncomingFor(String myUid) =>
      targetUid == myUid && status == FriendRequestStatus.pending;

  bool isOutgoingFor(String myUid) =>
      senderUid == myUid && status == FriendRequestStatus.pending;

  FriendRequestEntity copyWith({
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
    return FriendRequestEntity(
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

  @override
  List<Object?> get props => [
    id,
    senderUid,
    senderName,
    senderPhotoUrl,
    senderFriendCode,
    targetUid,
    targetName,
    targetFriendCode,
    status,
    createdAt,
    updatedAt,
  ];
}
