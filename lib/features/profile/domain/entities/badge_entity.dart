import 'package:equatable/equatable.dart';

enum BadgeCategory {
  streak,
  consistency,
  milestone,
  competition;

  static BadgeCategory fromName(String? name) {
    for (final cat in BadgeCategory.values) {
      if (cat.name == name) return cat;
    }
    return BadgeCategory.milestone;
  }
}

enum BadgeRarity {
  common,
  rare,
  epic,
  legendary;

  static BadgeRarity fromName(String? name) {
    for (final rarity in BadgeRarity.values) {
      if (rarity.name == name) return rarity;
    }
    return BadgeRarity.common;
  }
}

class BadgeEntity extends Equatable {
  final String id;
  final BadgeCategory category;
  final BadgeRarity rarity;
  final int targetValue;
  final int currentValue;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const BadgeEntity({
    required this.id,
    required this.category,
    required this.rarity,
    required this.targetValue,
    required this.currentValue,
    required this.isUnlocked,
    this.unlockedAt,
  });

  double get progress {
    if (targetValue <= 0) return isUnlocked ? 1.0 : 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  BadgeEntity copyWith({
    String? id,
    BadgeCategory? category,
    BadgeRarity? rarity,
    int? targetValue,
    int? currentValue,
    bool? isUnlocked,
    DateTime? unlockedAt,
  }) {
    return BadgeEntity(
      id: id ?? this.id,
      category: category ?? this.category,
      rarity: rarity ?? this.rarity,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    category,
    rarity,
    targetValue,
    currentValue,
    isUnlocked,
    unlockedAt,
  ];
}
