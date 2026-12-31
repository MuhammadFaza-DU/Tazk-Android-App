import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/repositories/backup_repository.dart';
import 'package:tazk/data/repositories/daily_maintenance_service.dart';
import 'package:tazk/data/repositories/gamification_repository.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/data/repositories/task_repository.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:tazk/widgets/home_widget_service.dart';

class _Alarms extends Fake implements NotificationService {
  final actions = <String>[];
  @override
  Future<void> cancelStreakWarning() async => actions.add('cancel');
  @override
  Future<void> scheduleTonightsStreakWarning({
    required String title,
    required String body,
  }) async => actions.add('schedule');
}

class _Tasks extends Fake implements TaskRepository {
  @override
  Future<void> cancelAllReminders() async {}
  @override
  Future<void> rescheduleAllReminders() async {}
}

class _Habits extends Fake implements HabitRepository {
  @override
  Future<void> rescheduleAllReminders() async {}
}

class _Widgets extends Fake implements HomeWidgetService {}

void main() {
  test(
    'restored streak warning follows the new preference and activity',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final now = DateTime(2026, 12, 31, 9);
      final alarms = _Alarms();
      final widgets = _Widgets();
      final rewards = GamificationRepository(
        db,
        alarms,
        SettingsRepository(db),
        widgets,
        now: () => now,
      );
      final maintenance = DailyMaintenanceService(
        _Tasks(),
        _Habits(),
        rewards,
        widgets,
      );
      final backup = BackupRepository(db);
      await db
          .into(db.appSettings)
          .insert(
            const AppSettingsCompanion(notifyStreakWarning: Value(false)),
          );
      final disabled = await backup.exportBackupJson();
      await db
          .update(db.appSettings)
          .write(const AppSettingsCompanion(notifyStreakWarning: Value(true)));
      final enabled = await backup.exportBackupJson();
      await db
          .into(db.streakState)
          .insert(StreakStateCompanion(lastActiveDate: Value(now)));
      final active = await backup.exportBackupJson();
      for (final file in [disabled, enabled, active]) {
        await backup.importBackupJson(file);
        await maintenance.rescheduleAfterRestore();
      }
      expect(alarms.actions, ['cancel', 'schedule', 'cancel']);
    },
  );
}
