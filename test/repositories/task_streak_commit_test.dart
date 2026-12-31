import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/backup_repository.dart';
import 'package:tazk/data/repositories/gamification_repository.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/data/repositories/task_repository.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:tazk/widgets/home_widget_service.dart';

class _Alarms extends Fake implements NotificationService {
  int streakCancellations = 0;
  int streakSchedules = 0;

  @override
  Future<void> scheduleTonightsStreakWarning({
    required String title,
    required String body,
  }) async {
    streakSchedules++;
  }

  @override
  Future<void> scheduleTaskReminder({
    required int taskId,
    required String title,
    required String body,
    required DateTime date,
    DateTime? time,
  }) async {}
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
  group('undo today', () {
    late AppDatabase db;
    late _Alarms alarms;
    late GamificationRepository rewards;
    late TaskRepository tasks;
    late HabitRepository habits;
    late int task, habit;
    late DateTime now;
    final yesterday = DateTime(2026, 12, 30);

    setUp(() async {
      now = DateTime(2026, 12, 31, 12);
      db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      alarms = _Alarms();
      final settings = SettingsRepository(db);
      final widgets = _Widgets();
      rewards = GamificationRepository(
        db,
        alarms,
        settings,
        widgets,
        now: () => now,
      );
      tasks = TaskRepository(db, rewards, alarms, settings, widgets);
      habits = HabitRepository(
        db,
        rewards,
        alarms,
        settings,
        widgets,
        clock: () => now,
      );
      task = await tasks.createTask(
        title: 'Overdue',
        date: yesterday,
        priority: TaskPriority.high,
      );
      habit = await db
          .into(db.habits)
          .insert(
            HabitsCompanion.insert(
              name: 'Read',
              frequency: HabitFrequency.daily,
            ),
          );
      await db
          .into(db.streakState)
          .insert(
            StreakStateCompanion(
              currentStreak: const Value(5),
              longestStreak: const Value(5),
              freezeCount: const Value(1),
              freezeProgressDays: const Value(2),
              lastActiveDate: Value(yesterday),
            ),
          );
    });

    for (final path in ['task', 'habit', 'task first', 'habit first']) {
      test(
        '$path: only the final undo restores yesterday and the alarm',
        () async {
          if (path != 'habit') await tasks.completeTask(task);
          if (path != 'task') await habits.completeHabitToday(habit);
          if (path == 'task first') await tasks.uncompleteTask(task);
          if (path == 'habit first') await habits.uncompleteHabitToday(habit);
          final active = await rewards.ensureStreakState();
          expect(active.currentStreak, 6);
          expect(active.freezeCount, 2);
          expect(alarms.streakSchedules, 0);
          if (path == 'habit' || path == 'task first') {
            await habits.uncompleteHabitToday(habit);
          } else {
            await tasks.uncompleteTask(task);
          }
          final reverted = await rewards.ensureStreakState();
          expect(reverted.currentStreak, 5);
          expect(reverted.lastActiveDate, yesterday);
          expect(reverted.freezeCount, 1);
          expect(reverted.freezeProgressDays, 2);
          expect(reverted.longestStreak, 6);
          expect(await db.select(db.badgeUnlocks).get(), isNotEmpty);
          expect(alarms.streakSchedules, 1);
          expect((await rewards.ensureProfile()).xp, 0);
          expect(await rewards.activeDays(), isEmpty);
          await tasks.completeTask(task);
          expect(await rewards.ensureStreakState(), active);
        },
      );
    }

    test('a priority change cannot leave a phantom completion', () async {
      await tasks.completeTask(task);
      final saved = await db.select(db.tasks).getSingle();
      await tasks.updateTask(saved.copyWith(priority: TaskPriority.low));
      await tasks.uncompleteTask(task);
      expect(await rewards.activeDays(), isEmpty);
      expect(await rewards.repairStreakFromHistory(), isFalse);
      expect((await rewards.ensureStreakState()).currentStreak, 5);
    });

    test(
      'a new streak returns to zero without losing its first badge',
      () async {
        await db.delete(db.streakState).go();
        await tasks.completeTask(task);
        await tasks.uncompleteTask(task);
        final state = await rewards.ensureStreakState();
        expect(state.currentStreak, 0);
        expect(state.lastActiveDate, isNull);
        expect(state.longestStreak, 1);
        expect(await db.select(db.badgeUnlocks).get(), hasLength(1));
      },
    );

    test(
      'a legacy task with unknown completion time cannot undo a habit',
      () async {
        await db
            .update(db.tasks)
            .write(const TasksCompanion(isCompleted: Value(true)));
        await habits.completeHabitToday(habit);
        await tasks.uncompleteTask(task);
        expect(await rewards.activeDays(), [DateTime(2026, 12, 31)]);
        expect((await rewards.ensureStreakState()).currentStreak, 6);
        await habits.uncompleteHabitToday(habit);
        expect((await rewards.ensureStreakState()).currentStreak, 5);
      },
    );

    test(
      'deleting and restoring today’s last task reverses the same day',
      () async {
        await tasks.completeTask(task);
        final deleted = await tasks.deleteTask(task);
        expect((await rewards.ensureStreakState()).currentStreak, 5);
        await tasks.restoreTask(deleted!);
        expect((await rewards.ensureStreakState()).currentStreak, 6);
        expect((await rewards.ensureStreakState()).freezeCount, 2);
        expect(await rewards.activeDays(), [DateTime(2026, 12, 31)]);
      },
    );

    test('backdated habits do not keep today active', () async {
      await habits.completeHabitOnDate(habit, yesterday);
      await tasks.completeTask(task);
      await tasks.uncompleteTask(task);
      expect((await rewards.ensureStreakState()).currentStreak, 5);
      expect(await rewards.activeDays(), isEmpty);
    });

    test(
      'a habit checked before the upgrade is reversible on the same day',
      () async {
        await habits.completeHabitToday(habit);
        await db
            .update(db.xpEvents)
            .write(const XpEventsCompanion(completionDelta: Value(null)));
        await tasks.completeTask(task);
        await habits.uncompleteHabitToday(habit);
        expect((await rewards.ensureStreakState()).currentStreak, 6);
        await tasks.uncompleteTask(task);
        expect((await rewards.ensureStreakState()).currentStreak, 5);
        expect(await rewards.activeDays(), isEmpty);
      },
    );

    test(
      'undo after a protected gap does not refund the spent freeze',
      () async {
        await db
            .update(db.appSettings)
            .write(
              const AppSettingsCompanion(
                notifyFreezeUsed: Value(false),
                notifyStreakWarning: Value(false),
              ),
            );
        now = DateTime(2027, 1, 1, 10);
        await rewards.evaluateMissedDay();
        final before = await rewards.ensureStreakState();
        expect(before.freezeCount, 0);
        await habits.completeHabitToday(habit);
        await habits.uncompleteHabitToday(habit);
        expect(
          await rewards.ensureStreakState(),
          before.copyWith(longestStreak: 6),
        );
        expect(alarms.streakSchedules, 0);
      },
    );

    test(
      'undo after restoring a backup keeps a second completion active',
      () async {
        await tasks.completeTask(task);
        await habits.completeHabitToday(habit);
        final repo = BackupRepository(db);
        await repo.importBackupJson(await repo.exportBackupJson());
        await tasks.uncompleteTask(task);
        expect((await rewards.ensureStreakState()).currentStreak, 6);
        await habits.uncompleteHabitToday(habit);
        expect((await rewards.ensureStreakState()).currentStreak, 5);
        expect(await rewards.watchActiveDays().first, isEmpty);
      },
    );

    test('yesterday’s refund cannot hide a smaller completion today', () async {
      await tasks.completeTask(task);
      now = DateTime(2027, 1, 1, 8);
      final low = await tasks.createTask(
        title: 'New',
        date: now,
        priority: TaskPriority.low,
      );
      await tasks.completeTask(low);
      await tasks.uncompleteTask(task);
      expect((await rewards.ensureStreakState()).currentStreak, 7);
      expect(await rewards.activeDays(), [
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
      ]);
      await tasks.uncompleteTask(low);
      expect((await rewards.ensureStreakState()).currentStreak, 6);
      expect(await rewards.activeDays(), [DateTime(2026, 12, 31)]);
    });

    test('two simultaneous habit undos refund only once', () async {
      await habits.completeHabitToday(habit);
      await Future.wait([
        habits.uncompleteHabitToday(habit),
        habits.uncompleteHabitToday(habit),
      ]);
      expect((await db.select(db.xpEvents).get()).map((e) => e.amount), [
        15,
        -15,
      ]);
      expect(alarms.streakSchedules, 1);
    });

    test(
      'a failed streak write rolls back the refund and keeps the alarm off',
      () async {
        await tasks.completeTask(task);
        await db.customStatement('''
        CREATE TRIGGER reject_undo BEFORE UPDATE ON streak_state
        BEGIN SELECT RAISE(ABORT, 'reject undo'); END
      ''');
        await expectLater(
          tasks.uncompleteTask(task),
          throwsA(
            predicate<Object>((e) => e.toString().contains('reject undo')),
          ),
        );
        expect((await db.select(db.tasks).getSingle()).isCompleted, isTrue);
        expect((await rewards.ensureProfile()).xp, 15);
        expect(alarms.streakSchedules, 0);
      },
    );
  });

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
        expect(saved.completedAt, isNotNull);
        final check = await db.select(db.subtasks).getSingle();
        if (path == 'edit') {
          await tasks.updateTaskWithChecklist(
            saved,
            original: saved,
            before: [check],
            draft: [check.copyWith(isCompleted: false)],
          );
        } else if (path == 'subtask') {
          await tasks.toggleSubtask(check.id, false);
        } else {
          await tasks.uncompleteTask(saved.id);
        }
        expect((await db.select(db.tasks).getSingle()).completedAt, isNull);
        expect((await rewards.ensureStreakState()).currentStreak, 0);
        expect(alarms.streakSchedules, 1);
      },
    );
  }
}
