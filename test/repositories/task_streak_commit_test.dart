import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/gamification_repository.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/data/repositories/task_repository.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:tazk/widgets/home_widget_service.dart';

class _Alarms extends Fake implements NotificationService {
  int streakCancellations = 0;
  bool rejectTaskReminder = false;
  final taskCancellations = <int>[];

  @override
  Future<void> cancelStreakWarning() async {
    streakCancellations++;
  }

  @override
  Future<void> cancelTaskReminder(int taskId) async {
    taskCancellations.add(taskId);
    if (rejectTaskReminder) throw StateError('task reminder unavailable');
  }

  @override
  Future<void> cancelHabitReminder(int habitId) async {}

  @override
  Future<void> scheduleHabitReminder({
    required String title,
    required String body,
    required Habit habit,
    bool doneToday = false,
  }) async {}
}

class _Widgets extends Fake implements HomeWidgetService {
  @override
  Future<void> refreshAll() async {}
}

void main() {
  test(
    'habit completion refreshes the streak alarm only after commit',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final alarms = _Alarms();
      final settings = SettingsRepository(db);
      final widgets = _Widgets();
      final rewards = GamificationRepository(db, alarms, settings, widgets);
      final habits = HabitRepository(db, rewards, alarms, settings, widgets);
      final id = await db
          .into(db.habits)
          .insert(
            HabitsCompanion.insert(
              name: 'Daily',
              frequency: HabitFrequency.daily,
            ),
          );
      await db.customStatement('''
      CREATE TRIGGER reject_badge BEFORE INSERT ON badge_unlocks
      BEGIN SELECT RAISE(ABORT, 'reject badge'); END
    ''');
      await expectLater(
        habits.completeHabitToday(id),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('reject badge'),
          ),
        ),
      );
      expect(await db.select(db.habitLogs).get(), isEmpty);
      expect(await db.select(db.xpEvents).get(), isEmpty);
      expect(alarms.streakCancellations, 0);
      await db.customStatement('DROP TRIGGER reject_badge');
      await habits.completeHabitToday(id);
      expect(alarms.streakCancellations, 1);
      expect((await db.select(db.xpEvents).getSingle()).amount, 15);
    },
  );

  test(
    'a failed task reminder does not skip the streak refresh after commit',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final alarms = _Alarms()..rejectTaskReminder = true;
      final settings = SettingsRepository(db);
      final widgets = _Widgets();
      final rewards = GamificationRepository(db, alarms, settings, widgets);
      final tasks = TaskRepository(db, rewards, alarms, settings, widgets);
      final id = await tasks.createTask(
        title: 'Saved',
        date: DateTime(2026, 12, 31),
        priority: TaskPriority.high,
        subtasks: const ['Done'],
        checkedIndices: const {0},
      );
      expect((await db.select(db.tasks).getSingle()).id, id);
      expect(alarms.taskCancellations, [id]);
      expect(alarms.streakCancellations, 1);
      expect((await db.select(db.xpEvents).getSingle()).amount, 15);
    },
  );

  for (final path in ['edit', 'create', 'task', 'subtask']) {
    test(
      '$path: rollback keeps streak alarm; retry cancels exactly once',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final alarms = _Alarms();
        final settings = SettingsRepository(db);
        final widgets = _Widgets();
        final rewards = GamificationRepository(db, alarms, settings, widgets);
        final tasks = TaskRepository(db, rewards, alarms, settings, widgets);
        final date = DateTime(2026, 12, 31);
        final initialStreak = await rewards.ensureStreakState();
        final initialProfile = await rewards.ensureProfile();
        late Task original;
        late Subtask row;
        if (path != 'create') {
          original = await db
              .into(db.tasks)
              .insertReturning(
                TasksCompanion.insert(
                  title: 'Draft',
                  date: date,
                  priority: TaskPriority.high,
                ),
              );
          row = await db
              .into(db.subtasks)
              .insertReturning(
                SubtasksCompanion.insert(
                  taskId: original.id,
                  title: 'Last item',
                ),
              );
        }
        Future<void> save() async {
          switch (path) {
            case 'edit':
              await tasks.updateTaskWithChecklist(
                original.copyWith(title: 'Saved'),
                original: original,
                before: [row],
                draft: [row.copyWith(isCompleted: true)],
              );
            case 'create':
              await tasks.createTask(
                title: 'Saved',
                date: date,
                priority: TaskPriority.high,
                subtasks: const ['Last item'],
                checkedIndices: const {0},
              );
            case 'task':
              await tasks.completeTask(original.id);
            case 'subtask':
              await tasks.toggleSubtask(row.id, true);
          }
        }

        // Editing persists the last tick after calculating rewards. Other paths
        // write the badge last, so reject it after the active-day update.
        final write = path == 'edit'
            ? 'UPDATE OF is_completed ON subtasks'
            : 'INSERT ON badge_unlocks';
        await db.customStatement('''
        CREATE TRIGGER reject_completion BEFORE $write
        BEGIN SELECT RAISE(ABORT, 'reject completion'); END
      ''');
        await expectLater(
          save(),
          throwsA(
            predicate<Object>(
              (error) => error.toString().contains('reject completion'),
            ),
          ),
        );
        expect(await db.select(db.tasks).get(), [
          if (path != 'create') original,
        ]);
        expect(await db.select(db.subtasks).get(), [if (path != 'create') row]);
        expect(await db.select(db.xpEvents).get(), isEmpty);
        expect(await rewards.ensureProfile(), initialProfile);
        expect(await rewards.ensureStreakState(), initialStreak);
        expect(await db.select(db.badgeUnlocks).get(), isEmpty);
        expect(alarms.taskCancellations, isEmpty);
        expect(alarms.streakCancellations, 0);

        await db.customStatement('DROP TRIGGER reject_completion');
        await save();
        final saved = await db.select(db.tasks).getSingle();
        expect(saved.isCompleted, isTrue);
        expect((await db.select(db.subtasks).getSingle()).isCompleted, isTrue);
        expect((await db.select(db.xpEvents).getSingle()).amount, 15);
        expect((await rewards.ensureProfile()).xp, 15);
        expect((await rewards.ensureStreakState()).currentStreak, 1);
        expect(alarms.taskCancellations, [saved.id]);
        expect(alarms.streakCancellations, 1);
      },
    );
  }
}
