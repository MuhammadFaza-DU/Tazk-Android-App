import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// How days and times are written, so every screen writes them the same way.
extension DayLabels on AppLocalizations {
  /// `Rabu, 30 Des`
  String longDay(DateTime day) =>
      DateFormat('EEEE, d MMM', localeName).format(day);

  /// `Rab, 30 Des`
  String shortDay(DateTime day) =>
      DateFormat('EEE, d MMM', localeName).format(day);

  /// `30 Des 2026`
  String fullDay(DateTime day) =>
      DateFormat('d MMM yyyy', localeName).format(day);

  /// `30 Des`
  String dayAndMonth(DateTime day) =>
      DateFormat('d MMM', localeName).format(day);

  /// `Desember 2026`
  String monthAndYear(DateTime day) =>
      DateFormat('MMMM yyyy', localeName).format(day);

  /// `Rab`, for a weekday from 1 (Monday) to 7.
  String weekdayShort(int weekday) =>
      DateFormat('EEE', localeName).format(DateTime(2024, 1, weekday));

  /// `hari ini`, `besok`, or `3 hari lagi`.
  String daysAway(int days) => switch (days) {
    0 => dayTodayLower,
    1 => dayTomorrowLower,
    _ => dayInDays(days),
  };
}

/// The time of [moment] the way the phone writes it: `08.00` or `8:00 AM`.
String clockLabel(BuildContext context, DateTime moment) =>
    TimeOfDay.fromDateTime(moment).format(context);

DateTime dateOnly(DateTime moment) =>
    DateTime(moment.year, moment.month, moment.day);

/// Whole days from [from] to [to], unaffected by daylight saving time.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// The Monday of the week [day] is in.
DateTime mondayOf(DateTime day) =>
    DateTime(day.year, day.month, day.day - day.weekday + 1);
