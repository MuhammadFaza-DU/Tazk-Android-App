import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/habit_due.dart';
import '../data/database/database.dart';
import 'current_date_provider.dart';
import 'repository_providers.dart';

final activeHabitsProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(habitRepositoryProvider).watchActiveHabits();
});

final todayHabitsProvider = Provider<List<Habit>>((ref) {
  final today = ref.watch(currentDateProvider);
  final allHabits = ref.watch(activeHabitsProvider).valueOrNull ?? const <Habit>[];
  final repo = ref.watch(habitRepositoryProvider);
  return allHabits.where((habit) => repo.isDueOnDate(habit, today)).toList();
});

// Provider untuk habit yang due pada tanggal tertentu (untuk Calendar)
final habitsForDateProvider = Provider.family<List<Habit>, DateTime>((ref, date) {
  final allHabits = ref.watch(activeHabitsProvider).valueOrNull ?? const <Habit>[];
  final repo = ref.watch(habitRepositoryProvider);
  int minutes(Habit habit) {
    final time = habit.scheduledTime;
    return time == null ? 24 * 60 : time.hour * 60 + time.minute;
  }

  return allHabits.where((habit) => repo.isDueOnDate(habit, date)).toList()
    ..sort((a, b) {
      final byTime = minutes(a).compareTo(minutes(b));
      return byTime == 0 ? a.id.compareTo(b.id) : byTime;
    });
});

final habitHistoryProvider = StreamProvider.family<List<HabitLog>, int>((ref, habitId) {
  return ref.watch(habitRepositoryProvider).watchHistory(habitId);
});

/// What was recorded for a habit on one day.
typedef HabitDay = ({bool done, int minutes});

/// Every recorded day of every habit. One query for all of them, so moving to
/// another day has its ticks from the first frame.
final habitRecordsProvider =
    StreamProvider<Map<int, Map<DateTime, HabitDay>>>((ref) {
  return ref.watch(habitRepositoryProvider).watchAllLogs().map((logs) {
    final records = <int, Map<DateTime, HabitDay>>{};
    for (final log in logs) {
      final day = DateTime(log.date.year, log.date.month, log.date.day);
      (records[log.habitId] ??= {})[day] =
          (done: log.isCompleted, minutes: log.progressMinutes);
    }
    return records;
  });
});

final habitDayProvider =
    Provider.autoDispose.family<HabitDay, ({int habit, DateTime day})>(
        (ref, args) {
  final records = ref.watch(habitRecordsProvider).valueOrNull;
  return records?[args.habit]?[args.day] ?? (done: false, minutes: 0);
});

/// How many times in a row the habit was done.
final habitStreakProvider = Provider.autoDispose.family<int, int>((ref, id) {
  final habits = ref.watch(activeHabitsProvider).valueOrNull ?? const <Habit>[];
  final record = ref.watch(habitRecordsProvider).valueOrNull?[id];
  final habit = habits.where((habit) => habit.id == id).firstOrNull;
  if (habit == null || record == null) return 0;
  return habitStreak(
    habit: habit,
    completedDates: [
      for (final MapEntry(key: day, value: it) in record.entries)
        if (it.done) day,
    ],
    today: ref.watch(currentDateProvider),
  );
});
