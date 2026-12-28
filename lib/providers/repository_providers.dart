import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/backup_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/daily_maintenance_service.dart';
import '../data/repositories/focus_repository.dart';
import '../data/repositories/gamification_repository.dart';
import '../data/repositories/habit_repository.dart';
import '../data/repositories/money_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/task_repository.dart';
import 'database_provider.dart';
import 'home_widget_provider.dart';
import 'notification_provider.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider));
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(appDatabaseProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(appDatabaseProvider));
});

final moneyRepositoryProvider = Provider<MoneyRepository>((ref) {
  return MoneyRepository(
    ref.watch(appDatabaseProvider),
    onChanged: ref.watch(homeWidgetServiceProvider).refreshMoneyWidget,
  );
});

final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  return GamificationRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(homeWidgetServiceProvider),
  );
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(gamificationRepositoryProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(homeWidgetServiceProvider),
  );
});

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(gamificationRepositoryProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(homeWidgetServiceProvider),
  );
});

final focusRepositoryProvider = Provider<FocusRepository>((ref) {
  return FocusRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(habitRepositoryProvider),
  );
});

final dailyMaintenanceServiceProvider = Provider<DailyMaintenanceService>((ref) {
  return DailyMaintenanceService(
    ref.watch(taskRepositoryProvider),
    ref.watch(habitRepositoryProvider),
    ref.watch(gamificationRepositoryProvider),
    ref.watch(homeWidgetServiceProvider),
  );
});
