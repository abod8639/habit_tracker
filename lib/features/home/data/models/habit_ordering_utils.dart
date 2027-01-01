import 'dart:math';
import 'package:habit_tracker/features/home/data/models/date_time.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';

/// Deterministic ordering, sequential indexing, ID generation, and `startDay`
/// resolution helpers shared between local storage and Firestore sync.
class HabitOrderingUtils {
  HabitOrderingUtils._();

  static final Random _random = Random();
  static int _sequence = 0;

  /// Generates a collision-resistant Firestore-safe document ID without
  /// relying on `models.length` or platform-dependent `String.hashCode`.
  static String generateHabitId(DateTime now) {
    _sequence = (_sequence + 1) & 0xFFFF;
    final rand = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final seq = _sequence.toRadixString(16).padLeft(4, '0');
    return '${now.millisecondsSinceEpoch}_${seq}_$rand';
  }

  /// Computes the next strictly increasing index above all existing habits.
  static int nextIndex(Iterable<HabitModel> habits) {
    int maxIdx = -1;
    for (final h in habits) {
      final idx = h.index;
      if (idx != null && idx > maxIdx) {
        maxIdx = idx;
      }
    }
    return maxIdx + 1;
  }

  /// Sorts habits deterministically by `(index, createdAt, id)` so duplicate
  /// legacy indices always resolve to a stable order across devices.
  static List<HabitModel> sortDeterministically(Iterable<HabitModel> habits) {
    final sorted = List<HabitModel>.from(habits);
    sorted.sort((a, b) {
      final idxCmp = (a.index ?? 0).compareTo(b.index ?? 0);
      if (idxCmp != 0) return idxCmp;
      final createdCmp = a.createdAt.millisecondsSinceEpoch.compareTo(
        b.createdAt.millisecondsSinceEpoch,
      );
      if (createdCmp != 0) return createdCmp;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  /// Assigns sequential `0..n-1` indices to [habits] in their current list
  /// order, returning both the normalized list and the subset of habits whose
  /// `index` actually changed.
  static ({List<HabitModel> habits, List<HabitModel> changed})
  normalizeIndices(
    List<HabitModel> habits, {
    DateTime? updatedAtForChanged,
    bool markChangedDirty = false,
  }) {
    final normalized = <HabitModel>[];
    final changed = <HabitModel>[];

    for (int i = 0; i < habits.length; i++) {
      final h = habits[i];
      if (h.index != i) {
        final updated = h.copyWith(
          index: i,
          updatedAt: updatedAtForChanged ?? h.updatedAt,
          isDirty: markChangedDirty ? true : h.isDirty,
        );
        normalized.add(updated);
        changed.add(updated);
      } else {
        normalized.add(h);
      }
    }

    return (habits: normalized, changed: changed);
  }

  /// Validates an 8-digit `YYYYMMDD` calendar date string.
  static bool isValidDateKey(String? value) {
    if (value == null || value.length != 8) return false;
    final yyyy = int.tryParse(value.substring(0, 4));
    final mm = int.tryParse(value.substring(4, 6));
    final dd = int.tryParse(value.substring(6, 8));
    if (yyyy == null || mm == null || dd == null) return false;
    if (yyyy < 2000 || mm < 1 || mm > 12 || dd < 1 || dd > 31) return false;
    return true;
  }

  /// Returns the earliest valid `YYYYMMDD` date string across candidate strings
  /// and optional habit creation timestamps.
  static String? resolveEarliestStartDay({
    Iterable<String?> dateKeys = const [],
    Iterable<HabitModel> habits = const [],
  }) {
    String? earliest;

    void consider(String? candidate) {
      if (!isValidDateKey(candidate)) return;
      if (earliest == null || candidate!.compareTo(earliest!) < 0) {
        earliest = candidate;
      }
    }

    for (final key in dateKeys) {
      consider(key);
    }
    for (final habit in habits) {
      consider(convertDateTimeToString(habit.createdAt));
    }

    return earliest;
  }
}
