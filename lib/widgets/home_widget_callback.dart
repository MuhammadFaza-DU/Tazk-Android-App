import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../data/database/database.dart';
import '../data/repositories/gamification_repository.dart';
import '../data/repositories/habit_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/task_repository.dart';
import '../notifications/notification_service.dart';
import 'home_widget_service.dart';

/// Entry point for taps on the homescreen widgets' checkboxes.
///
/// Runs in a separate background isolate (no [ProviderScope]), so it wires up
/// its own throwaway copy of the repository graph directly against the same
/// on-disk database, completes the tapped task/habit, and pushes a refreshed
/// snapshot back to the widgets before the isolate is torn down.
@pragma('vm:entry-point')
Future<void> homeWidgetBackgroundCallback(Uri? uri) async {
  if (uri == null) return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final db = AppDatabase();
  try {
    final notifications = NotificationService.instance;
    await notifications.initialize();
    final settings = SettingsRepository(db);
    final widgetService = HomeWidgetService(db, settings);
    final gamification =
        GamificationRepository(db, notifications, settings, widgetService);
    final taskRepository =
        TaskRepository(db, gamification, notifications, settings, widgetService);
    final habitRepository =
        HabitRepository(db, gamification, notifications, settings, widgetService);

    final query = uri.queryParameters;
    final id = int.tryParse(query['id'] ?? '');
    final day = DateTime.tryParse(query['day'] ?? '');
    // A tap says which state it wants, so tapping twice cannot undo itself.
    final done = query['done'] != '0';
    widgetService.calendarDay = DateTime.tryParse(query['calendar'] ?? '');

    switch (uri.host) {
      case 'refresh':
        await widgetService.refreshAll();
      case 'calendar' when day != null:
        await widgetService.showCalendarDay(day);
      case 'task' when id != null:
        await (done
            ? taskRepository.completeTask(id)
            : taskRepository.uncompleteTask(id));
        await widgetService.refreshAll();
      case 'habit' when id != null && day != null:
        await (done
            ? habitRepository.completeHabitOnDate(id, day)
            : habitRepository.uncompleteHabitOnDate(id, day));
        await widgetService.refreshAll();
    }
  } catch (error) {
    debugPrint('homeWidgetBackgroundCallback failed: $error');
  } finally {
    await db.close();
  }
}

