import '../../core/utils/day_label.dart';
import '../../core/utils/habit_due.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

extension HabitScheduleLabel on AppLocalizations {
  /// `Tiap hari`, `Sen, Rab`, `Tiap 2 hari`, or `Tiap tanggal 5`.
  String habitSchedule(Habit habit) => switch (habitRhythm(habit)) {
    HabitRhythm.daily => habitGroupDaily,
    HabitRhythm.weekdays => habitWeekdays(habit).map(weekdayShort).join(', '),
    HabitRhythm.interval => habitEveryDays(habit.customInterval ?? 1),
    HabitRhythm.monthly => switch (habitMonthDay(habit)) {
      31 => habitMonthEnd,
      final day => habitMonthDate(day),
    },
  };
}
