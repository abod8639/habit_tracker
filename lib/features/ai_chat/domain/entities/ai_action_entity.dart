/// Domain entity representing an autonomous action executed by the AI coach.
enum AiActionType {
  createHabit,
  createRoutine,
  completeHabit,
  updateHabit,
  deleteHabit,
  scheduleReminder,
  analyzePerformance,
}

enum AiActionStatus {
  completed,
  undone,
  cancelled,
  failed,
}

class AiActionEntity {
  final String id;
  final AiActionType type;
  final String title;
  final String? habitName;
  final List<String>? habitNames;
  final Map<String, dynamic> payload;
  final DateTime timestamp;
  final AiActionStatus status;

  const AiActionEntity({
    required this.id,
    required this.type,
    required this.title,
    this.habitName,
    this.habitNames,
    this.payload = const {},
    required this.timestamp,
    this.status = AiActionStatus.completed,
  });

  AiActionEntity copyWith({
    String? id,
    AiActionType? type,
    String? title,
    String? habitName,
    List<String>? habitNames,
    Map<String, dynamic>? payload,
    DateTime? timestamp,
    AiActionStatus? status,
  }) {
    return AiActionEntity(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      habitName: habitName ?? this.habitName,
      habitNames: habitNames ?? this.habitNames,
      payload: payload ?? this.payload,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      if (habitName != null) 'habitName': habitName,
      if (habitNames != null) 'habitNames': habitNames,
      'payload': payload,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
    };
  }

  factory AiActionEntity.fromJson(Map<String, dynamic> json) {
    return AiActionEntity(
      id: json['id']?.toString() ?? '',
      type: _parseType(json['type']),
      title: json['title']?.toString() ?? '',
      habitName: json['habitName']?.toString(),
      habitNames: (json['habitNames'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      payload: (json['payload'] as Map<String, dynamic>?) ?? {},
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      status: _parseStatus(json['status']),
    );
  }

  static AiActionType _parseType(dynamic value) {
    if (value is String) {
      for (final t in AiActionType.values) {
        if (t.name == value) return t;
      }
    }
    return AiActionType.createHabit;
  }

  static AiActionStatus _parseStatus(dynamic value) {
    if (value is String) {
      for (final s in AiActionStatus.values) {
        if (s.name == value) return s;
      }
    }
    return AiActionStatus.completed;
  }
}
