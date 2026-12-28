import 'package:drift/drift.dart';

import '../database/database.dart';
import '../models/enums.dart';
import '../../widgets/home_widget_service.dart';

/// How long a backup counts as recent.
const backupReminderInterval = Duration(days: 30);

/// How long "Later" keeps the reminder quiet.
const backupReminderSnooze = Duration(days: 7);

const defaultFocusPresets = [15, 25, 45, 60];

/// The focus lengths to choose from, in minutes.
List<int> focusPresetsOf(AppSetting? settings) {
  final stored = [
    for (final part in (settings?.focusPresets ?? '').split(','))
      if (int.tryParse(part) case final minutes? when minutes > 0) minutes,
  ];
  return stored.length == defaultFocusPresets.length
      ? stored
      : defaultFocusPresets;
}

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<AppSetting> ensureSettings() async {
    final existing = await _db.select(_db.appSettings).getSingleOrNull();
    if (existing != null) return existing;
    final id =
        await _db.into(_db.appSettings).insert(const AppSettingsCompanion());
    return (_db.select(_db.appSettings)..where((s) => s.id.equals(id)))
        .getSingle();
  }

  Stream<AppSetting> watchSettings() {
    return _db.select(_db.appSettings).watchSingleOrNull().map(
          (settings) =>
              settings ??
              const AppSetting(
                id: 0,
                themeMode: AppThemeMode.light,
                language: AppLanguage.indonesian,
                notifyTasks: true,
                notifyHabits: true,
                notifyStreakWarning: true,
                notifyFreezeUsed: true,
                notifyFocusSession: true,
                checkUpdates: true,
                skippedUpdateVersion: null,
              ),
        );
  }

  Future<void> updateThemeMode(AppThemeMode themeMode) async {
    final settings = await ensureSettings();
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(settings.id)))
        .write(AppSettingsCompanion(themeMode: Value(themeMode)));
    // Homescreen widgets follow the APP theme (they cannot read the DB), so a
    // theme change must push the new tazk_widget_dark immediately.
    await HomeWidgetService(_db, this).refreshAll();
  }

  Future<void> updateLanguage(AppLanguage language) async {
    final settings = await ensureSettings();
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(settings.id)))
        .write(AppSettingsCompanion(language: Value(language)));
    await HomeWidgetService(_db, this).refreshMoneyWidget();
  }

  Future<void> updateNotificationPref({
    bool? notifyTasks,
    bool? notifyHabits,
    bool? notifyStreakWarning,
    bool? notifyFreezeUsed,
    bool? notifyFocusSession,
  }) async {
    final settings = await ensureSettings();
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(settings.id)))
        .write(
      AppSettingsCompanion(
        notifyTasks: notifyTasks != null ? Value(notifyTasks) : const Value.absent(),
        notifyHabits:
            notifyHabits != null ? Value(notifyHabits) : const Value.absent(),
        notifyStreakWarning: notifyStreakWarning != null
            ? Value(notifyStreakWarning)
            : const Value.absent(),
        notifyFreezeUsed: notifyFreezeUsed != null
            ? Value(notifyFreezeUsed)
            : const Value.absent(),
        notifyFocusSession: notifyFocusSession != null
            ? Value(notifyFocusSession)
            : const Value.absent(),
      ),
    );
  }

  Future<void> updateFocusPresets(List<int> minutes) async {
    final settings = await ensureSettings();
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(settings.id)))
        .write(AppSettingsCompanion(focusPresets: Value(minutes.join(','))));
  }

  Future<void> remindBackupIn(Duration delay) async {
    final settings = await ensureSettings();
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(settings.id)))
        .write(
      AppSettingsCompanion(backupRemindAt: Value(DateTime.now().add(delay))),
    );
  }

  /// Sentinel pembeda "param `skippedUpdateVersion` tidak disebut" (== jangan
  /// sentuh) dari "dikosongkan eksplisit" (== tulis NULL). Nilai ini mustahil
  /// jadi versi sungguhan karena memuat karakter nol.
  static const String _skipVersionUnset = '\u0000__unset__';

  Future<void> updateCheckPref({
    bool? checkUpdates,
    String? skippedUpdateVersion = _skipVersionUnset,
  }) async {
    final settings = await ensureSettings();
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(settings.id)))
        .write(
      AppSettingsCompanion(
        checkUpdates: checkUpdates != null
            ? Value(checkUpdates)
            : const Value.absent(),
        skippedUpdateVersion: identical(skippedUpdateVersion, _skipVersionUnset)
            ? const Value.absent()
            : Value<String?>(skippedUpdateVersion),
      ),
    );
  }
}
