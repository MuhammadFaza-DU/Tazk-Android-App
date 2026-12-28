import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/core/utils/habit_due.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

/// Locks what reaches the Android side of the notification plugin, so a plugin
/// upgrade cannot silently drop a reminder: the service swallows every error.
void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized()
      .defaultBinaryMessenger;
  const notifications = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  const timezone = MethodChannel('flutter_timezone');
  final service = NotificationService.instance;
  late List<MethodCall> calls;
  late bool exactAllowed;

  setUp(() async {
    calls = [];
    exactAllowed = true;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(
      timezone,
      (call) async => {'identifier': 'Asia/Jakarta'},
    );
    messenger.setMockMethodCallHandler(notifications, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' => true,
        'canScheduleExactNotifications' => exactAllowed,
        _ => null,
      };
    });
    await service.initialize();
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(timezone, null);
    messenger.setMockMethodCallHandler(notifications, null);
  });

  Map<String, Object?> argumentsOf(String method) =>
      (calls.singleWhere((call) => call.method == method).arguments as Map)
          .cast<String, Object?>();

  String jakartaWallClock(DateTime time) => tz.TZDateTime.from(
        time,
        tz.getLocation('Asia/Jakarta'),
      ).toIso8601String().substring(0, 19);

  test('a task reminder replaces the old one at the device local time',
      () async {
    final now = DateTime.now();
    final due = DateTime(now.year, now.month, now.day + 1, 8, 30);

    await service.scheduleTaskReminder(
      taskId: 7,
      title: 'Kumpulkan tugas',
      body: 'Jatuh tempo',
      date: due,
      time: due,
    );

    expect(argumentsOf('cancel')['id'], 100007);
    final scheduled = argumentsOf('zonedSchedule');
    expect(scheduled['id'], 100007);
    expect(scheduled['title'], 'Kumpulkan tugas');
    expect(scheduled['body'], 'Jatuh tempo');
    expect(scheduled['timeZoneName'], 'Asia/Jakarta');
    expect(
      (scheduled['scheduledDateTime']! as String).substring(0, 19),
      jakartaWallClock(due),
    );
    expect(scheduled['matchDateTimeComponents'], isNull);
    final android = scheduled['platformSpecifics']! as Map;
    expect(android['channelId'], 'task_reminders');
    expect(android['scheduleMode'], 'exactAllowWhileIdle');
  });

  test('falls back to an inexact reminder without the exact alarm permission',
      () async {
    exactAllowed = false;

    await service.scheduleFocusSessionComplete(
      title: 'Fokus selesai',
      body: 'Istirahat dulu',
      scheduledDate: DateTime.now().add(const Duration(minutes: 25)),
    );

    final scheduled = argumentsOf('zonedSchedule');
    expect(scheduled['id'], NotificationService.focusSessionNotificationId);
    expect(
      (scheduled['platformSpecifics']! as Map)['scheduleMode'],
      'inexactAllowWhileIdle',
    );
  });

  group('habit reminders', () {
    late AppDatabase db;
    final now = DateTime.now();
    DateTime inDays(int days) => DateTime(now.year, now.month, now.day + days);

    setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<Habit> habit([HabitsCompanion change = const HabitsCompanion()]) =>
        db.into(db.habits).insertReturning(
              HabitsCompanion.insert(
                name: 'Baca buku',
                frequency: HabitFrequency.daily,
                // Never passes while the test runs, except in its last minute.
                scheduledTime: Value(DateTime(2026, 1, 1, 23, 59)),
              ).copyWith(
                frequency: change.frequency.present
                    ? change.frequency
                    : const Value(HabitFrequency.daily),
                startDate: change.startDate,
                endDate: change.endDate,
                skippedDates: change.skippedDates,
                customFrequencyType: change.customFrequencyType,
                customInterval: change.customInterval,
              ),
            );

    Future<List<({int id, String day, Object? repeats})>> schedule(
      Habit habit, {
      bool doneToday = false,
    }) async {
      calls.clear();
      await service.scheduleHabitReminder(
        title: habit.name,
        body: 'Waktunya',
        habit: habit,
        doneToday: doneToday,
      );
      return [
        for (final call in calls.where((c) => c.method == 'zonedSchedule'))
          (
            id: (call.arguments as Map)['id'] as int,
            day: ((call.arguments as Map)['scheduledDateTime'] as String)
                .substring(0, 10),
            repeats: (call.arguments as Map)['matchDateTimeComponents'],
          ),
      ];
    }

    String day(int days) => jakartaWallClock(inDays(days).add(
          const Duration(hours: 23, minutes: 59),
        )).substring(0, 10);

    test('a daily habit rings every day, even if the app stays closed',
        () async {
      final target = await habit();
      final scheduled = await schedule(target);
      expect(scheduled.map((s) => s.day), [for (var d = 0; d < 7; d++) day(d)]);
      expect(
        scheduled.map((s) => s.repeats).toSet(),
        {DateTimeComponents.dayOfWeekAndTime.index},
      );
      expect(scheduled.first.id, 200000 + target.id * 10);
    });

    test('a habit done today stays quiet until tomorrow', () async {
      final scheduled = await schedule(await habit(), doneToday: true);
      expect(scheduled.map((s) => s.day), [for (var d = 1; d < 8; d++) day(d)]);
      // Repeating would make Android ring today: it looks for the nearest
      // matching weekday.
      expect(scheduled.last.repeats, isNull);
    });

    test('skipped days and days after the end stay quiet', () async {
      final scheduled = await schedule(
        await habit(HabitsCompanion(
          skippedDates: Value(addSkippedDate(null, inDays(1))),
          endDate: Value(inDays(4)),
        )),
      );
      expect(scheduled.map((s) => s.day), [day(0), day(2), day(3)]);
      expect(scheduled.map((s) => s.repeats).toSet(), {null});
    });

    test('a long interval is still scheduled', () async {
      final scheduled = await schedule(
        await habit(const HabitsCompanion(
          frequency: Value(HabitFrequency.custom),
          customFrequencyType: Value(1),
          customInterval: Value(90),
        )),
        doneToday: true,
      );
      expect(scheduled.first.day, day(90));
    });
  });

  test('shows the streak notice right away', () async {
    await service.showStreakBrokenNotification(
      title: 'Streak terputus',
      body: 'Mulai lagi hari ini',
    );

    final shown = argumentsOf('show');
    expect(shown['id'], NotificationService.streakBrokenNotificationId);
    expect(shown['title'], 'Streak terputus');
    expect(shown['body'], 'Mulai lagi hari ini');
  });

  test('cancelling one habit leaves its neighbour reminded', () async {
    final messenger = TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger;
    const channel =
        MethodChannel('dexterous.com/flutter/local_notifications');
    final cancelled = <int>{};
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'cancel') {
        cancelled.add((call.arguments as Map)['id'] as int);
      }
      return call.method == 'initialize' ? true : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await NotificationService.instance.cancelHabitReminder(1);
    expect(
      cancelled,
      isNot(contains(NotificationService.instance.habitNotificationId(2))),
    );
  });
}
