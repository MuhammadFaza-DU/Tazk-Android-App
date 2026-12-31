import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/enums.dart';
import '../models/money.dart';
import 'database_recovery.dart';
import 'tables.dart';

part 'database.g.dart';

/// Set to true once per app run when the database file was found corrupt and
/// had to be moved aside so a fresh one could start. The UI reads this to
/// explain the reset to the user (PRD "Error States").
final databaseRecoveredFromCorruption = ValueNotifier<bool>(false);

@DriftDatabase(tables: [
  Categories,
  Tasks,
  Subtasks,
  Habits,
  HabitLogs,
  StreakState,
  BadgeUnlocks,
  UserProfile,
  CosmeticUnlocks,
  AppSettings,
  FocusSessions,
  XpEvents,
  MoneyEntries,
  MoneyCategories,
  MoneySettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createAll();
            await _addHabitColumnIfMissing(m, habits.customDaysOfWeek);
            await _addHabitColumnIfMissing(m, habits.customInterval);
            await _addHabitColumnIfMissing(m, habits.customDayOfMonth);
            await _addHabitColumnIfMissing(m, habits.customFrequencyType);
          }
          if (from < 3) {
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tasks_date ON tasks(date);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tasks_is_completed ON tasks(is_completed);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_habits_is_active ON habits(is_active);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_subtasks_task_id ON subtasks(task_id);');
          }
          if (from < 4) {
            await m.createTable(focusSessions);
            await m.createTable(xpEvents);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_xp_events_created_at ON xp_events(created_at);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_focus_sessions_started_at ON focus_sessions(started_at);');
          }
          if (from < 5) {
            await _addColumnIfMissing(m, subtasks, subtasks.position);
            await _addColumnIfMissing(m, tasks, tasks.autoCompleteSubtasks);
            // v4 had no position column, so every row defaults to 0. Seed it from
            // id to preserve insertion order for existing tasks.
            await customStatement(
                'UPDATE subtasks SET position = id WHERE position = 0;');
          }
          if (from < 6) {
            // from<2 already ran createAll() on the current schema, so this
            // branch must tolerate tables and columns that already exist.
            await _createTableIfMissing(m, categories);
            await _addColumnIfMissing(m, tasks, tasks.categoryId);
            await _addColumnIfMissing(m, habits, habits.categoryId);
          }
          if (from < 7) {
            // Same tolerance as from<6: older files may lack app_settings entirely.
            await _createTableIfMissing(m, appSettings);
            await _addColumnIfMissing(
                m, appSettings, appSettings.notifyFocusSession);
          }
          if (from < 8) {
            // v8: update-check prefs (T11) + profile.createdAt (T12). Same
            // tolerance as earlier branches: older files may lack the tables.
            await _createTableIfMissing(m, appSettings);
            await _createTableIfMissing(m, userProfile);
            await _addColumnIfMissing(
                m, appSettings, appSettings.checkUpdates);
            await _addColumnIfMissing(
                m, appSettings, appSettings.skippedUpdateVersion);
            await _addCreatedAtIfNeeded(m);
          }
          if (from < 9) {
            // v9: money tracking. Nothing here touches tasks or habits.
            await _createTableIfMissing(m, moneyEntries);
            await _createTableIfMissing(m, moneyCategories);
            await _createTableIfMissing(m, moneySettings);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_money_entries_occurred_at ON money_entries(occurred_at);');
            // v8 seeded the join date in milliseconds while Drift reads
            // seconds, so it showed up as the year 58000. 1e11 seconds is the
            // year 5138, which no real join date reaches.
            await customStatement(
                'UPDATE user_profile SET created_at = created_at / 1000 '
                'WHERE created_at > 100000000000;');
          }
          if (from < 10) {
            await _addColumnIfMissing(
                m, appSettings, appSettings.backupRemindAt);
          }
          if (from < 11) {
            await _createTableIfMissing(m, habits);
            await _createTableIfMissing(m, habitLogs);
            for (final column in <GeneratedColumn<Object>>[
              habits.startDate,
              habits.endDate,
              habits.skippedDates,
              habits.pastSchedules,
            ]) {
              await _addHabitColumnIfMissing(m, column);
            }
            await _addColumnIfMissing(m, appSettings, appSettings.focusSession);
            await _addColumnIfMissing(m, appSettings, appSettings.focusPresets);
            // Habits now begin on the day they were made. Days ticked before
            // that keep counting, except where the start date also sets the
            // weekday, the day of the month, or the interval.
            await customStatement(
                'UPDATE habits SET start_date = (SELECT MIN(date) FROM habit_logs '
                'WHERE habit_id = habits.id AND is_completed = 1) '
                'WHERE (frequency = ${HabitFrequency.daily.index} OR '
                '(frequency = ${HabitFrequency.custom.index} '
                'AND COALESCE(custom_frequency_type, 0) != 1)) '
                'AND created_at >= (SELECT MIN(date) FROM habit_logs '
                'WHERE habit_id = habits.id AND is_completed = 1) + 86400;');
          }
          if (from < 12) await startingMoneyToEntry();
          if (from < 13) {
            await _createTableIfMissing(m, tasks);
            await _createTableIfMissing(m, xpEvents);
            await _addColumnIfMissing(m, tasks, tasks.completedAt);
            await _addColumnIfMissing(m, xpEvents, xpEvents.completionDelta);
          }
        },
      );

  /// Up to 2.7.0 the money from before the first entry was kept apart, and so
  /// it also filled every month before that entry. It becomes an entry on the
  /// same day, or today if there is none.
  Future<void> startingMoneyToEntry() async {
    final setting = await select(moneySettings).getSingleOrNull();
    if (setting == null) return;
    if (setting.startingBalance > 0) {
      final day = moneyEntries.occurredAt.min();
      final first = await (selectOnly(moneyEntries)..addColumns([day]))
          .map((row) => row.read(day))
          .getSingle();
      final language = await (selectOnly(appSettings)
            ..addColumns([appSettings.language])
            ..limit(1))
          .map((row) => row.readWithConverter(appSettings.language))
          .getSingleOrNull();
      final now = DateTime.now();
      await into(moneyEntries).insert(MoneyEntriesCompanion.insert(
        category: 'masuklain',
        isIncome: true,
        amount: setting.startingBalance,
        occurredAt: first ?? now,
        note: Value(
          language == AppLanguage.english ? 'Starting money' : 'Uang awal',
        ),
        createdAt: Value(now),
      ));
    }
    await delete(moneySettings).go();
  }

  Future<void> _createTableIfMissing(
    Migrator migrator,
    TableInfo<Table, dynamic> table,
  ) async {
    final existing = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable<String>(table.actualTableName)],
    ).get();
    if (existing.isEmpty) {
      await migrator.createTable(table);
    }
  }

  Future<void> _addColumnIfMissing(
    Migrator migrator,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final existingColumns = await customSelect(
      'PRAGMA table_info(${table.actualTableName})',
    ).get();
    final columnExists = existingColumns.any(
      (row) => row.read<String>('name') == column.name,
    );
    if (!columnExists) {
      await migrator.addColumn(table, column);
    }
  }

  Future<void> _addHabitColumnIfMissing(
    Migrator migrator,
    GeneratedColumn<Object> column,
  ) async {
    final existingColumns = await customSelect('PRAGMA table_info(habits)').get();
    final columnExists = existingColumns.any(
      (row) => row.read<String>('name') == column.name,
    );
    if (!columnExists) {
      await migrator.addColumn(habits, column);
    }
  }

  // user_profile.created_at memakai clientDefault (tanpa SQL default), jadi
  // `addColumn` akan menghasilkan `ADD COLUMN ... NOT NULL` yang ditolak SQLite
  // pada tabel berisi baris. Tambahkan nullable lalu backfill dengan timestamp.
  Future<void> _addCreatedAtIfNeeded(Migrator migrator) async {
    final existingColumns = await customSelect(
      'PRAGMA table_info(user_profile)',
    ).get();
    final columnExists = existingColumns.any(
      (row) => row.read<String>('name') == 'created_at',
    );
    if (columnExists) return;
    await customStatement(
      'ALTER TABLE user_profile ADD COLUMN created_at INTEGER;',
    );
    await customStatement(
      'UPDATE user_profile SET created_at = '
      "CAST(strftime('%s', 'now') AS INTEGER) "
      'WHERE created_at IS NULL;',
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    return openDatabaseExecutor(
      path: p.join(dbFolder.path, 'tazk.sqlite'),
      open: (file) => NativeDatabase.createInBackground(file),
    );
  });
}

/// Opens the database file, quarantining a corrupt file first and retrying the
/// open once if it throws anyway. A second failure is logged and rethrown as a
/// clear [StateError] — a corrupt/unwritable database must never brick startup.
Future<QueryExecutor> openDatabaseExecutor({
  required String path,
  required QueryExecutor Function(File file) open,
}) async {
  final file = File(path);
  final recovery = await ensureHealthyDatabaseFile(path);
  if (recovery.quarantined) {
    debugPrint(
      'AppDatabase: corrupt database quarantined, starting fresh '
      '(backup at ${p.basename(path)}.corrupt-*)',
    );
    databaseRecoveredFromCorruption.value = true;
  }
  try {
    return open(file);
  } catch (error) {
    debugPrint('AppDatabase: database open failed ($error); retrying once.');
    final retryRecovery = await ensureHealthyDatabaseFile(path);
    if (retryRecovery.quarantined) {
      databaseRecoveredFromCorruption.value = true;
    }
    try {
      return open(file);
    } catch (secondError) {
      debugPrint('AppDatabase: database open failed again: $secondError');
      throw StateError('Gagal membuka database: $secondError');
    }
  }
}
