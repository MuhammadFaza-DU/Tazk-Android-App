import 'package:drift/drift.dart';

import '../models/enums.dart';
import '../models/money.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get color => intEnum<CategoryColor>()();
}

@TableIndex(name: 'idx_tasks_date', columns: {#date})
@TableIndex(name: 'idx_tasks_is_completed', columns: {#isCompleted})
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get time => dateTime().nullable()();
  IntColumn get priority => intEnum<TaskPriority>()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  // Unknown for tasks checked before v13. The due date is not a substitute.
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get location => text().nullable()();
  BoolColumn get autoCompleteSubtasks =>
      boolean().withDefault(const Constant(true))();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.setNull).nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'idx_subtasks_task_id', columns: {#taskId})
class Subtasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get position => integer().withDefault(const Constant(0))();
}

@TableIndex(name: 'idx_habits_is_active', columns: {#isActive})
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get frequency => intEnum<HabitFrequency>()();
  DateTimeColumn get scheduledTime => dateTime().nullable()();
  BoolColumn get hasProgress => boolean().withDefault(const Constant(false))();
  IntColumn get targetMinutes => integer().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.setNull).nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  // Custom frequency columns
  IntColumn get customDaysOfWeek => integer().nullable()(); // Bitmask: 1=Mon, 2=Tue, 4=Wed, 8=Thu, 16=Fri, 32=Sat, 64=Sun
  IntColumn get customInterval => integer().nullable()(); // Interval in days (e.g., every 2 days)
  IntColumn get customDayOfMonth => integer().nullable()(); // Day of month (1-31)
  IntColumn get customFrequencyType => integer().nullable()(); // 0=weeklyDays, 1=intervalDays, 2=monthlyDay

  /// First day of the current schedule. Null means the day it was made.
  DateTimeColumn get startDate => dateTime().nullable()();

  /// First day the habit no longer happens.
  DateTimeColumn get endDate => dateTime().nullable()();

  /// Single days taken out, written by `addSkippedDate`.
  TextColumn get skippedDates => text().nullable()();

  /// Schedules before the current one, written by `HabitScheduleChange`.
  TextColumn get pastSchedules => text().nullable()();
}

class HabitLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId =>
      integer().references(Habits, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get progressMinutes => integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {habitId, date},
      ];
}

class StreakState extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();
  IntColumn get freezeCount => integer().withDefault(const Constant(0))();
  IntColumn get freezeProgressDays =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get lastActiveDate => dateTime().nullable()();
}

class BadgeUnlocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get rank => intEnum<StreakRank>()();
  DateTimeColumn get unlockedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {rank},
      ];
}

class UserProfile extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get avatarId => text().withDefault(const Constant('default'))();
  IntColumn get xp => integer().withDefault(const Constant(0))();
  IntColumn get level => integer().withDefault(const Constant(1))();
  // clientDefault (bukan withDefault): SQLite melarang ALTER TABLE ADD COLUMN
  // dengan default non-konstanta (currentDateAndTime), jadi default "now" diisi
  // di sisi Dart, dan migrasi menambah kolom nullable lalu backfill.
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

class CosmeticUnlocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get levelMilestone => integer()();
  DateTimeColumn get unlockedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {levelMilestone},
      ];
}

class AppSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get themeMode =>
      intEnum<AppThemeMode>().withDefault(const Constant(0))();
  IntColumn get language =>
      intEnum<AppLanguage>().withDefault(const Constant(0))();
  BoolColumn get notifyTasks => boolean().withDefault(const Constant(true))();
  BoolColumn get notifyHabits => boolean().withDefault(const Constant(true))();
  BoolColumn get notifyStreakWarning =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get notifyFreezeUsed =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get notifyFocusSession =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get checkUpdates =>
      boolean().withDefault(const Constant(true))();
  TextColumn get skippedUpdateVersion => text().nullable()();

  /// When to next suggest a backup. Null means 30 days after joining.
  DateTimeColumn get backupRemindAt => dateTime().nullable()();

  /// The focus session in progress, so it survives the app being closed.
  TextColumn get focusSession => text().nullable()();

  /// Focus lengths the user changed, in minutes, separated by commas.
  TextColumn get focusPresets => text().nullable()();
}

@TableIndex(name: 'idx_focus_sessions_started_at', columns: {#startedAt})
class FocusSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get minutes => integer()();
  IntColumn get habitId =>
      integer().references(Habits, #id, onDelete: KeyAction.setNull).nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(true))();
}

@TableIndex(name: 'idx_xp_events_created_at', columns: {#createdAt})
class XpEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get amount => integer()();
  IntColumn get source => intEnum<XpSource>()();
  // +1/-1 for today's checks/undos, 0 for other XP, null for legacy events.
  IntColumn get completionDelta => integer().nullable()();
}

/// One expense or income, in whole rupiah.
///
/// [category] is a `MoneyCategoryInfo.key`. [isIncome] repeats the category's
/// kind so balances can be summed in SQL; only `MoneyRepository` writes it.
@DataClassName('MoneyEntry')
@TableIndex(name: 'idx_money_entries_occurred_at', columns: {#occurredAt})
class MoneyEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => text()();
  BoolColumn get isIncome => boolean()();
  IntColumn get amount => integer()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Money categories the user made. Built-ins live in code.
@DataClassName('MoneyCategory')
class MoneyCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get kind => intEnum<MoneyKind>()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get color => intEnum<CategoryColor>()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

/// Empty since 2.7.1. Older databases and backups still bring a row along,
/// which `AppDatabase.startingMoneyToEntry` turns into an entry.
@DataClassName('MoneySetting')
class MoneySettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startingBalance => integer().withDefault(const Constant(0))();
}
