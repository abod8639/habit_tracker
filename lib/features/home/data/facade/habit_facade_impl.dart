import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/contracts/habit_facade_contract.dart';
import 'package:habit_tracker/core/events/app_event_bus.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';

/// Concrete implementation of [IHabitFacade] decoupling external features
/// from internal implementation details of the home module.
class HabitFacadeImpl implements IHabitFacade {
  final Ref _ref;

  HabitFacadeImpl(this._ref);

  /// Registers this implementation with the core contract registry.
  static void register() {
    registerHabitFacadeFactory((ref) => HabitFacadeImpl(ref));
  }

  static String _normalizeArabicAndText(String input) {
    var text = input.trim().toLowerCase();
    // Strip Arabic diacritics / tashkeel: fatha, damma, kasra, sukun, shadda, tanween
    text = text.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
    // Normalize Alefs: أ, إ, آ, ٱ -> ا
    text = text.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
    // Normalize Taa Marbuta: ة -> ه
    text = text.replaceAll('ة', 'ه');
    // Normalize Alif Maqsura: ى -> ي
    text = text.replaceAll('ى', 'ي');
    // Normalize Tatweel: ـ
    text = text.replaceAll('ـ', '');
    return text.trim();
  }

  static String _stripDefiniteArticle(String text) {
    if (text.startsWith('ال') && text.length > 2) {
      return text.substring(2).trim();
    }
    return text;
  }

  HabitEntity? _findHabitByName(String name) {
    final habitState = _ref.read(habitNotifierProvider);
    final rawQuery = name.trim();
    if (rawQuery.isEmpty) return null;

    final cleanQuery = rawQuery.toLowerCase();

    // 1. Exact raw match (case insensitive)
    for (final h in habitState.habits) {
      if (h.name.trim().toLowerCase() == cleanQuery) return h;
    }

    // 2. Normalized Arabic match (alef/taa-marbuta/tashkeel/case)
    final normQuery = _normalizeArabicAndText(rawQuery);
    for (final h in habitState.habits) {
      if (_normalizeArabicAndText(h.name) == normQuery) return h;
    }

    // 3. Normalized stripped "ال" prefix match
    final bareQuery = _stripDefiniteArticle(normQuery);
    for (final h in habitState.habits) {
      final bareHabit = _stripDefiniteArticle(_normalizeArabicAndText(h.name));
      if (bareHabit == bareQuery) return h;
    }

    // 4. Contains match on normalized strings
    for (final h in habitState.habits) {
      final normH = _normalizeArabicAndText(h.name);
      if (normH.contains(normQuery) || normQuery.contains(normH)) return h;
    }

    // 5. Contains match on stripped strings
    for (final h in habitState.habits) {
      final bareHabit = _stripDefiniteArticle(_normalizeArabicAndText(h.name));
      if (bareHabit.contains(bareQuery) || bareQuery.contains(bareHabit)) return h;
    }

    return null;
  }

  @override
  Future<HabitSummaryDto?> findHabitByName(String name) async {
    final habit = _findHabitByName(name);
    if (habit == null) return null;
    return HabitSummaryDto(
      id: habit.id,
      name: habit.name,
      isCompleted: habit.isCompleted,
      color: Color(habit.colorValue ?? 0xFF4CAF50),
    );
  }

  @override
  Future<List<HabitSummaryDto>> getHabitsSummary() async {
    final habitState = _ref.read(habitNotifierProvider);
    return habitState.habits
        .map(
          (h) => HabitSummaryDto(
            id: h.id,
            name: h.name,
            isCompleted: h.isCompleted,
            color: Color(h.colorValue ?? 0xFF4CAF50),
          ),
        )
        .toList();
  }

  @override
  Future<HabitContextDto> getHabitContext() async {
    final habitState = _ref.read(habitNotifierProvider);
    final notifier = _ref.read(habitNotifierProvider.notifier);

    return HabitContextDto(
      habits: habitState.habits
          .map(
            (h) => HabitSummaryDto(
              id: h.id,
              name: h.name,
              isCompleted: h.isCompleted,
              color: Color(h.colorValue ?? 0xFF4CAF50),
            ),
          )
          .toList(),
      streak: habitState.streak,
      bestStreak: habitState.bestStreak,
      startDay: notifier.getStartDay(),
      heatmap: habitState.heatmapDateSet,
    );
  }

  @override
  Future<void> addHabits(List<String> names, {List<Color>? colors}) async {
    final notifier = _ref.read(habitNotifierProvider.notifier);
    await notifier.addMultipleHabits(names);

    // Fire decoupled asynchronous event
    final eventBus = _ref.read(appEventBusProvider);
    eventBus.fire(HabitsBatchCreatedEvent(habitNames: names));
  }

  @override
  Future<List<String>> getExistingHabitNames() async {
    final habitState = _ref.read(habitNotifierProvider);
    return habitState.habits.map((h) => h.name).toList();
  }

  @override
  Future<bool> addSingleHabit(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;

    final notifier = _ref.read(habitNotifierProvider.notifier);
    await notifier.addHabit(trimmed);

    final created = _findHabitByName(trimmed);
    final eventBus = _ref.read(appEventBusProvider);
    eventBus.fire(HabitCreatedEvent(
      habitId: created?.id ?? '',
      habitName: trimmed,
    ));
    return true;
  }

  @override
  Future<bool> toggleHabitByName(String name, {bool? isCompleted}) async {
    final habit = _findHabitByName(name);
    if (habit == null) return false;

    final targetCompleted = isCompleted ?? !habit.isCompleted;
    if (habit.isCompleted == targetCompleted) {
      return true;
    }

    final notifier = _ref.read(habitNotifierProvider.notifier);
    await notifier.toggleHabit(habit.id, targetCompleted);

    final eventBus = _ref.read(appEventBusProvider);
    eventBus.fire(HabitToggledEvent(
      habitId: habit.id,
      isCompleted: targetCompleted,
      date: DateTime.now(),
    ));
    return true;
  }

  @override
  Future<bool> editHabitByName(String oldName, String newName) async {
    final trimmedNew = newName.trim();
    if (trimmedNew.isEmpty) return false;

    final habit = _findHabitByName(oldName);
    if (habit == null) return false;

    final notifier = _ref.read(habitNotifierProvider.notifier);
    await notifier.editHabit(habit.id, trimmedNew);

    final eventBus = _ref.read(appEventBusProvider);
    eventBus.fire(HabitUpdatedEvent(
      habitId: habit.id,
      newName: trimmedNew,
    ));
    return true;
  }

  @override
  Future<bool> deleteHabitByName(String name) async {
    final habit = _findHabitByName(name);
    if (habit == null) return false;

    final notifier = _ref.read(habitNotifierProvider.notifier);
    await notifier.deleteHabit(habit.id);

    final eventBus = _ref.read(appEventBusProvider);
    eventBus.fire(HabitDeletedEvent(habitId: habit.id));
    return true;
  }

  @override
  Future<Map<String, dynamic>> getHabitPerformanceAnalytics({int days = 30}) async {
    final habitState = _ref.read(habitNotifierProvider);
    final habits = habitState.habits;
    final heatmap = habitState.heatmapDateSet;

    final totalHabits = habits.length;
    final completedToday = habits.where((h) => h.isCompleted).length;
    final double completionRateToday =
        totalHabits == 0 ? 0.0 : (completedToday / totalHabits) * 100;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cutoffDate = today.subtract(Duration(days: days));

    int recordedDays = 0;
    int totalScoreSum = 0;
    int weekdayScoreSum = 0;
    int weekdayDaysCount = 0;
    int weekendScoreSum = 0;
    int weekendDaysCount = 0;

    for (final entry in heatmap.entries) {
      final date = DateTime(entry.key.year, entry.key.month, entry.key.day);
      if (date.isAfter(cutoffDate) || date.isAtSameMomentAs(cutoffDate)) {
        recordedDays++;
        final score = entry.value;
        totalScoreSum += score;

        final weekday = date.weekday;
        final isWeekend = weekday == DateTime.friday ||
            weekday == DateTime.saturday ||
            weekday == DateTime.sunday;

        if (isWeekend) {
          weekendDaysCount++;
          weekendScoreSum += score;
        } else {
          weekdayDaysCount++;
          weekdayScoreSum += score;
        }
      }
    }

    final double avgHeatmapScore =
        recordedDays == 0 ? 0.0 : (totalScoreSum / recordedDays);
    final double avgWeekdayScore =
        weekdayDaysCount == 0 ? 0.0 : (weekdayScoreSum / weekdayDaysCount);
    final double avgWeekendScore =
        weekendDaysCount == 0 ? 0.0 : (weekendScoreSum / weekendDaysCount);

    return {
      'totalHabits': totalHabits,
      'completedToday': completedToday,
      'completionRateToday': completionRateToday.round(),
      'currentStreak': habitState.streak,
      'bestStreak': habitState.bestStreak,
      'evaluatedDays': days,
      'recordedDays': recordedDays,
      'avgScoreOutOf10': avgHeatmapScore.toStringAsFixed(1),
      'avgWeekdayScore': avgWeekdayScore.toStringAsFixed(1),
      'avgWeekendScore': avgWeekendScore.toStringAsFixed(1),
      'weekendDropoffDetected':
          avgWeekendScore < (avgWeekdayScore * 0.75) && weekdayDaysCount > 3,
      'habits': habits
          .map((h) => {
                'name': h.name,
                'isCompleted': h.isCompleted,
              })
          .toList(),
    };
  }
}

/// Feature provider wiring the concrete [HabitFacadeImpl] into [habitFacadeProvider].
final habitFacadeImplementationProvider = Provider<IHabitFacade>((ref) {
  return HabitFacadeImpl(ref);
});
