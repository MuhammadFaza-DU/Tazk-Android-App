import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/widgets/home_widget_service.dart';
import 'package:tazk/widgets/widget_day.dart';
import 'package:tazk/widgets/widget_push_gate.dart';

/// Reports only the tasks/habits providers as mounted; streak and calendar are
/// not under test here.
class _TasksHabitsGate extends WidgetPushGate {
  @override
  Future<Set<String>> mountedProviders() async => {
    'tasksHabits',
    'tasksOnly',
    'habitsOnly',
  };
}

/// Mounts just the calendar widget, for the calendar push.
class _CalendarGate extends WidgetPushGate {
  @override
  Future<Set<String>> mountedProviders() async => {'calendar'};
}

/// Mounts every widget.
class _AllGate extends WidgetPushGate {
  @override
  Future<Set<String>> mountedProviders() async =>
      WidgetPushGate.allProviderNames;
}

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('home_widget');
  late AppDatabase db;
  late SettingsRepository settings;
  late Map<String, Object?> saved;
  late List<Object?> updated;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    settings = SettingsRepository(db);
    saved = {};
    updated = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'saveWidgetData') {
            final args = (call.arguments as Map).cast<String, Object?>();
            saved[args['id'] as String] = args['data'];
          }
          if (call.method == 'updateWidget') {
            updated.add((call.arguments as Map)['qualifiedAndroidName']);
          }
          return true;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
  });

  tearDown(() async => db.close());

  test(
    'a failed launcher write is reported after restore and can be retried',
    () async {
      var fail = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (fail) throw PlatformException(code: 'unavailable');
            return true;
          });
      final service = HomeWidgetService(db, settings, gate: _TasksHabitsGate());
      await expectLater(service.refreshAll(), completes);
      await expectLater(service.refreshAfterRestore(), throwsStateError);
      fail = false;
      await expectLater(service.refreshAfterRestore(), completes);
    },
  );

  for (final method in ['saveWidgetData', 'updateWidget']) {
    test(
      'restore reports $method returning false and retries the launcher',
      () async {
        var rejected = true;
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(channel, (call) async {
          if (call.method == method && rejected) return false;
          return true;
        });
        final service = HomeWidgetService(
          db,
          settings,
          gate: _TasksHabitsGate(),
        );
        await expectLater(service.refreshAfterRestore(), throwsStateError);
        rejected = false;
        await expectLater(service.refreshAfterRestore(), completes);
      },
    );
  }

  Future<int> addTask(
    String title, {
    DateTime? on,
    int? hour,
    TaskPriority priority = TaskPriority.medium,
    bool done = false,
  }) => db
      .into(db.tasks)
      .insert(
        TasksCompanion.insert(
          title: title,
          date: on ?? _today(),
          time: Value(hour == null ? null : DateTime(2026, 1, 1, hour)),
          priority: priority,
          isCompleted: Value(done),
        ),
      );

  Future<int> addHabit(String name, {int? hour, bool done = false}) async {
    final id = await db
        .into(db.habits)
        .insert(
          HabitsCompanion.insert(
            name: name,
            frequency: HabitFrequency.daily,
            startDate: Value(DateTime(2020)),
            scheduledTime: Value(
              hour == null ? null : DateTime(2026, 1, 1, hour),
            ),
          ),
        );
    if (done) {
      await db
          .into(db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              habitId: id,
              date: _today(),
              isCompleted: const Value(true),
            ),
          );
    }
    return id;
  }

  Map<String, dynamic> list(String name) =>
      jsonDecode(saved['tazk_list_$name']! as String) as Map<String, dynamic>;
  List<dynamic> column(String name, String field) => [
    for (final row in list(name)['rows'] as List) (row as Map)[field],
  ];

  test('updates providers by full class name so Tazk Dev finds them', () async {
    final service = HomeWidgetService(db, settings, gate: _AllGate());
    await service.refreshAll();

    expect(
      updated,
      unorderedEquals([
        'com.tazk.tazk.TazkTasksHabitsWidgetProvider',
        'com.tazk.tazk.TazkTasksOnlyWidgetProvider',
        'com.tazk.tazk.TazkHabitsOnlyWidgetProvider',
        'com.tazk.tazk.TazkStreakWidgetProvider',
        'com.tazk.tazk.TazkCalendarTasksHabitsWidgetProvider',
        'com.tazk.tazk.TazkMoneyWidgetProvider',
      ]),
    );
  });

  test('titles, buttons, and check labels follow the app language', () async {
    final service = HomeWidgetService(db, settings, gate: _AllGate());
    Map<String, Object?> chrome() => {
      for (final key in [
        'today_title',
        'tasks_title',
        'habits_title',
        'mark_done',
        'mark_undone',
      ])
        key: saved['tazk_widget_$key'],
    };

    await settings.updateLanguage(AppLanguage.english);
    await service.refreshAll();
    expect(chrome(), {
      'today_title': 'Today',
      'tasks_title': "Today's Tasks",
      'habits_title': "Today's Habits",
      'mark_done': 'Mark done',
      'mark_undone': 'Mark not done',
    });

    await settings.updateLanguage(AppLanguage.indonesian);
    await service.refreshAll();
    expect(chrome(), {
      'today_title': 'Hari Ini',
      'tasks_title': 'Tugas Hari Ini',
      'habits_title': 'Habits Hari Ini',
      'mark_done': 'Tandai selesai',
      'mark_undone': 'Tandai belum selesai',
    });
  });

  test('today lists what is open: tasks first, then habits', () async {
    final task = await addTask('Laporan', hour: 9);
    await addTask('Sudah', done: true);
    final habit = await addHabit('Baca');
    await addHabit('Minum air', done: true);
    await HomeWidgetService(
      db,
      settings,
      gate: _TasksHabitsGate(),
    ).refreshAll();

    expect(column('today', 'title'), ['Laporan', 'Baca']);
    expect(column('today', 'kind'), ['task', 'habit']);
    expect(column('today', 'id'), [task, habit]);
    expect(list('today')['left'], '2 lagi');
    expect(column('tasks', 'title'), ['Laporan']);
    expect(column('habits', 'title'), ['Baca']);
    expect(list('habits')['left'], '1 lagi');
  });

  test('rows follow the order of the app', () async {
    await addTask('penting tanpa jam', priority: TaskPriority.high);
    await addTask('penting malam', priority: TaskPriority.high, hour: 20);
    await addTask('penting pagi', priority: TaskPriority.high, hour: 7);
    await addTask('ringan pagi', priority: TaskPriority.low, hour: 5);
    await addHabit('kapan saja');
    await addHabit('sore', hour: 16);
    await HomeWidgetService(
      db,
      settings,
      gate: _TasksHabitsGate(),
    ).refreshAll();
    expect(column('today', 'title'), [
      'penting pagi',
      'penting malam',
      'penting tanpa jam',
      'ringan pagi',
      'sore',
      'kapan saja',
    ]);
  });

  test('times are written as in the app', () async {
    await addTask('x', hour: 19);
    final service = HomeWidgetService(db, settings, gate: _TasksHabitsGate());
    await service.refreshAll();
    expect(column('tasks', 'time'), ['19.00']);
    expect(column('tasks', 'time12'), [null]);

    await settings.updateLanguage(AppLanguage.english);
    await service.refreshAll();
    expect(column('tasks', 'time'), ['19:00']);
    expect(column('tasks', 'time12').single, matches(r'^7:00\sPM$'));
  });

  test('a list without rows says why', () async {
    final service = HomeWidgetService(db, settings, gate: _TasksHabitsGate());
    await service.refreshAll();
    expect(list('today')['left'], '');
    expect(list('today')['empty'], 'Tidak ada rencana');
    expect(list('tasks')['empty'], 'Belum ada tugas');
    expect(list('habits')['empty'], 'Belum ada habit');

    await addTask('x', done: true);
    await addHabit('y', done: true);
    await service.refreshAll();
    for (final name in ['today', 'tasks', 'habits']) {
      expect(list(name)['rows'], isEmpty);
      expect(list(name)['empty'], 'Semua beres', reason: name);
    }
  });

  test('the calendar shows the week around the chosen day', () async {
    final service = HomeWidgetService(db, settings, gate: _CalendarGate());
    await addTask('Rabu', on: DateTime(2026, 11, 4));
    await addTask('Jumat', on: DateTime(2026, 11, 6), done: true);
    await service.showCalendarDay(DateTime(2026, 11, 4));

    final days = (list('calendar')['days'] as List)
        .cast<Map<String, dynamic>>();
    expect(
      [for (final day in days) day['day']],
      [for (var i = 2; i <= 8; i++) '2026110$i'],
    );
    expect(days.first['weekday'], 'Sen');
    expect(days.last['weekday'], 'Min');
    expect(list('calendar')['day'], '20261104');
    expect(days[2]['title'], 'Rabu, 4 Nov');
    // The dot is for what is left, so a finished day has none.
    expect(
      [for (final day in days) day['left']],
      [false, false, true, false, false, false, false],
    );
    expect(days[2]['label'], 'Rabu, 4 Nov, masih ada yang belum selesai');
    expect(column('calendar', 'title'), ['Rabu']);
  });

  test('habits of a day still to come cannot be ticked', () async {
    await addHabit('Baca');
    final service = HomeWidgetService(db, settings, gate: _CalendarGate());
    final today = _today();
    await service.showCalendarDay(today);
    expect(column('calendar', 'locked'), [null]);
    await service.showCalendarDay(
      DateTime(today.year, today.month, today.day + 1),
    );
    expect(column('calendar', 'locked'), [true]);
  });

  test('the app brings the calendar to today, a tap leaves it alone', () async {
    final today = int.parse(widgetDayKey(_today()));
    final service = HomeWidgetService(db, settings, gate: _CalendarGate());
    await service.refreshAll();
    expect(list('calendar')['day'], '$today');
    service.calendarDay = DateTime(2026, 11, 4);
    await service.refreshAll();
    expect(list('calendar')['day'], '20261104');
  });

  test('one active day is singular in the English launcher', () async {
    await settings.updateLanguage(AppLanguage.english);
    await db
        .into(db.streakState)
        .insert(StreakStateCompanion.insert(currentStreak: const Value(1)));
    await HomeWidgetService(db, settings, gate: _AllGate()).refreshAll();
    expect(saved['tazk_streak_days_text'], '1 day');
  });

  test(
    'one widget receives at most a hundred rows and explains the limit',
    () async {
      for (var i = 0; i < 101; i++) {
        await addTask('Task $i');
      }
      await HomeWidgetService(
        db,
        settings,
        gate: _TasksHabitsGate(),
      ).refreshAll();
      expect(list('tasks')['rows'], hasLength(100));
      expect(list('tasks')['left'], '100/101 · Buka Tazk');
      await settings.updateLanguage(AppLanguage.english);
      await HomeWidgetService(
        db,
        settings,
        gate: _TasksHabitsGate(),
      ).refreshAll();
      expect(list('today')['left'], '100/101 · Open Tazk');
    },
  );
}
