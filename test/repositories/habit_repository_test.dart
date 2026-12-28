import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/gamification_repository.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:tazk/widgets/home_widget_service.dart';

void main() {
  late AppDatabase db;
  late HabitRepository habits;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final notifications = NotificationService.instance;
    final settings = SettingsRepository(db);
    final widgets = HomeWidgetService(db, settings);
    final gamification =
        GamificationRepository(db, notifications, settings, widgets);
    habits = HabitRepository(db, gamification, notifications, settings, widgets);
  });

  tearDown(() async {
    await db.close();
  });

  test('createHabit stores active habit metadata', () async {
    final time = DateTime(2026, 7, 11, 6, 30);

    final id = await habits.createHabit(
      name: 'Olahraga pagi',
      frequency: HabitFrequency.daily,
      scheduledTime: time,
      hasProgress: true,
      targetMinutes: 30,
    );

    final habit =
        await (db.select(db.habits)..where((row) => row.id.equals(id)))
            .getSingle();

    expect(habit.name, 'Olahraga pagi');
    expect(habit.frequency, HabitFrequency.daily);
    expect(habit.scheduledTime, time);
    expect(habit.hasProgress, isTrue);
    expect(habit.targetMinutes, 30);
    expect(habit.isActive, isTrue);
  });

  test('logProgress creates and increments today progress', () async {
    final habitId = await habits.createHabit(
      name: 'Baca buku',
      frequency: HabitFrequency.daily,
      hasProgress: true,
      targetMinutes: 45,
    );

    await habits.logProgress(habitId, 15);
    await habits.logProgress(habitId, 20);

    final logs = await (db.select(db.habitLogs)
          ..where((row) => row.habitId.equals(habitId)))
        .get();

    expect(logs, hasLength(1));
    expect(logs.single.progressMinutes, 35);
    expect(logs.single.isCompleted, isFalse);
  });

  test('completeHabitToday marks today complete only once', () async {
    final habitId = await habits.createHabit(
      name: 'Meditasi',
      frequency: HabitFrequency.daily,
    );

    await habits.completeHabitToday(habitId);
    await habits.completeHabitToday(habitId);

    final logs = await (db.select(db.habitLogs)
          ..where((row) => row.habitId.equals(habitId)))
        .get();
    final profile = await db.select(db.userProfile).getSingle();

    expect(logs, hasLength(1));
    expect(logs.single.isCompleted, isTrue);
    expect(profile.xp, 15);
  });

  test('deactivateHabit keeps history and marks habit inactive', () async {
    final habitId = await habits.createHabit(
      name: 'Minum air',
      frequency: HabitFrequency.daily,
    );
    await habits.completeHabitToday(habitId);

    await habits.deactivateHabit(habitId);

    final habit =
        await (db.select(db.habits)..where((row) => row.id.equals(habitId)))
            .getSingle();
    final logs = await (db.select(db.habitLogs)
          ..where((row) => row.habitId.equals(habitId)))
        .get();

    expect(habit.isActive, isFalse);
    expect(logs, hasLength(1));
    expect(logs.single.isCompleted, isTrue);
  });

  Future<Habit> habit(int id) =>
      (db.select(db.habits)..where((row) => row.id.equals(id))).getSingle();
  final now = DateTime.now();
  DateTime inDays(int days) => DateTime(now.year, now.month, now.day + days);

  test('removing one day leaves the days around it', () async {
    final id = await habits.createHabit(
      name: 'x',
      frequency: HabitFrequency.daily,
    );
    await habits.skipHabitOn(id, inDays(14));
    final changed = await habit(id);
    expect(habits.isDueOnDate(changed, inDays(13)), isTrue);
    expect(habits.isDueOnDate(changed, inDays(14)), isFalse);
    expect(habits.isDueOnDate(changed, inDays(15)), isTrue);
  });

  test('removing from a day on keeps what came before', () async {
    final id = await habits.createHabit(
      name: 'x',
      frequency: HabitFrequency.daily,
    );
    final before = await habit(id);
    await habits.endHabitFrom(id, inDays(14));
    final changed = await habit(id);
    expect(changed.isActive, isTrue);
    expect(habits.isDueOnDate(changed, inDays(13)), isTrue);
    expect(habits.isDueOnDate(changed, inDays(14)), isFalse);
    await habits.restoreHabit(before);
    expect(await habit(id), before);
  });

  test('removing from its first day on retires the habit', () async {
    final id = await habits.createHabit(
      name: 'x',
      frequency: HabitFrequency.daily,
      startDate: inDays(3),
    );
    await habits.endHabitFrom(id, inDays(3));
    expect((await habit(id)).isActive, isFalse);
  });

  test('a new schedule starts today and leaves the past alone', () async {
    final id = await db.into(db.habits).insert(HabitsCompanion.insert(
          name: 'x',
          frequency: HabitFrequency.daily,
          createdAt: Value(inDays(-10)),
        ));
    await habits.updateHabit(
      (await habit(id)).copyWith(frequency: HabitFrequency.weekly),
    );
    final changed = await habit(id);
    expect(habits.isDueOnDate(changed, inDays(-3)), isTrue);
    expect(habits.isDueOnDate(changed, inDays(0)), isTrue);
    expect(habits.isDueOnDate(changed, inDays(3)), isFalse);
    expect(habits.isDueOnDate(changed, inDays(7)), isTrue);
  });

  test('renaming a habit does not touch its schedule', () async {
    final id = await db.into(db.habits).insert(HabitsCompanion.insert(
          name: 'x',
          frequency: HabitFrequency.weekly,
          createdAt: Value(inDays(-10)),
        ));
    await habits.updateHabit((await habit(id)).copyWith(name: 'y'));
    final changed = await habit(id);
    expect(changed.pastSchedules, isNull);
    expect(changed.startDate, isNull);
  });

  test('a habit cannot be ticked for a day that has not come', () async {
    final id = await habits.createHabit(
      name: 'x',
      frequency: HabitFrequency.daily,
    );
    final next = DateTime.now().add(const Duration(days: 3));
    await habits.completeHabitOnDate(id, next);
    expect(await db.select(db.habitLogs).get(), isEmpty);
  });
}
