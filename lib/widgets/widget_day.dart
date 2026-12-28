import '../core/utils/day_label.dart';
import '../core/utils/habit_due.dart';
import '../data/database/database.dart';

/// What is left to do on one day, in the order the app lists it.
class WidgetDay {
  /// Everything on [day] out of [tasks] and active [habits]. [ticked] holds the
  /// habits done, as (habit id, day).
  factory WidgetDay.of(
    DateTime day, {
    required Iterable<Task> tasks,
    required Iterable<Habit> habits,
    required Set<(int, DateTime)> ticked,
  }) {
    final onDay = [
      for (final task in tasks)
        if (dateOnly(task.date) == day) task,
    ];
    final due = [
      for (final habit in habits)
        if (isHabitDueOnDate(habit, day)) habit,
    ];
    return WidgetDay._(
      day: day,
      hasTasks: onDay.isNotEmpty,
      hasHabits: due.isNotEmpty,
      tasks: [
        for (final task in onDay)
          if (!task.isCompleted) task,
      ]..sort(_byTask),
      habits: [
        for (final habit in due)
          if (!ticked.contains((habit.id, day))) habit,
      ]..sort(_byHabit),
    );
  }

  const WidgetDay._({
    required this.day,
    required this.hasTasks,
    required this.hasHabits,
    required this.tasks,
    required this.habits,
  });

  final DateTime day;

  /// Whether the day had any, done or not.
  final bool hasTasks;
  final bool hasHabits;

  final List<Task> tasks;
  final List<Habit> habits;

  int get left => tasks.length + habits.length;

  static int _byTask(Task a, Task b) {
    final byPriority = b.priority.index.compareTo(a.priority.index);
    if (byPriority != 0) return byPriority;
    final byTime = _minutes(a.time).compareTo(_minutes(b.time));
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  }

  static int _byHabit(Habit a, Habit b) {
    final byTime = _minutes(a.scheduledTime)
        .compareTo(_minutes(b.scheduledTime));
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  }

  /// Without a time it goes last.
  static int _minutes(DateTime? time) =>
      time == null ? 24 * 60 : time.hour * 60 + time.minute;
}

/// `20261230`, which `DateTime.parse` reads back.
String widgetDayKey(DateTime day) =>
    '${day.year * 10000 + day.month * 100 + day.day}';
