import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../data/database/database.dart';
import '../../data/models/enums.dart';

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// Days since the epoch, unaffected by daylight saving time.
int _dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// `20261230` for 30 December 2026, so days compare as numbers.
int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

DateTime _fromKey(int key) =>
    DateTime(key ~/ 10000, key ~/ 100 % 100, key % 100);

/// A month without [dayOfMonth] uses its last day.
bool _isMonthDay(DateTime date, int dayOfMonth) {
  final lastDay = DateTime(date.year, date.month + 1, 0).day;
  return date.day == (dayOfMonth > lastDay ? lastDay : dayOfMonth);
}

/// The days one version of a habit happens on, from [start] onwards.
class _Schedule {
  const _Schedule({
    required this.start,
    required this.frequency,
    this.type,
    this.daysOfWeek,
    this.interval,
    this.dayOfMonth,
  });

  _Schedule.of(Habit habit)
      : this(
          start: _dateOnly(habit.startDate ?? habit.createdAt),
          frequency: habit.frequency,
          type: habit.customFrequencyType,
          daysOfWeek: habit.customDaysOfWeek,
          interval: habit.customInterval,
          dayOfMonth: habit.customDayOfMonth,
        );

  final DateTime start;
  final HabitFrequency frequency;
  final int? type;
  final int? daysOfWeek;
  final int? interval;
  final int? dayOfMonth;

  bool matches(DateTime date) {
    if (date.isBefore(start)) return false;
    return switch (frequency) {
      HabitFrequency.daily => true,
      HabitFrequency.weekly => date.weekday == start.weekday,
      HabitFrequency.monthly => _isMonthDay(date, start.day),
      HabitFrequency.custom => _matchesCustom(date),
    };
  }

  bool _matchesCustom(DateTime date) {
    switch (type ?? 0) {
      case 0:
        return ((daysOfWeek ?? 0) & (1 << (date.weekday - 1))) != 0;
      case 1:
        final every = interval ?? 1;
        return every > 0 && (_dayNumber(date) - _dayNumber(start)) % every == 0;
      case 2:
        final day = dayOfMonth ?? 1;
        return day >= 1 && day <= 31 && _isMonthDay(date, day);
      default:
        return false;
    }
  }

  bool sameDaysAs(_Schedule other) =>
      start == other.start &&
      frequency == other.frequency &&
      type == other.type &&
      daysOfWeek == other.daysOfWeek &&
      interval == other.interval &&
      dayOfMonth == other.dayOfMonth;
}

/// A schedule the habit used to have, valid up to but not including [until].
typedef _Past = ({int until, _Schedule schedule});

final _pastCache = <String, List<_Past>>{};

List<_Past> _pastOf(Habit habit) {
  final raw = habit.pastSchedules;
  if (raw == null) return const [];
  return _pastCache[raw] ??= [
    for (final row in (jsonDecode(raw) as List).cast<List<dynamic>>())
      (
        until: row[0] as int,
        schedule: _Schedule(
          start: _fromKey(row[1] as int),
          frequency: HabitFrequency.values[row[2] as int],
          type: row[3] as int?,
          daysOfWeek: row[4] as int?,
          interval: row[5] as int?,
          dayOfMonth: row[6] as int?,
        ),
      ),
  ];
}

/// Whether [habit] happens on [date]. The app, the reminders, and the
/// home-screen widgets all ask here, so they never disagree.
bool isHabitDueOnDate(Habit habit, DateTime date) {
  final day = _dateOnly(date);
  final end = habit.endDate;
  if (end != null && !day.isBefore(_dateOnly(end))) return false;
  final key = _dayKey(day);
  if (habit.skippedDates?.contains('$key') ?? false) return false;
  for (final past in _pastOf(habit)) {
    if (key < past.until) return past.schedule.matches(day);
  }
  return _Schedule.of(habit).matches(day);
}

/// How often a habit comes back. The habits tab and the form sort by it.
enum HabitRhythm { daily, weekdays, interval, monthly }

HabitRhythm habitRhythm(Habit habit) => switch (habit.frequency) {
  HabitFrequency.daily => HabitRhythm.daily,
  HabitFrequency.weekly => HabitRhythm.weekdays,
  HabitFrequency.monthly => HabitRhythm.monthly,
  HabitFrequency.custom => switch (habit.customFrequencyType ?? 0) {
    1 when (habit.customInterval ?? 1) > 1 => HabitRhythm.interval,
    1 => HabitRhythm.daily,
    2 => HabitRhythm.monthly,
    _ when habit.customDaysOfWeek == 127 => HabitRhythm.daily,
    _ => HabitRhythm.weekdays,
  },
};

/// Its weekdays, from 1 (Monday) to 7, for [HabitRhythm.weekdays].
List<int> habitWeekdays(Habit habit) =>
    habit.frequency == HabitFrequency.weekly
    ? [_Schedule.of(habit).start.weekday]
    : [
        for (var day = 1; day <= 7; day++)
          if ((habit.customDaysOfWeek ?? 0) & (1 << (day - 1)) != 0) day,
      ];

/// Its day of the month, for [HabitRhythm.monthly].
int habitMonthDay(Habit habit) => habit.frequency == HabitFrequency.monthly
    ? _Schedule.of(habit).start.day
    : habit.customDayOfMonth ?? 1;

/// The first day the habit could happen, counting schedules it had before.
DateTime habitFirstDay(Habit habit) {
  final past = _pastOf(habit);
  return past.isEmpty ? _Schedule.of(habit).start : past.first.schedule.start;
}

/// The first day on or after [from] the habit happens, or null when it ended.
DateTime? nextHabitDate(Habit habit, DateTime from) {
  final start = _Schedule.of(habit).start;
  var day = _dateOnly(from);
  if (day.isBefore(start) && _pastOf(habit).isEmpty) day = start;
  // Long enough for a yearly gap plus the longest interval it can have.
  final last = 800 + (habit.customInterval ?? 0);
  final end = habit.endDate;
  for (var i = 0; i <= last; i++) {
    final date = DateTime(day.year, day.month, day.day + i);
    if (end != null && !date.isBefore(_dateOnly(end))) return null;
    if (isHabitDueOnDate(habit, date)) return date;
  }
  return null;
}

/// [skipped] with [date] taken out as well.
String addSkippedDate(String? skipped, DateTime date) {
  final key = '${_dayKey(date)}';
  if (skipped == null || skipped.isEmpty) return key;
  return skipped.contains(key) ? skipped : '$skipped $key';
}

/// How many times in a row the habit was done, counted back from [today].
///
/// Days without the habit are passed over, and today only counts once ticked:
/// it is not over yet.
int habitStreak({
  required Habit habit,
  required Iterable<DateTime> completedDates,
  required DateTime today,
}) {
  if (completedDates.isEmpty) return 0;
  final done = {for (final date in completedDates) _dayKey(date)};
  final first = done.reduce((a, b) => a < b ? a : b);
  final base = _dateOnly(today);
  var streak = 0;
  for (var back = 0;; back++) {
    final day = DateTime(base.year, base.month, base.day - back);
    if (_dayKey(day) < first) return streak;
    if (!isHabitDueOnDate(habit, day)) continue;
    if (done.contains(_dayKey(day))) {
      streak++;
    } else if (back > 0) {
      return streak;
    }
  }
}

extension HabitScheduleChange on Habit {
  bool hasSameSchedule(Habit other) =>
      _Schedule.of(this).sameDaysAs(_Schedule.of(other));

  /// This habit with the days of [next] from now on. Days before [today] keep
  /// the schedule they had, so history and streaks stay true.
  Habit withSchedule(Habit next, {required DateTime today}) {
    final day = _dateOnly(today);
    final old = _Schedule.of(this);
    var past = pastSchedules;
    if (old.start.isBefore(day)) {
      final rows = past == null ? <dynamic>[] : jsonDecode(past) as List;
      // A second change on the same day replaces the first one.
      if (rows.isEmpty || (rows.last as List).first != _dayKey(day)) {
        rows.add([
          _dayKey(day),
          _dayKey(old.start),
          old.frequency.index,
          old.type,
          old.daysOfWeek,
          old.interval,
          old.dayOfMonth,
        ]);
        past = jsonEncode(rows);
      }
    }
    return next.copyWith(pastSchedules: Value(past));
  }
}
