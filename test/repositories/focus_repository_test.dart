import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/focus_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/repository_providers.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const widgets = MethodChannel('home_widget');
  late AppDatabase db;
  late ProviderContainer container;
  late FocusRepository focus;
  late int habitId;

  setUp(() async {
    messenger.setMockMethodCallHandler(widgets, (_) async => null);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    focus = container.read(focusRepositoryProvider);
    habitId = await db
        .into(db.habits)
        .insert(
          HabitsCompanion.insert(
            name: 'Baca',
            frequency: HabitFrequency.daily,
            hasProgress: const Value(true),
            targetMinutes: const Value(30),
            createdAt: Value(DateTime(2026, 12)),
          ),
        );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    messenger.setMockMethodCallHandler(widgets, null);
  });

  Future<Habit> habitOf(AppDatabase db) => db.select(db.habits).getSingle();
  ActiveFocus session(int minutes, {Habit? habit, DateTime? endsAt}) =>
      ActiveFocus(
        minutes: minutes,
        left: Duration(minutes: minutes),
        endsAt: endsAt,
        habit: habit,
      );

  test('a stored session comes back as it was', () async {
    final end = DateTime(2026, 12, 28, 9, 25);
    await focus.save(session(25, habit: await habitOf(db), endsAt: end));
    final back = (await focus.load())!;
    expect((back.minutes, back.endsAt, back.habit!.id), (25, end, habitId));
    await focus.save(null);
    expect(await focus.load(), isNull);
  });

  test('an unreadable one is dropped', () async {
    await SettingsRepository(db).ensureSettings();
    await db
        .update(db.appSettings)
        .write(const AppSettingsCompanion(focusSession: Value('{oops')));
    expect(await focus.load(), isNull);
    expect((await db.select(db.appSettings).getSingle()).focusSession, isNull);
  });

  test('a habit is done once its minutes add up to the target', () async {
    final habit = await habitOf(db);
    // Only a habit done today earns XP.
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day, 8, 50);
    await focus.save(session(20, habit: habit, endsAt: end));

    expect(await focus.finish(session(20, habit: habit), end), (
      minutes: 20,
      habitName: 'Baca',
      minutesLeft: 10,
    ));
    var log = await db.select(db.habitLogs).getSingle();
    expect((log.progressMinutes, log.isCompleted), (20, false));
    expect(await focus.load(), isNull);

    final last = await focus.finish(session(10, habit: habit), end);
    expect(last.minutesLeft, 0);
    log = await db.select(db.habitLogs).getSingle();
    expect((log.progressMinutes, log.isCompleted), (30, true));
    expect((await db.select(db.userProfile).getSingle()).xp, 15);

    final stored = await db.select(db.focusSessions).get();
    expect(stored.map((s) => (s.minutes, s.habitId)), [
      (20, habitId),
      (10, habitId),
    ]);
    expect(stored.first.startedAt, end.subtract(const Duration(minutes: 20)));
  });

  test(
    'concurrent completions and a retry award the habit only once',
    () async {
      await SettingsRepository(db).ensureSettings();
      final habit = await habitOf(db);
      final now = DateTime.now();
      final habits = container.read(habitRepositoryProvider);
      final awards = await Future.wait([
        habits.completeHabitOnDateWithXp(habit.id, now),
        habits.completeHabitOnDateWithXp(habit.id, now),
      ]);
      expect(awards, unorderedEquals([15, 0]));
      final retry = await focus.finishWithXp(session(30, habit: habit), now);
      expect(retry.habitXp, 0);
      expect((await db.select(db.habitLogs).getSingle()).isCompleted, isTrue);
      expect((await db.select(db.xpEvents).getSingle()).amount, 15);
      expect((await db.select(db.userProfile).getSingle()).xp, 15);
    },
  );

  for (final table in ['habit_logs', 'xp_events']) {
    test('failed $table insert keeps the session retryable', () async {
      final end = DateTime.now();
      final active = session(30, habit: await habitOf(db), endsAt: end);
      await focus.save(active);
      await db.customStatement('''
        CREATE TRIGGER reject_write BEFORE INSERT ON $table
        BEGIN SELECT RAISE(ABORT, 'write denied'); END
      ''');
      await expectLater(
        focus.finishWithXp(active, end),
        throwsA(predicate((e) => e.toString().contains('write denied'))),
      );
      expect(await db.select(db.focusSessions).get(), isEmpty);
      expect(await db.select(db.habitLogs).get(), isEmpty);
      expect(await db.select(db.xpEvents).get(), isEmpty);
      final pending = (await focus.load())!;
      expect(pending.habit?.id, habitId);
      await db.customStatement('DROP TRIGGER reject_write');
      final result = await focus.finishWithXp(pending, pending.endsAt!);
      expect(result.habitXp, 15);
      expect(await focus.load(), isNull);
      expect((await db.select(db.focusSessions).getSingle()).minutes, 30);
      final log = await db.select(db.habitLogs).getSingle();
      expect((log.progressMinutes, log.isCompleted), (30, true));
      expect((await db.select(db.xpEvents).getSingle()).amount, 15);
    });
  }

  test('one that ended yesterday counts for yesterday', () async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final receipt = await focus.finishWithXp(
      session(30, habit: await habitOf(db)),
      yesterday,
    );
    expect(receipt.habitXp, 0);
    expect(await db.select(db.xpEvents).get(), isEmpty);
    final log = await db.select(db.habitLogs).getSingle();
    expect(log.date, DateTime(yesterday.year, yesterday.month, yesterday.day));
    expect(log.isCompleted, isTrue);
  });

  test('the minutes survive the habit being gone', () async {
    final habit = await habitOf(db);
    await db.delete(db.habits).go();
    final finished = await focus.finish(
      session(25, habit: habit),
      DateTime(2026, 12, 28, 9),
    );
    expect(finished.habitName, isNull);
    final stored = await db.select(db.focusSessions).getSingle();
    expect((stored.minutes, stored.habitId), (25, null));
  });

  test('a habit deleted while the session ran is left alone', () async {
    final habit = await habitOf(db);
    await container.read(habitRepositoryProvider).deactivateHabit(habitId);
    final finished = await focus.finish(
      session(30, habit: habit),
      DateTime.now(),
    );
    expect(finished.habitName, isNull);
    expect(await db.select(db.habitLogs).get(), isEmpty);
    expect((await db.select(db.focusSessions).getSingle()).minutes, 30);
  });

  test('changed focus lengths are read back, and nonsense is ignored', () {
    AppSetting? settings(String? presets) => AppSetting(
      id: 1,
      themeMode: AppThemeMode.light,
      language: AppLanguage.indonesian,
      notifyTasks: true,
      notifyHabits: true,
      notifyStreakWarning: true,
      notifyFreezeUsed: true,
      notifyFocusSession: true,
      checkUpdates: true,
      focusPresets: presets,
    );
    expect(focusPresetsOf(null), defaultFocusPresets);
    expect(focusPresetsOf(settings('10,25,50,90')), [10, 25, 50, 90]);
    expect(focusPresetsOf(settings('10,x,50,90')), defaultFocusPresets);
    expect(focusPresetsOf(settings('0,25,50,90')), defaultFocusPresets);
  });
}
