import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

/// Daily habits never consult the repository.
class _UnusedHabitRepository extends Fake implements HabitRepository {}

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

  test('a daily habit reminder repeats at the same time', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final habit = await db.into(db.habits).insertReturning(
          HabitsCompanion.insert(
            name: 'Baca buku',
            frequency: HabitFrequency.daily,
            scheduledTime: Value(DateTime(2026, 1, 1, 6)),
          ),
        );

    await service.scheduleHabitReminder(
      habitId: habit.id,
      title: habit.name,
      body: 'Waktunya',
      scheduledTime: habit.scheduledTime,
      habitRepository: _UnusedHabitRepository(),
      habit: habit,
    );

    final scheduled = argumentsOf('zonedSchedule');
    expect(scheduled['id'], 200000 + habit.id);
    expect(
      scheduled['matchDateTimeComponents'],
      DateTimeComponents.time.index,
    );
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
}
