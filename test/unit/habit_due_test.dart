import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/core/utils/habit_due.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';

Habit _habit({
  HabitFrequency frequency = HabitFrequency.daily,
  DateTime? createdAt,
  DateTime? startDate,
  DateTime? endDate,
  String? skippedDates,
  String? pastSchedules,
  int? type,
  int? days,
  int? interval,
  int? dayOfMonth,
}) =>
    Habit(
      id: 1,
      name: 'x',
      frequency: frequency,
      hasProgress: false,
      isActive: true,
      createdAt: createdAt ?? DateTime(2026, 12, 28, 9),
      startDate: startDate,
      endDate: endDate,
      skippedDates: skippedDates,
      pastSchedules: pastSchedules,
      customFrequencyType: type,
      customDaysOfWeek: days,
      customInterval: interval,
      customDayOfMonth: dayOfMonth,
    );

Habit _wednesdays({DateTime? startDate}) => _habit(
      frequency: HabitFrequency.custom,
      type: 0,
      days: 4,
      startDate: startDate,
    );

void main() {
  test('a Wednesday habit made on Monday skips last Wednesday', () {
    final habit = _wednesdays();
    expect(isHabitDueOnDate(habit, DateTime(2026, 12, 30)), isTrue);
    expect(isHabitDueOnDate(habit, DateTime(2026, 12, 23)), isFalse);
  });

  test('a habit counts on the day it was made', () {
    expect(isHabitDueOnDate(_habit(), DateTime(2026, 12, 28)), isTrue);
    expect(isHabitDueOnDate(_habit(), DateTime(2026, 12, 27)), isFalse);
  });

  test('a later start date holds the habit back', () {
    final habit = _wednesdays(startDate: DateTime(2027, 1, 4));
    expect(nextHabitDate(habit, DateTime(2026, 12, 28)), DateTime(2027, 1, 6));
  });

  test('weekly and monthly habits follow the start date', () {
    final weekly = _habit(
      frequency: HabitFrequency.weekly,
      startDate: DateTime(2026, 12, 31),
    );
    expect(nextHabitDate(weekly, DateTime(2027, 1, 1)), DateTime(2027, 1, 7));
    final monthly = _habit(
      frequency: HabitFrequency.monthly,
      startDate: DateTime(2026, 12, 31),
    );
    expect(
      nextHabitDate(monthly, DateTime(2027, 2, 1)),
      DateTime(2027, 2, 28),
    );
  });

  test('a habit stops on its end date', () {
    final habit = _habit(endDate: DateTime(2027, 1, 11));
    expect(isHabitDueOnDate(habit, DateTime(2027, 1, 10)), isTrue);
    expect(isHabitDueOnDate(habit, DateTime(2027, 1, 11)), isFalse);
    expect(nextHabitDate(habit, DateTime(2027, 1, 11)), isNull);
  });

  test('a skipped day is left out and the rest stays', () {
    var habit = _habit();
    habit = _habit(
      skippedDates: addSkippedDate(
        addSkippedDate(habit.skippedDates, DateTime(2026, 12, 30)),
        DateTime(2027, 1, 2),
      ),
    );
    final due = [
      for (var d = 0; d < 7; d++)
        if (isHabitDueOnDate(habit, DateTime(2026, 12, 28 + d))) d,
    ];
    expect(due, [0, 1, 3, 4, 6]);
  });

  test('a monthly habit on the 31st still happens in short months', () {
    final habit = _habit(
      frequency: HabitFrequency.custom,
      type: 2,
      dayOfMonth: 31,
      createdAt: DateTime(2026),
    );
    expect(nextHabitDate(habit, DateTime(2026, 2)), DateTime(2026, 2, 28));
  });

  test('the next date is found for long intervals', () {
    final habit = _habit(
      frequency: HabitFrequency.custom,
      type: 1,
      interval: 500,
    );
    expect(
      nextHabitDate(habit, DateTime(2026, 12, 29)),
      DateTime(2026, 12, 28 + 500),
    );
  });

  test('changing the days keeps the past as it was', () {
    final before = _habit(
      frequency: HabitFrequency.custom,
      type: 0,
      days: 16, // Friday
      createdAt: DateTime(2026, 12),
    );
    final after = before.withSchedule(
      _wednesdays(startDate: DateTime(2026, 12)),
      today: DateTime(2026, 12, 28),
    );
    expect(isHabitDueOnDate(after, DateTime(2026, 12, 25)), isTrue);
    expect(isHabitDueOnDate(after, DateTime(2026, 12, 23)), isFalse);
    expect(isHabitDueOnDate(after, DateTime(2026, 12, 30)), isTrue);
    expect(isHabitDueOnDate(after, DateTime(2027, 1, 1)), isFalse);
    expect(habitFirstDay(after), DateTime(2026, 12));
  });

  test('changing the days twice on one day keeps one past schedule', () {
    final daily = _habit(createdAt: DateTime(2026, 12));
    final today = DateTime(2026, 12, 28);
    final once = daily.withSchedule(_wednesdays(), today: today);
    final twice = once.withSchedule(
      _habit(frequency: HabitFrequency.custom, type: 0, days: 1),
      today: today,
    );
    expect(isHabitDueOnDate(twice, DateTime(2026, 12, 24)), isTrue);
    expect(twice.pastSchedules, once.pastSchedules);
  });

  group('habitStreak', () {
    test('skipped days do not break it', () {
      final habit = _habit(
        createdAt: DateTime(2026, 12, 20),
        skippedDates: addSkippedDate(null, DateTime(2026, 12, 26)),
      );
      expect(
        habitStreak(
          habit: habit,
          completedDates: [
            DateTime(2026, 12, 25),
            DateTime(2026, 12, 27),
            DateTime(2026, 12, 28),
          ],
          today: DateTime(2026, 12, 28),
        ),
        3,
      );
    });

    test('goes past one year', () {
      final habit = _habit(createdAt: DateTime(2024));
      expect(
        habitStreak(
          habit: habit,
          completedDates: [
            for (var d = 0; d < 500; d++) DateTime(2026, 12, 28 - d),
          ],
          today: DateTime(2026, 12, 28),
        ),
        500,
      );
    });
  });
}
