import 'package:equatable/equatable.dart';

class XpBreakdownEntity extends Equatable {
  final int baseXp;
  final int perfectBonusXp;
  final int streakMultiplierBonusXp;
  final int achievementBonusXp;
  final double currentMultiplier;

  const XpBreakdownEntity({
    this.baseXp = 0,
    this.perfectBonusXp = 0,
    this.streakMultiplierBonusXp = 0,
    this.achievementBonusXp = 0,
    this.currentMultiplier = 1.0,
  });

  int get totalXp =>
      baseXp + perfectBonusXp + streakMultiplierBonusXp + achievementBonusXp;

  @override
  List<Object?> get props => [
    baseXp,
    perfectBonusXp,
    streakMultiplierBonusXp,
    achievementBonusXp,
    currentMultiplier,
  ];
}

class WeeklyQuestEntity extends Equatable {
  final String id;
  final int currentValue;
  final int targetValue;
  final String svgPath;
  final int rewardXp;

  const WeeklyQuestEntity({
    required this.id,
    required this.currentValue,
    required this.targetValue,
    required this.svgPath,
    this.rewardXp = 0,
  });

  bool get isCompleted => currentValue >= targetValue;

  double get progress {
    if (targetValue <= 0) return isCompleted ? 1.0 : 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [id, currentValue, targetValue, svgPath, rewardXp];
}
