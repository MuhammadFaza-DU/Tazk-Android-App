import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';

import '../../core/utils/habit_due.dart';
import '../../l10n/app_localizations.dart';
import '../../notifications/notification_service.dart';
import '../../widgets/home_widget_service.dart';
import '../database/database.dart';
import '../models/enums.dart';
import 'gamification_repository.dart';
import 'settings_repository.dart';

class HabitRepository {
  HabitRepository(
    this._db,
    this._gamification,
    this._notifications,
    this._settings,
    this._widget, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final GamificationRepository _gamification;
  final NotificationService _notifications;
  final SettingsRepository _settings;
  final HomeWidgetService _widget;
  final DateTime Function() _clock;

  Future<void> _scheduleReminder(Habit habit) async {
    final settings = await _settings.ensureSettings();
    if (!settings.notifyHabits) {
      await _notifications.cancelHabitReminder(habit.id);
      return;
    }
    final l10n = lookupAppLocalizations(
      Locale(settings.language == AppLanguage.english ? 'en' : 'id'),
    );
    final log = await _logOn(habit.id, _clock());
    await _notifications.scheduleHabitReminder(
      title: l10n.notifHabitReminderTitle(habit.name),
      body: l10n.notifHabitReminderBody,
      habit: habit,
      doneToday: log?.isCompleted ?? false,
    );
  }

  Future<HabitLog?> _logOn(int habitId, DateTime date) =>
      (_db.select(_db.habitLogs)..where(
            (l) => l.habitId.equals(habitId) & l.date.equals(_dateOnly(date)),
          ))
          .getSingleOrNull();

  Stream<List<Habit>> watchActiveHabits() {
    return (_db.select(
      _db.habits,
    )..where((h) => h.isActive.equals(true))).watch();
  }

  Stream<List<HabitLog>> watchHistory(int habitId) {
    return (_db.select(_db.habitLogs)
          ..where((l) => l.habitId.equals(habitId))
          ..orderBy([
            (l) => OrderingTerm(expression: l.date, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Stream<List<HabitLog>> watchAllLogs() => _db.select(_db.habitLogs).watch();

  Future<int> createHabit({
    required String name,
    required HabitFrequency frequency,
    DateTime? scheduledTime,
    bool hasProgress = false,
    int? targetMinutes,
    // Custom frequency fields
    int? customDaysOfWeek,
    int? customInterval,
    int? customDayOfMonth,
    int? customFrequencyType,
    int? categoryId,
    DateTime? startDate,
  }) async {
    final id = await _db
        .into(_db.habits)
        .insert(
          HabitsCompanion.insert(
            name: name,
            frequency: frequency,
            scheduledTime: Value(scheduledTime),
            hasProgress: Value(hasProgress),
            targetMinutes: Value(targetMinutes),
            customDaysOfWeek: Value(customDaysOfWeek),
            customInterval: Value(customInterval),
            customDayOfMonth: Value(customDayOfMonth),
            customFrequencyType: Value(customFrequencyType),
            categoryId: Value(categoryId),
            startDate: Value(startDate),
          ),
        );
    final habit = await (_db.select(
      _db.habits,
    )..where((h) => h.id.equals(id))).getSingle();
    await _scheduleReminder(habit);
    // The form closes without waiting for the home-screen widgets.
    unawaited(_widget.refreshAll());
    return id;
  }

  Future<Habit> _habit(int id) =>
      (_db.select(_db.habits)..where((h) => h.id.equals(id))).getSingle();

  /// New days apply from today, or from [Habit.startDate] when that is later.
  /// Days before today keep the schedule they had.
  Future<void> updateHabit(Habit habit) async {
    final old = await _habit(habit.id);
    var next = habit;
    if (!habit.hasSameSchedule(old)) {
      final today = _dateOnly(_clock());
      final start = habit.startDate ?? habit.createdAt;
      if (start.isBefore(today)) next = habit.copyWith(startDate: Value(today));
      next = old.withSchedule(next, today: today);
    }
    await restoreHabit(next);
  }

  /// Writes [habit] back exactly as given, for Undo.
  Future<void> restoreHabit(Habit habit) async {
    await _db.update(_db.habits).replace(habit);
    if (habit.isActive) {
      await _scheduleReminder(habit);
    } else {
      await _notifications.cancelHabitReminder(habit.id);
    }
    // The form closes without waiting for the home-screen widgets.
    unawaited(_widget.refreshAll());
  }

  Future<void> deactivateHabit(int id) async =>
      restoreHabit((await _habit(id)).copyWith(isActive: false));

  /// Takes the habit out of [date] only.
  Future<void> skipHabitOn(int id, DateTime date) async {
    final habit = await _habit(id);
    await restoreHabit(
      habit.copyWith(
        skippedDates: Value(addSkippedDate(habit.skippedDates, date)),
      ),
    );
  }

  /// Takes the habit out of [date] and every day after it. Nothing is left of
  /// it when [date] is its first day.
  Future<void> endHabitFrom(int id, DateTime date) async {
    final habit = await _habit(id);
    final day = _dateOnly(date);
    if (!habitFirstDay(habit).isBefore(day)) return deactivateHabit(id);
    await restoreHabit(habit.copyWith(endDate: Value(day)));
  }

  bool isDueOnDate(Habit habit, DateTime date) => isHabitDueOnDate(habit, date);

  /// Check if a habit is due today based on its frequency and custom settings
  bool isDueToday(Habit habit) {
    return isDueOnDate(habit, _clock());
  }

  /// Adds [minutes] to the day of [on], today by default. Returns the total of
  /// that day.
  Future<int> logProgress(int habitId, int minutes, {DateTime? on}) async {
    final day = _dateOnly(on ?? _clock());
    final total = await _db.transaction(
      () => addMinutesInTransaction(habitId, minutes, day),
    );
    unawaited(_widget.refreshAll());
    return total;
  }

  /// The caller commits the focus session and progress before refreshing widgets.
  Future<int> addMinutesInTransaction(
    int habitId,
    int minutes,
    DateTime on,
  ) async {
    final day = _dateOnly(on);
    final existing = await _logOn(habitId, day);
    if (existing == null) {
      await _db
          .into(_db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              habitId: habitId,
              date: day,
              progressMinutes: Value(minutes),
            ),
          );
      return minutes;
    }
    final sum = existing.progressMinutes + minutes;
    await (_db.update(_db.habitLogs)..where((l) => l.id.equals(existing.id)))
        .write(HabitLogsCompanion(progressMinutes: Value(sum)));
    return sum;
  }

  Future<void> completeHabitToday(int habitId) async {
    await completeHabitOnDate(habitId, _clock());
  }

  /// A day that has not come yet cannot be completed.
  Future<void> completeHabitOnDate(int habitId, DateTime date) async {
    await completeHabitOnDateWithXp(habitId, date);
  }

  /// Only the transaction that changes the day's state can claim the award.
  Future<int> completeHabitOnDateWithXp(int habitId, DateTime date) async {
    if (_dateOnly(date).isAfter(_dateOnly(_clock()))) return 0;
    final awarded = await _db.transaction(
      () => completeInTransaction(habitId, date),
    );
    await refreshAfterProgress(habitId, date, completed: true);
    return awarded;
  }

  Future<int> completeInTransaction(int habitId, DateTime date) async {
    final targetDate = _dateOnly(date);
    final now = _clock();
    final today = _dateOnly(now);
    if (targetDate.isAfter(today)) return 0;
    final shouldApplyGamification = targetDate == today;
    final existing = await _logOn(habitId, targetDate);

    if (existing == null) {
      await _db
          .into(_db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              habitId: habitId,
              date: targetDate,
              isCompleted: const Value(true),
            ),
          );
    } else {
      if (existing.isCompleted) return 0;
      await (_db.update(_db.habitLogs)..where((l) => l.id.equals(existing.id)))
          .write(const HabitLogsCompanion(isCompleted: Value(true)));
    }
    if (shouldApplyGamification) {
      await _gamification.onHabitCompleted(at: now);
      return GamificationRepository.habitXp;
    }
    return 0;
  }

  Future<void> refreshAfterProgress(
    int habitId,
    DateTime date, {
    required bool completed,
  }) async {
    if (completed && _dateOnly(date) == _dateOnly(_clock())) {
      await _gamification.refreshStreakWarningNotification();
      await _scheduleReminder(await _habit(habitId));
    }
    await _widget.refreshAll();
  }

  /// PRD gap F: allow toggling a completed habit back to incomplete for a
  /// specific date (calendar vs today).
  Future<void> uncompleteHabitOnDate(int habitId, DateTime date) async {
    final targetDate = _dateOnly(date);
    final changedToday = await _db.transaction(() async {
      final now = _clock();
      final existing = await _logOn(habitId, targetDate);
      if (existing == null || !existing.isCompleted) return null;
      await (_db.update(_db.habitLogs)..where((l) => l.id.equals(existing.id)))
          .write(const HabitLogsCompanion(isCompleted: Value(false)));
      final isToday = targetDate == _dateOnly(now);
      if (isToday) await _gamification.onHabitUncompleted(at: now);
      return isToday;
    });
    if (changedToday == null) return;
    if (changedToday) {
      await _gamification.refreshStreakWarningNotification();
      await _scheduleReminder(await _habit(habitId));
    }
    await _widget.refreshAll();
  }

  Future<void> uncompleteHabitToday(int habitId) async {
    await uncompleteHabitOnDate(habitId, _clock());
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Re-arms reminders for every active habit, sliding the non-daily reminder
  /// window forward so it never runs out of scheduled occurrences. Idempotent:
  /// [_scheduleReminder] cancels before scheduling.
  Future<void> rescheduleAllReminders() async {
    // Also clears what earlier versions scheduled under other ids.
    await _notifications.cancelAllHabitReminders();
    final habits = await (_db.select(
      _db.habits,
    )..where((h) => h.isActive.equals(true))).get();
    for (final habit in habits) {
      await _scheduleReminder(habit);
    }
  }
}
