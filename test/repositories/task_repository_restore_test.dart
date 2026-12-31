import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/gamification_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/data/repositories/task_repository.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:tazk/widgets/home_widget_service.dart';

void main() {
  late AppDatabase db;
  late GamificationRepository gamification;
  late TaskRepository tasks;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final notifications = NotificationService.instance;
    final settings = SettingsRepository(db);
    final widgets = HomeWidgetService(db, settings);
    gamification = GamificationRepository(db, notifications, settings, widgets);
    tasks = TaskRepository(db, gamification, notifications, settings, widgets);
  });

  Future<int> newTask() => tasks.createTask(
        title: 'Belanja',
        date: DateTime(2026, 11, 1),
        time: DateTime(2026, 11, 1, 9),
        priority: TaskPriority.high,
        location: 'Pasar',
        autoCompleteSubtasks: false,
      );

  test('restoreTask brings back an open task with its subtasks', () async {
    final id = await newTask();
    final first = await tasks.addSubtask(id, 'Beras');
    await tasks.addSubtask(id, 'Gula');
    await tasks.toggleSubtask(first, true);
    final taskBefore = await db.select(db.tasks).get();
    final subtasksBefore = await db.select(db.subtasks).get();

    final deleted = await tasks.deleteTask(id);
    expect(await db.select(db.tasks).get(), isEmpty);
    await tasks.restoreTask(deleted!);

    expect(await db.select(db.tasks).get(), taskBefore);
    expect(await db.select(db.subtasks).get(), subtasksBefore);
    expect(await db.select(db.xpEvents).get(), isEmpty);
  });

  test('restoreTask gives a completed task its XP back', () async {
    final id = await newTask();
    await tasks.completeTask(id);
    final profileBefore = await gamification.ensureProfile();
    final streakBefore = await gamification.ensureStreakState();
    final activeBefore = await gamification.activeDays();

    final deleted = await tasks.deleteTask(id);
    await tasks.restoreTask(deleted!);

    expect(await gamification.ensureProfile(), profileBefore);
    expect(await gamification.ensureStreakState(), streakBefore);
    expect(await gamification.activeDays(), activeBefore);
    expect((await db.select(db.tasks).getSingle()).isCompleted, isTrue);
  });

  test('restoring a task completed on an earlier day leaves today inactive',
      () async {
    final id = await newTask();
    await tasks.completeTask(id);
    final now = DateTime.now();
    final earlier = DateTime(now.year, now.month, now.day - 3, 12);
    await db
        .update(db.tasks)
        .write(TasksCompanion(completedAt: Value(earlier)));
    await db.update(db.xpEvents).write(
          XpEventsCompanion(createdAt: Value(earlier)),
        );
    await db.update(db.streakState).write(
          StreakStateCompanion(
            currentStreak: const Value(0),
            lastActiveDate: Value(earlier),
          ),
        );
    final streakBefore = await gamification.ensureStreakState();

    final deleted = await tasks.deleteTask(id);
    await tasks.restoreTask(deleted!);

    expect(
      await gamification.activeDays(),
      [DateTime(earlier.year, earlier.month, earlier.day)],
    );
    expect(await gamification.ensureStreakState(), streakBefore);
  });

  test('deleteTask returns null when the task is already gone', () async {
    expect(await tasks.deleteTask(404), isNull);
  });
}
