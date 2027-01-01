import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/habit_entity.dart';

class HabitModel {
  final String id;
  final String name;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;
  final int? colorValue;
  final int? index;
  final DateTime? updatedAt;
  final bool isDirty;
  final bool hasExactCreatedAt;

  const HabitModel({
    required this.id,
    required this.name,
    required this.isCompleted,
    required this.createdAt,
    this.completedAt,
    this.colorValue,
    this.index,
    this.updatedAt,
    this.isDirty = false,
    this.hasExactCreatedAt = true,
  });

  /// Normalizes a [DateTime] to whole milliseconds so local SQLite values and
  /// Firestore `Timestamp.toMillis()` match bit-for-bit.
  static DateTime normalizeTimestamp(DateTime dt) {
    return DateTime.fromMillisecondsSinceEpoch(
      dt.millisecondsSinceEpoch,
      isUtc: dt.isUtc,
    );
  }

  /// Ensures color integers satisfy Firestore rules (`0..4294967295`).
  static int? normalizeColorValue(int? value) {
    if (value == null) return null;
    if (value >= 0 && value <= 0xFFFFFFFF) return value;
    return value & 0xFFFFFFFF;
  }

  static String _parseString(dynamic value, {required String fallback}) {
    if (value == null) return fallback;
    final str = value.toString().trim();
    return str.isEmpty ? fallback : str;
  }

  static bool _parseBool(dynamic value, {required bool fallback}) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return fallback;
  }

  static int? _parseInt(dynamic value, {int? fallback}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? fallback;
    }
    return fallback;
  }

  static DateTime _parseDate(dynamic dateData, {DateTime? fallback}) {
    if (dateData == null) return normalizeTimestamp(fallback ?? DateTime.now());
    if (dateData is Timestamp) return normalizeTimestamp(dateData.toDate());
    if (dateData is DateTime) return normalizeTimestamp(dateData);
    if (dateData is String) {
      final parsed = DateTime.tryParse(dateData);
      if (parsed != null) return normalizeTimestamp(parsed);
    }
    return normalizeTimestamp(fallback ?? DateTime.now());
  }

  HabitModel copyWith({
    String? id,
    String? name,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    int? colorValue,
    bool clearColorValue = false,
    int? index,
    DateTime? updatedAt,
    bool? isDirty,
    bool? hasExactCreatedAt,
  }) {
    return HabitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      colorValue: clearColorValue ? null : (colorValue ?? this.colorValue),
      index: index ?? this.index,
      updatedAt: updatedAt ?? this.updatedAt,
      isDirty: isDirty ?? this.isDirty,
      hasExactCreatedAt: hasExactCreatedAt ?? this.hasExactCreatedAt,
    );
  }

  /// Compares the cloud-persisted content fields (ignoring `updatedAt` and
  /// local sync flags) to determine whether a Firestore write is necessary.
  bool hasSameCloudContent(HabitModel other) {
    return name == other.name &&
        isCompleted == other.isCompleted &&
        completedAt?.millisecondsSinceEpoch ==
            other.completedAt?.millisecondsSinceEpoch &&
        normalizeColorValue(colorValue) ==
            normalizeColorValue(other.colorValue) &&
        index == other.index;
  }

  factory HabitModel.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) {
      final now = normalizeTimestamp(DateTime.now());
      return HabitModel(
        id: '',
        name: 'Unnamed Habit',
        isCompleted: false,
        createdAt: now,
      );
    }

    return HabitModel(
      id: _parseString(map['id'], fallback: ''),
      name: _parseString(map['name'], fallback: 'Unnamed Habit'),
      isCompleted: _parseBool(
        map['isCompleted'] ?? map['is_completed'],
        fallback: false,
      ),
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      completedAt: (map['completedAt'] != null || map['completed_at'] != null)
          ? _parseDate(map['completedAt'] ?? map['completed_at'])
          : null,
      colorValue: normalizeColorValue(
        _parseInt(map['colorValue'] ?? map['color_value']),
      ),
      index: _parseInt(map['index'], fallback: 0) ?? 0,
      updatedAt: (map['updatedAt'] != null || map['updated_at'] != null)
          ? _parseDate(map['updatedAt'] ?? map['updated_at'])
          : null,
      isDirty: _parseBool(map['isDirty'], fallback: false),
      hasExactCreatedAt: _parseBool(
        map['hasExactCreatedAt'],
        fallback: true,
      ),
    );
  }

  // Modern Firestore-specific factory with safe parsing and legacy key fallbacks
  factory HabitModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final map = rawData is Map<String, dynamic> ? rawData : <String, dynamic>{};
    final rawCreatedAt = map['createdAt'] ?? map['created_at'];
    final rawCompletedAt = map['completedAt'] ?? map['completed_at'];
    final rawColorValue = map['colorValue'] ?? map['color_value'];

    return HabitModel(
      id: doc.id,
      name: _parseString(map['name'], fallback: 'Unnamed Habit'),
      isCompleted: _parseBool(
        map['isCompleted'] ?? map['is_completed'],
        fallback: false,
      ),
      createdAt: _parseDate(rawCreatedAt),
      completedAt: rawCompletedAt != null ? _parseDate(rawCompletedAt) : null,
      colorValue: normalizeColorValue(_parseInt(rawColorValue)),
      index: _parseInt(map['index'], fallback: 0) ?? 0,
      updatedAt: (map['updatedAt'] ?? map['updated_at']) != null
          ? _parseDate(map['updatedAt'] ?? map['updated_at'])
          : null,
      isDirty: false,
      hasExactCreatedAt: rawCreatedAt != null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isCompleted': isCompleted,
      'createdAt': normalizeTimestamp(createdAt).toIso8601String(),
      'completedAt': completedAt != null
          ? normalizeTimestamp(completedAt!).toIso8601String()
          : null,
      'colorValue': normalizeColorValue(colorValue),
      'index': index,
      'updatedAt': updatedAt != null
          ? normalizeTimestamp(updatedAt!).toIso8601String()
          : null,
      'isDirty': isDirty,
      'hasExactCreatedAt': hasExactCreatedAt,
    };
  }

  // Canonical Firestore payload conforming strictly to firestore.rules.
  Map<String, dynamic> toFirestore({
    DateTime? createdAtOverride,
    bool includeCreatedAt = true,
  }) {
    final effectiveCreatedAt = normalizeTimestamp(
      createdAtOverride ?? createdAt,
    );
    return {
      'name': name,
      'isCompleted': isCompleted,
      if (includeCreatedAt) 'createdAt': Timestamp.fromDate(effectiveCreatedAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(normalizeTimestamp(completedAt!))
          : null,
      'colorValue': normalizeColorValue(colorValue),
      'index': index,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  HabitEntity toEntity() {
    return HabitEntity(
      id: id,
      name: name,
      isCompleted: isCompleted,
      createdAt: createdAt,
      completedAt: completedAt,
      colorValue: colorValue,
      index: index,
      updatedAt: updatedAt,
    );
  }

  factory HabitModel.fromEntity(HabitEntity entity) {
    return HabitModel(
      id: entity.id,
      name: entity.name,
      isCompleted: entity.isCompleted,
      createdAt: entity.createdAt,
      completedAt: entity.completedAt,
      colorValue: entity.colorValue,
      index: entity.index,
      updatedAt: entity.updatedAt,
    );
  }

  // Deprecated: Used for migration from old list format with safety bounds
  factory HabitModel.fromLocalFormat(List<dynamic> data) {
    final name = data.isNotEmpty
        ? data[0]?.toString() ?? 'Unnamed Habit'
        : 'Unnamed Habit';
    final isCompleted = data.length > 1
        ? _parseBool(data[1], fallback: false)
        : false;
    final now = normalizeTimestamp(DateTime.now());

    return HabitModel(
      id: now.millisecondsSinceEpoch.toString(),
      name: name,
      isCompleted: isCompleted,
      createdAt: now,
    );
  }
}
