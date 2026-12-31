import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../database/database.dart';
import '../models/backup_file.dart';
import '../models/enums.dart';
import '../models/money.dart';
import 'settings_repository.dart';

/// Offline JSON export and restore of the whole local database.
///
/// The envelope carries a SHA-256 checksum of its `data` map, so a hand-edited
/// or truncated file is rejected before a single row is touched. A restore runs
/// inside one transaction: if any row fails, the previous data comes back
/// untouched.
///
/// This is the data layer only — refreshing widgets and notifications is the
/// caller's job once [importBackupJson] completes.
class BackupRepository {
  BackupRepository(this._db);

  final AppDatabase _db;

  /// Whether there is anything worth backing up.
  Stream<bool> watchHasUserData() {
    return _db
        .customSelect(
          'SELECT EXISTS(SELECT 1 FROM tasks) OR EXISTS(SELECT 1 FROM habits) '
          'OR EXISTS(SELECT 1 FROM money_entries) AS has_data',
          readsFrom: {_db.tasks, _db.habits, _db.moneyEntries},
        )
        .watchSingle()
        .map((row) => row.read<bool>('has_data'));
  }

  static const _singletons = {
    'appSettings',
    'userProfile',
    'streakState',
    'moneySettings',
  };

  Future<String> exportBackupJson() => _db.transaction(() async {
    final stamp = DateTime.fromMillisecondsSinceEpoch(
      DateTime.now().millisecondsSinceEpoch,
      isUtc: true,
    );
    final header =
        '{"version":$kBackupVersion,"exportedAt":"${stamp.toIso8601String()}","checksum":"';
    const middle = '","data":';
    var bytes = header.length + 64 + middle.length + 1;
    final body = StringBuffer();
    void write(String part) {
      bytes += backupUtf8Length(part);
      ensureBackupSizeWithinLimit(bytes);
      body.write(part);
    }

    // Stream one page at a time in canonical key order. Stop before loading
    // the rest of an oversized database or allocating a second object tree.
    Future<void> table<T extends Table, D extends DataClass>(
      String name,
      TableInfo<T, D> source,
      Map<String, dynamic> Function(D) encode,
    ) async {
      if (body.length > 1) write(',');
      write('"$name":[');
      var count = 0;
      const pageSize = 128;
      final id = source.columnsByName['id']!;
      while (true) {
        final page =
            await (_db.select(source)
                  ..orderBy([(_) => OrderingTerm.asc(id)])
                  ..limit(pageSize, offset: count))
                .get();
        for (final item in page) {
          if (count > 0) {
            if (_singletons.contains(name)) {
              throw BackupException('Duplicate $name.');
            }
            write(',');
          }
          final row = encode(item);
          for (final field in row.values.whereType<String>()) {
            ensureBackupSizeWithinLimit(bytes + field.length);
          }
          write(jsonEncode(_canonicalize(row)));
          count++;
        }
        if (page.length < pageSize) break;
      }
      write(']');
    }

    write('{');
    await table('appSettings', _db.appSettings, _appSettingJson);
    await table('badgeUnlocks', _db.badgeUnlocks, _badgeUnlockJson);
    await table('categories', _db.categories, _categoryJson);
    await table('cosmeticUnlocks', _db.cosmeticUnlocks, _cosmeticUnlockJson);
    await table('focusSessions', _db.focusSessions, _focusSessionJson);
    await table('habitLogs', _db.habitLogs, _habitLogJson);
    await table('habits', _db.habits, _habitJson);
    await table('moneyCategories', _db.moneyCategories, _moneyCategoryJson);
    await table('moneyEntries', _db.moneyEntries, _moneyEntryJson);
    await table('moneySettings', _db.moneySettings, _moneySettingJson);
    await table('streakState', _db.streakState, _streakStateJson);
    await table('subtasks', _db.subtasks, _subtaskJson);
    await table('tasks', _db.tasks, _taskJson);
    await table('userProfile', _db.userProfile, _userProfileJson);
    await table('xpEvents', _db.xpEvents, _xpEventJson);
    write('}');
    final data = body.toString();
    final checksum = sha256.convert(utf8.encode(data));
    return '$header$checksum$middle$data}';
  });

  /// Replaces the entire local database with [json].
  ///
  /// Throws [BackupException] on a malformed envelope, an unsupported version
  /// or a checksum mismatch — all of which are detected before the database is
  /// touched — and on any failure mid-restore, in which case the previous data
  /// is left intact.
  Future<void> importBackupJson(String json) async {
    await prepareImport(json).restore();
  }

  Future<bool> hasStoredFocus() async {
    final row =
        await (_db.select(_db.appSettings)
              ..where((s) => s.focusSession.isNotNull())
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<void> _commit(Map<String, dynamic> data) async {
    try {
      await _db.transaction(() async {
        if (await hasStoredFocus()) throw const ActiveFocusDuringRestore();
        await _deleteAllRows();
        await _restore(data);
      });
    } on BackupException {
      rethrow;
    } catch (error) {
      // The transaction already rolled back; surface one failure type so the
      // caller does not have to know which row type went bad.
      throw const BackupException(
        'Restore rolled back.',
        BackupFailure.storage,
      );
    }
  }

  /// Validates an import without changing the database and returns a summary.
  BackupInspection inspectBackupJson(String json) =>
      prepareImport(json).inspection;

  PreparedBackup prepareImport(String json) {
    final (data, exportedAt) = _verifiedData(json);
    try {
      _validateRows(data);
    } on RangeError {
      throw const BackupException('Invalid field value.');
    }
    int count(String key) => data[key] is List ? (data[key] as List).length : 0;
    return PreparedBackup._(
      BackupInspection(
        exportedAt: exportedAt,
        legacyMoney: !data.containsKey('moneyEntries'),
        taskCount: count('tasks'),
        habitCount: count('habits'),
        moneyCount: count('moneyEntries'),
      ),
      () => _commit(data),
    );
  }

  void _validateRows(Map<String, dynamic> data) {
    for (final row in _rows(data, 'categories')) {
      _categoryFrom(row);
    }
    for (final row in _rows(data, 'tasks')) {
      _taskFrom(row);
    }
    for (final row in _rows(data, 'subtasks')) {
      _subtaskFrom(row);
    }
    for (final row in _rows(data, 'habits')) {
      _habitFrom(row);
    }
    for (final row in _rows(data, 'habitLogs')) {
      _habitLogFrom(row);
    }
    for (final row in _rows(data, 'streakState')) {
      _streakStateFrom(row);
    }
    for (final row in _rows(data, 'badgeUnlocks')) {
      _badgeUnlockFrom(row);
    }
    for (final row in _rows(data, 'userProfile')) {
      _userProfileFrom(row);
    }
    for (final row in _rows(data, 'cosmeticUnlocks')) {
      _cosmeticUnlockFrom(row);
    }
    for (final row in _rows(data, 'appSettings')) {
      _appSettingFrom(row);
    }
    for (final row in _rows(data, 'focusSessions')) {
      _focusSessionFrom(row);
    }
    for (final row in _rows(data, 'xpEvents')) {
      final event = _xpEventFrom(row);
      final delta = event.completionDelta.value;
      if (delta != null &&
          delta != 0 &&
          (delta != event.amount.value.sign ||
              (event.source.value != XpSource.task &&
                  event.source.value != XpSource.habit))) {
        throw const BackupException('Invalid completion count.');
      }
    }
    for (final row in _rows(data, 'moneyCategories')) {
      _moneyCategoryFrom(row);
    }
    for (final row in _rows(data, 'moneyEntries')) {
      _moneyEntryFrom(row);
    }
    for (final row in _rows(data, 'moneySettings')) {
      _moneySettingFrom(row);
    }
  }

  /// Whether restoring [json] would erase money records that exist now.
  ///
  /// Backups written before v9 have no money tables at all, so restoring one
  /// empties them without the file saying so. An unreadable file answers false:
  /// [importBackupJson] rejects it before touching anything.
  Future<bool> importWouldDropMoney(String json) async {
    try {
      return await wouldDropMoney(inspectBackupJson(json));
    } on BackupException {
      return false;
    }
  }

  Future<bool> wouldDropMoney(BackupInspection inspection) async {
    if (!inspection.legacyMoney) return false;
    final row = await _db
        .customSelect(
          'SELECT EXISTS(SELECT 1 FROM money_entries) '
          'OR EXISTS(SELECT 1 FROM money_categories) '
          'OR EXISTS(SELECT 1 FROM money_settings) AS has_money',
        )
        .getSingle();
    return row.read<bool>('has_money');
  }

  /// Canonical SHA-256 (lowercase hex) of a backup `data` map.
  ///
  /// Map keys are sorted at every level, list order is preserved, so the same
  /// data always hashes the same no matter how a JSON encoder ordered keys.
  @visibleForTesting
  static String checksumOf(Map<String, dynamic> data) {
    final canonical = jsonEncode(_canonicalize(data));
    return sha256.convert(utf8.encode(canonical)).toString();
  }

  static Object? _canonicalize(Object? value) {
    if (value is Map) {
      final keys = [for (final key in value.keys) key.toString()]..sort();
      return <String, dynamic>{
        for (final key in keys) key: _canonicalize(value[key]),
      };
    }
    if (value is List) {
      return [for (final entry in value) _canonicalize(entry)];
    }
    return value;
  }

  (Map<String, dynamic>, DateTime?) _verifiedData(String json) {
    backupUtf8Length(json);
    final Object? decoded;
    try {
      decoded = jsonDecode(
        json.startsWith('\uFEFF') ? json.substring(1) : json,
      );
    } on FormatException {
      throw const BackupException('Invalid JSON.', BackupFailure.format);
    }
    if (decoded is! Map<String, dynamic> || decoded['version'] is! int) {
      throw const BackupException('Invalid envelope.', BackupFailure.format);
    }
    final version = decoded['version'];
    if (version != kBackupVersion) {
      throw const BackupException(
        'Unsupported version.',
        BackupFailure.version,
      );
    }
    final checksum = decoded['checksum'];
    if (checksum is! String) {
      throw const BackupException('The backup has no checksum.');
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic> || data['tasks'] is! List) {
      throw const BackupException('The backup has no data.');
    }
    final stamp = decoded['exportedAt'];
    final date = stamp is String ? DateTime.tryParse(stamp) : null;
    if (stamp != null && date == null) {
      throw const BackupException('Invalid date.');
    }
    for (final rows in data.values) {
      if (rows is! List ||
          rows.any(
            (row) =>
                row is! Map<String, dynamic> ||
                row.values.any(
                  (v) => v is List || v is Map || (v is double && !v.isFinite),
                ),
          )) {
        throw const BackupException('Invalid table.');
      }
    }
    if (checksumOf(data) != checksum.trim().toLowerCase()) {
      throw const BackupException(
        'The backup checksum does not match its contents.',
      );
    }
    _requireSingleRowTables(data);
    return (data, date);
  }

  /// Settings, profile and streak live in single-row tables: consumers read
  /// them with `getSingleOrNull()`, so a second row would import cleanly and
  /// then make those reads throw `StateError`.
  void _requireSingleRowTables(Map<String, dynamic> data) {
    for (final table in _singletons) {
      final rows = data[table];
      if (rows is List && rows.length > 1) {
        throw BackupException(
          'The backup has ${rows.length} "$table" rows; '
          'that table holds exactly one.',
        );
      }
    }
  }

  Future<void> _deleteAllRows() async {
    // Children first: `PRAGMA foreign_keys` is OFF in this app, but this order
    // stays correct if it is ever switched on.
    await _db.delete(_db.subtasks).go();
    await _db.delete(_db.habitLogs).go();
    await _db.delete(_db.focusSessions).go();
    await _db.delete(_db.xpEvents).go();
    await _db.delete(_db.badgeUnlocks).go();
    await _db.delete(_db.cosmeticUnlocks).go();
    await _db.delete(_db.tasks).go();
    await _db.delete(_db.habits).go();
    await _db.delete(_db.categories).go();
    await _db.delete(_db.userProfile).go();
    await _db.delete(_db.appSettings).go();
    await _db.delete(_db.streakState).go();
    await _db.delete(_db.moneyEntries).go();
    await _db.delete(_db.moneyCategories).go();
    await _db.delete(_db.moneySettings).go();
  }

  Future<void> _restore(Map<String, dynamic> data) async {
    // Convert lazily so restoring a large table does not keep another full
    // collection of Drift companions alongside the validated JSON.
    Future<void> insert<D extends DataClass>(
      TableInfo<Table, D> table,
      String key,
      Insertable<D> Function(_Row) convert,
    ) async {
      for (final row in _rows(data, key)) {
        await _db.into(table).insert(convert(row));
      }
    }

    await insert(_db.categories, 'categories', _categoryFrom);
    await insert(_db.tasks, 'tasks', _taskFrom);
    await insert(_db.habits, 'habits', _habitFrom);
    await insert(_db.subtasks, 'subtasks', _subtaskFrom);
    await insert(_db.habitLogs, 'habitLogs', _habitLogFrom);
    await insert(_db.focusSessions, 'focusSessions', _focusSessionFrom);
    await insert(_db.badgeUnlocks, 'badgeUnlocks', _badgeUnlockFrom);
    await insert(_db.cosmeticUnlocks, 'cosmeticUnlocks', _cosmeticUnlockFrom);
    await insert(_db.userProfile, 'userProfile', _userProfileFrom);
    await insert(_db.appSettings, 'appSettings', _appSettingFrom);
    await insert(_db.streakState, 'streakState', _streakStateFrom);
    await insert(_db.xpEvents, 'xpEvents', _xpEventFrom);
    await insert(_db.moneyCategories, 'moneyCategories', _moneyCategoryFrom);
    await insert(_db.moneyEntries, 'moneyEntries', _moneyEntryFrom);
    await insert(_db.moneySettings, 'moneySettings', _moneySettingFrom);
    await _db.startingMoneyToEntry();
  }

  Iterable<_Row> _rows(Map<String, dynamic> data, String table) sync* {
    final value = data[table];
    if (value == null) return;
    if (value is! List) {
      throw BackupException('"$table" is not a list.');
    }
    final ids = <int>{};
    final unique = <Object>{};
    for (final raw in value) {
      final row = _row(raw, table);
      final key = switch (table) {
        'habitLogs' => (
          row.intValue('habitId'),
          row.date('date').millisecondsSinceEpoch ~/ 1000,
        ),
        'badgeUnlocks' => row.intValue('rank'),
        'cosmeticUnlocks' => row.intValue('levelMilestone'),
        _ => null,
      };
      if (!ids.add(row.intValue('id')) || (key != null && !unique.add(key))) {
        throw BackupException('Duplicate row in $table.');
      }
      yield row;
    }
  }

  _Row _row(Object? value, String table) {
    if (value is Map<String, dynamic>) return _Row(value, table);
    throw BackupException('"$table" contains a row that is not an object.');
  }

  Map<String, dynamic> _categoryJson(Category row) => {
    'id': row.id,
    'name': row.name,
    'color': row.color.index,
  };

  Map<String, dynamic> _taskJson(Task row) => {
    'id': row.id,
    'title': row.title,
    'date': row.date.toIso8601String(),
    'time': row.time?.toIso8601String(),
    'priority': row.priority.index,
    'isCompleted': row.isCompleted,
    if (row.completedAt != null)
      'completedAt': row.completedAt!.toIso8601String(),
    'location': row.location,
    'autoCompleteSubtasks': row.autoCompleteSubtasks,
    'categoryId': row.categoryId,
    'createdAt': row.createdAt.toIso8601String(),
  };

  Map<String, dynamic> _subtaskJson(Subtask row) => {
    'id': row.id,
    'taskId': row.taskId,
    'title': row.title,
    'isCompleted': row.isCompleted,
    'position': row.position,
  };

  Map<String, dynamic> _habitJson(Habit row) => {
    'id': row.id,
    'name': row.name,
    'frequency': row.frequency.index,
    'scheduledTime': row.scheduledTime?.toIso8601String(),
    'hasProgress': row.hasProgress,
    'targetMinutes': row.targetMinutes,
    'isActive': row.isActive,
    'categoryId': row.categoryId,
    'createdAt': row.createdAt.toIso8601String(),
    'customDaysOfWeek': row.customDaysOfWeek,
    'customInterval': row.customInterval,
    'customDayOfMonth': row.customDayOfMonth,
    'customFrequencyType': row.customFrequencyType,
    'startDate': row.startDate?.toIso8601String(),
    'endDate': row.endDate?.toIso8601String(),
    'skippedDates': row.skippedDates,
    'pastSchedules': row.pastSchedules,
  };

  Map<String, dynamic> _habitLogJson(HabitLog row) => {
    'id': row.id,
    'habitId': row.habitId,
    'date': row.date.toIso8601String(),
    'isCompleted': row.isCompleted,
    'progressMinutes': row.progressMinutes,
  };

  Map<String, dynamic> _streakStateJson(StreakStateData row) => {
    'id': row.id,
    'currentStreak': row.currentStreak,
    'longestStreak': row.longestStreak,
    'freezeCount': row.freezeCount,
    'freezeProgressDays': row.freezeProgressDays,
    'lastActiveDate': row.lastActiveDate?.toIso8601String(),
  };

  Map<String, dynamic> _badgeUnlockJson(BadgeUnlock row) => {
    'id': row.id,
    'rank': row.rank.index,
    'unlockedAt': row.unlockedAt.toIso8601String(),
  };

  Map<String, dynamic> _userProfileJson(UserProfileData row) => {
    'id': row.id,
    'name': row.name,
    'avatarId': row.avatarId,
    'xp': row.xp,
    'level': row.level,
    'createdAt': row.createdAt.toIso8601String(),
  };

  Map<String, dynamic> _cosmeticUnlockJson(CosmeticUnlock row) => {
    'id': row.id,
    'levelMilestone': row.levelMilestone,
    'unlockedAt': row.unlockedAt.toIso8601String(),
  };

  Map<String, dynamic> _appSettingJson(AppSetting row) => {
    'id': row.id,
    'themeMode': row.themeMode.index,
    'language': row.language.index,
    'notifyTasks': row.notifyTasks,
    'notifyHabits': row.notifyHabits,
    'notifyStreakWarning': row.notifyStreakWarning,
    'notifyFreezeUsed': row.notifyFreezeUsed,
    'notifyFocusSession': row.notifyFocusSession,
    'checkUpdates': row.checkUpdates,
    'skippedUpdateVersion': row.skippedUpdateVersion,
    'focusPresets': row.focusPresets,
  };

  Map<String, dynamic> _focusSessionJson(FocusSession row) => {
    'id': row.id,
    'startedAt': row.startedAt.toIso8601String(),
    'minutes': row.minutes,
    'habitId': row.habitId,
    'completed': row.completed,
  };

  Map<String, dynamic> _xpEventJson(XpEvent row) => {
    'id': row.id,
    'createdAt': row.createdAt.toIso8601String(),
    'amount': row.amount,
    'source': row.source.index,
    if (row.completionDelta != null) 'completionDelta': row.completionDelta,
  };

  Map<String, dynamic> _moneyCategoryJson(MoneyCategory row) => {
    'id': row.id,
    'kind': row.kind.index,
    'name': row.name,
    'icon': row.icon,
    'color': row.color.index,
    'isArchived': row.isArchived,
  };

  Map<String, dynamic> _moneyEntryJson(MoneyEntry row) => {
    'id': row.id,
    'category': row.category,
    'isIncome': row.isIncome,
    'amount': row.amount,
    'occurredAt': row.occurredAt.toIso8601String(),
    'note': row.note,
    'createdAt': row.createdAt.toIso8601String(),
  };

  Map<String, dynamic> _moneySettingJson(MoneySetting row) => {
    'id': row.id,
    'startingBalance': row.startingBalance,
  };

  // Fallbacks below mirror the column defaults in `tables.dart`, so a backup
  // written before a column existed restores the same value a fresh row gets.
  CategoriesCompanion _categoryFrom(_Row row) => CategoriesCompanion(
    id: Value(row.intValue('id')),
    name: Value(row.string('name')),
    color: Value(CategoryColor.values[row.intValue('color')]),
  );

  TasksCompanion _taskFrom(_Row row) => TasksCompanion(
    id: Value(row.intValue('id')),
    title: Value(row.string('title')),
    date: Value(row.date('date')),
    time: Value(row.dateOrNull('time')),
    priority: Value(TaskPriority.values[row.intValue('priority')]),
    isCompleted: Value(row.boolOr('isCompleted', false)),
    completedAt: Value(row.dateOrNull('completedAt')),
    location: Value(row.stringOrNull('location')),
    autoCompleteSubtasks: Value(row.boolOr('autoCompleteSubtasks', true)),
    categoryId: Value(row.intOrNull('categoryId')),
    createdAt: Value(row.dateOrNull('createdAt') ?? DateTime.now()),
  );

  SubtasksCompanion _subtaskFrom(_Row row) => SubtasksCompanion(
    id: Value(row.intValue('id')),
    taskId: Value(row.intValue('taskId')),
    title: Value(row.string('title')),
    isCompleted: Value(row.boolOr('isCompleted', false)),
    position: Value(row.intOr('position', 0)),
  );

  HabitsCompanion _habitFrom(_Row row) => HabitsCompanion(
    id: Value(row.intValue('id')),
    name: Value(row.string('name')),
    frequency: Value(HabitFrequency.values[row.intValue('frequency')]),
    scheduledTime: Value(row.dateOrNull('scheduledTime')),
    hasProgress: Value(row.boolOr('hasProgress', false)),
    targetMinutes: Value(row.intOrNull('targetMinutes')),
    isActive: Value(row.boolOr('isActive', true)),
    categoryId: Value(row.intOrNull('categoryId')),
    createdAt: Value(row.dateOrNull('createdAt') ?? DateTime.now()),
    customDaysOfWeek: Value(row.intOrNull('customDaysOfWeek')),
    customInterval: Value(row.intOrNull('customInterval')),
    customDayOfMonth: Value(row.intOrNull('customDayOfMonth')),
    customFrequencyType: Value(row.intOrNull('customFrequencyType')),
    startDate: Value(row.dateOrNull('startDate')),
    endDate: Value(row.dateOrNull('endDate')),
    skippedDates: Value(row.stringOrNull('skippedDates')),
    pastSchedules: Value(row.stringOrNull('pastSchedules')),
  );

  HabitLogsCompanion _habitLogFrom(_Row row) => HabitLogsCompanion(
    id: Value(row.intValue('id')),
    habitId: Value(row.intValue('habitId')),
    date: Value(row.date('date')),
    isCompleted: Value(row.boolOr('isCompleted', false)),
    progressMinutes: Value(row.intOr('progressMinutes', 0)),
  );

  StreakStateCompanion _streakStateFrom(_Row row) => StreakStateCompanion(
    id: Value(row.intValue('id')),
    currentStreak: Value(row.intOr('currentStreak', 0)),
    longestStreak: Value(row.intOr('longestStreak', 0)),
    freezeCount: Value(row.intOr('freezeCount', 0)),
    freezeProgressDays: Value(row.intOr('freezeProgressDays', 0)),
    lastActiveDate: Value(row.dateOrNull('lastActiveDate')),
  );

  BadgeUnlocksCompanion _badgeUnlockFrom(_Row row) => BadgeUnlocksCompanion(
    id: Value(row.intValue('id')),
    rank: Value(StreakRank.values[row.intValue('rank')]),
    unlockedAt: Value(row.dateOrNull('unlockedAt') ?? DateTime.now()),
  );

  UserProfileCompanion _userProfileFrom(_Row row) => UserProfileCompanion(
    id: Value(row.intValue('id')),
    name: Value(row.stringOrNull('name') ?? ''),
    avatarId: Value(row.stringOrNull('avatarId') ?? 'default'),
    xp: Value(row.intOr('xp', 0)),
    level: Value(row.intOr('level', 1)),
    createdAt: Value(_joinedAt(row.dateOrNull('createdAt'))),
  );

  /// Backups made while the join date was stored in milliseconds carry a year
  /// in the 58000s; undo the same factor of 1000 that migration v9 does.
  static DateTime _joinedAt(DateTime? value) {
    if (value == null) return DateTime.now();
    if (value.year < 5138) return value;
    return DateTime.fromMillisecondsSinceEpoch(
      value.millisecondsSinceEpoch ~/ 1000,
    );
  }

  CosmeticUnlocksCompanion _cosmeticUnlockFrom(_Row row) =>
      CosmeticUnlocksCompanion(
        id: Value(row.intValue('id')),
        levelMilestone: Value(row.intValue('levelMilestone')),
        unlockedAt: Value(row.dateOrNull('unlockedAt') ?? DateTime.now()),
      );

  AppSettingsCompanion _appSettingFrom(_Row row) => AppSettingsCompanion(
    // Never resume the source phone's timer against a reused habit ID.
    focusSession: const Value(null),
    id: Value(row.intValue('id')),
    themeMode: Value(AppThemeMode.values[row.intOr('themeMode', 0)]),
    language: Value(AppLanguage.values[row.intOr('language', 0)]),
    notifyTasks: Value(row.boolOr('notifyTasks', true)),
    notifyHabits: Value(row.boolOr('notifyHabits', true)),
    notifyStreakWarning: Value(row.boolOr('notifyStreakWarning', true)),
    notifyFreezeUsed: Value(row.boolOr('notifyFreezeUsed', true)),
    notifyFocusSession: Value(row.boolOr('notifyFocusSession', true)),
    checkUpdates: Value(row.boolOr('checkUpdates', true)),
    skippedUpdateVersion: Value(row.stringOrNull('skippedUpdateVersion')),
    focusPresets: Value(row.stringOrNull('focusPresets')),
    // Not in the file: whoever restores one clearly has a backup.
    backupRemindAt: Value(DateTime.now().add(backupReminderInterval)),
  );

  FocusSessionsCompanion _focusSessionFrom(_Row row) => FocusSessionsCompanion(
    id: Value(row.intValue('id')),
    startedAt: Value(row.date('startedAt')),
    minutes: Value(row.intValue('minutes')),
    habitId: Value(row.intOrNull('habitId')),
    completed: Value(row.boolOr('completed', true)),
  );

  XpEventsCompanion _xpEventFrom(_Row row) => XpEventsCompanion(
    id: Value(row.intValue('id')),
    createdAt: Value(row.dateOrNull('createdAt') ?? DateTime.now()),
    amount: Value(row.intValue('amount')),
    source: Value(XpSource.values[row.intValue('source')]),
    completionDelta: Value(row.intOrNull('completionDelta')),
  );

  MoneyCategoriesCompanion _moneyCategoryFrom(_Row row) =>
      MoneyCategoriesCompanion(
        id: Value(row.intValue('id')),
        kind: Value(MoneyKind.values[row.intValue('kind')]),
        name: Value(row.string('name')),
        icon: Value(row.string('icon')),
        color: Value(CategoryColor.values[row.intValue('color')]),
        isArchived: Value(row.boolOr('isArchived', false)),
      );

  MoneyEntriesCompanion _moneyEntryFrom(_Row row) => MoneyEntriesCompanion(
    id: Value(row.intValue('id')),
    category: Value(row.string('category')),
    isIncome: Value(row.boolOr('isIncome', false)),
    amount: Value(row.intValue('amount')),
    occurredAt: Value(row.date('occurredAt')),
    note: Value(row.stringOrNull('note')),
    createdAt: Value(row.dateOrNull('createdAt') ?? DateTime.now()),
  );

  MoneySettingsCompanion _moneySettingFrom(_Row row) => MoneySettingsCompanion(
    id: Value(row.intValue('id')),
    startingBalance: Value(row.intOr('startingBalance', 0)),
  );
}

class ActiveFocusDuringRestore extends BackupException {
  const ActiveFocusDuringRestore() : super('Active focus session.');
}

class PreparedBackup {
  PreparedBackup._(this.inspection, this.restore);
  final BackupInspection inspection;
  final Future<void> Function() restore;
}

/// Typed accessors for one decoded row.
///
/// Every failure names the table and key so a corrupt file is explainable
/// instead of surfacing as a bare cast error.
class _Row {
  _Row(this._values, this._table);

  final Map<String, dynamic> _values;
  final String _table;

  int intValue(String key) {
    final value = _values[key];
    if (value is int) return value;
    throw BackupException('"$_table.$key" is not a whole number.');
  }

  int intOr(String key, int fallback) =>
      _values[key] == null ? fallback : intValue(key);

  int? intOrNull(String key) => _values[key] == null ? null : intValue(key);

  bool boolOr(String key, bool fallback) {
    final value = _values[key];
    if (value == null) return fallback;
    if (value is bool) return value;
    throw BackupException('"$_table.$key" is not true or false.');
  }

  String string(String key) {
    final value = _values[key];
    if (value is String) return value;
    throw BackupException('"$_table.$key" is not text.');
  }

  String? stringOrNull(String key) => _values[key] == null ? null : string(key);

  DateTime date(String key) {
    final parsed = DateTime.tryParse(string(key));
    if (parsed == null) {
      throw BackupException('"$_table.$key" is not a date.');
    }
    return parsed;
  }

  DateTime? dateOrNull(String key) => _values[key] == null ? null : date(key);
}
