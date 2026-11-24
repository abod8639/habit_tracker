import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../repositories/habit_repository.dart';
import '../utils/habit_date_utils.dart';

class ResetDailyHabitsUseCase {
  final HabitRepository repository;

  ResetDailyHabitsUseCase(this.repository);

  Future<Either<Failure, bool>> call() async {
    final dateResult = await repository.getLastResetDate();

    return dateResult.fold(
      (failure) async => Left(failure),
      (lastResetDate) async {
        if (!HabitDateUtils.shouldResetHabits(lastResetDate)) {
          return const Right(false);
        }

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        // Fetch current habits
        final habitsResult = await repository.getHabits();

        return await habitsResult.fold(
          (failure) async => Left(failure),
          (habits) async {
            if (lastResetDate == null) {
              // If lastResetDate is null (e.g. fresh install, migration, or temporary storage lock),
              // check if any existing habits are completed from a previous session.
              final completedHabits =
                  habits.where((h) => h.isCompleted).toList();
              bool didReset = false;

              if (completedHabits.isNotEmpty) {
                // Archive completions to history using completedAt or yesterday as fallback
                final yesterday = today.subtract(const Duration(days: 1));
                await Future.wait(
                  completedHabits.map(
                    (habit) => repository.saveHabitCompletionToHistory(
                      habit.id,
                      habit.isCompleted,
                      habit.completedAt ?? yesterday,
                      habitName: habit.name,
                    ),
                  ),
                );

                // Reset completion status for today
                final resetResult = await repository.resetHabitsCompletion();
                if (resetResult.isLeft()) {
                  return resetResult.fold(
                    (failure) => Left(failure),
                    (_) => throw StateError('Unreachable'),
                  );
                }
                didReset = true;
              }

              // Benchmark today as the last reset date ONLY after successfully resetting
              final saveResult = await repository.saveLastResetDate(now);
              return saveResult.fold(
                (failure) => Left(failure),
                (_) => Right(didReset),
              );
            }

            // Normal flow when lastResetDate != null:
            final lastDay = DateTime(
              lastResetDate.year,
              lastResetDate.month,
              lastResetDate.day,
            );

            final daysDiff = today.difference(lastDay).inDays;

            if (habits.isNotEmpty) {
              // 1. Save last active day's habit completion status
              await Future.wait(
                habits.map(
                  (habit) => repository.saveHabitCompletionToHistory(
                    habit.id,
                    habit.isCompleted,
                    lastDay,
                    habitName: habit.name,
                  ),
                ),
              );

              // 2. Reset completion status for today
              final resetResult = await repository.resetHabitsCompletion();
              if (resetResult.isLeft()) {
                return Left(
                  resetResult.fold(
                    (failure) => failure,
                    (_) => throw StateError('Unreachable'),
                  ),
                );
              }
            }

            // 3. Increment day count by actual days elapsed
            final incrementResult = await repository.incrementDayCount(
              daysDiff > 0 ? daysDiff : 1,
            );
            if (incrementResult.isLeft()) {
              return Left(
                incrementResult.fold(
                  (failure) => failure,
                  (_) => throw StateError('Unreachable'),
                ),
              );
            }

            // 4. Update last reset date
            final saveDateResult = await repository.saveLastResetDate(now);
            return saveDateResult.fold(
              (failure) => Left(failure),
              (_) => const Right(true),
            );
          },
        );
      },
    );
  }
}
