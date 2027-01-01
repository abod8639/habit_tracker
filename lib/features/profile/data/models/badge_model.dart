import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/badge_entity.dart';

class BadgeModel {
  final String id;
  final BadgeCategory category;
  final BadgeRarity rarity;
  final int targetValue;
  final int currentValue;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const BadgeModel({
    required this.id,
    required this.category,
    required this.rarity,
    required this.targetValue,
    required this.currentValue,
    required this.isUnlocked,
    this.unlockedAt,
  });

  factory BadgeModel.fromEntity(BadgeEntity entity) {
    return BadgeModel(
      id: entity.id,
      category: entity.category,
      rarity: entity.rarity,
      targetValue: entity.targetValue,
      currentValue: entity.currentValue,
      isUnlocked: entity.isUnlocked,
      unlockedAt: entity.unlockedAt,
    );
  }

  BadgeEntity toEntity() {
    return BadgeEntity(
      id: id,
      category: category,
      rarity: rarity,
      targetValue: targetValue,
      currentValue: currentValue,
      isUnlocked: isUnlocked,
      unlockedAt: unlockedAt,
    );
  }

  factory BadgeModel.fromMap(Map<String, dynamic> map) {
    final unlockedAtStr = map['unlockedAt'] as String?;
    return BadgeModel(
      id: map['id'] as String? ?? '',
      category: BadgeCategory.fromName(map['category'] as String?),
      rarity: BadgeRarity.fromName(map['rarity'] as String?),
      targetValue: (map['targetValue'] as num?)?.toInt() ?? 1,
      currentValue: (map['currentValue'] as num?)?.toInt() ?? 0,
      isUnlocked: map['isUnlocked'] as bool? ?? false,
      unlockedAt:
          unlockedAtStr != null ? DateTime.tryParse(unlockedAtStr) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category.name,
      'rarity': rarity.name,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'isUnlocked': isUnlocked,
      if (unlockedAt != null) 'unlockedAt': unlockedAt!.toIso8601String(),
    };
  }

  factory BadgeModel.fromFirestoreUnlockMap(
    Map<String, dynamic> map, {
    required String docId,
  }) {
    final rawUnlockedAt = map['unlockedAt'];
    DateTime? unlockedAt;
    if (rawUnlockedAt is Timestamp) {
      unlockedAt = rawUnlockedAt.toDate();
    } else if (rawUnlockedAt is DateTime) {
      unlockedAt = rawUnlockedAt;
    } else if (rawUnlockedAt is String) {
      unlockedAt = DateTime.tryParse(rawUnlockedAt);
    }

    return BadgeModel(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : docId,
      category: BadgeCategory.fromName(map['category'] as String?),
      rarity: BadgeRarity.fromName(map['rarity'] as String?),
      targetValue: 1,
      currentValue: 1,
      isUnlocked: unlockedAt != null,
      unlockedAt: unlockedAt,
    );
  }

  Map<String, dynamic> toFirestoreUnlockMap() {
    final unlockTime = unlockedAt;
    if (unlockTime == null) {
      throw StateError(
        'Cannot serialize badge "$id" to Firestore without unlockedAt timestamp.',
      );
    }
    final normalized = DateTime.fromMillisecondsSinceEpoch(
      unlockTime.millisecondsSinceEpoch,
      isUtc: unlockTime.isUtc,
    );
    return {
      'id': id,
      'category': category.name,
      'rarity': rarity.name,
      'unlockedAt': Timestamp.fromDate(normalized),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
