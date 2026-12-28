import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/habits/habit_detail_screen.dart';
import 'package:tazk/features/pomodoro/pomodoro_controller.dart';
import 'package:tazk/features/pomodoro/pomodoro_screen.dart';

import '../../support/app_harness.dart';

const _action = Key('pomodoro_primary_action');

Future<Habit> _habit(AppDatabase db, {int progress = 0}) async {
  final id = await db
      .into(db.habits)
      .insert(
        HabitsCompanion.insert(
          name: 'Baca buku',
          frequency: HabitFrequency.daily,
          hasProgress: const Value(true),
          targetMinutes: const Value(30),
          createdAt: Value(DateTime(2026, 12)),
        ),
      );
  await db
      .into(db.habitLogs)
      .insert(
        HabitLogsCompanion.insert(
          habitId: id,
          date: testToday,
          progressMinutes: Value(progress),
        ),
      );
  return (db.select(db.habits)..where((h) => h.id.equals(id))).getSingle();
}

/// A session that ended half an hour before the app was opened again.
Future<void> _storeEnded(AppDatabase db) => db
    .into(db.appSettings)
    .insert(
      AppSettingsCompanion.insert(
        focusSession: Value(
          '{"minutes":25,"left":1500,"endsAt":'
          '${DateTime(2026, 12, 28, 8, 30).millisecondsSinceEpoch},'
          '"habitId":null}',
        ),
      ),
    );

PomodoroController _controllerOf(WidgetTester tester, Type screen) =>
    ProviderScope.containerOf(
      tester.element(find.byType(screen)),
    ).read(pomodoroControllerProvider);

void main() {
  testWidgets('a habit brings its remaining minutes along', (tester) async {
    late Habit habit;
    final app = await AppHarness.pump(
      tester,
      Builder(builder: (_) => HabitDetailScreen(habit: habit)),
      seed: (db) async => habit = await _habit(db, progress: 10),
    );
    await app.tap(find.byKey(habitDetailStartFocusKey));
    final controller = _controllerOf(tester, PomodoroScreen);
    expect(controller.selectedHabit!.id, habit.id);
    expect(controller.durationMinutes, 20);
    expect(find.text('10/30 menit'), findsWidgets);
    await app.close();
  });

  testWidgets('a session that ended while the app was closed is recorded and '
      'announced', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const AppShell(),
      seed: _storeEnded,
    );
    expect(find.text('25 menit fokus tercatat.'), findsOneWidget);
    expect(await app.db.select(app.db.focusSessions).get(), hasLength(1));
    await app.close();
  });

  testWidgets('stopping by accident can be undone', (tester) async {
    final app = await AppHarness.pump(tester, const PomodoroScreen());
    await app.tap(find.byKey(_action));
    expect(find.text('Pause'), findsOneWidget);
    await app.tap(find.byKey(const Key('pomodoro_stop_button')));
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.byKey(const Key('pomodoro_stop_button')), findsNothing);
    await app.tap(find.text('Urungkan'));
    expect(
      _controllerOf(tester, PomodoroScreen).status,
      PomodoroSessionStatus.running,
    );
    await app.close();
  });

  testWidgets('without habits to choose, it says why', (tester) async {
    final app = await AppHarness.pump(tester, const PomodoroScreen());
    await app.tap(find.byKey(const Key('pomodoro_mode_habit')));
    expect(
      find.text('Tidak ada habit bertarget menit yang tersisa hari ini.'),
      findsOneWidget,
    );
    await app.close();
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 740), 2.0),
    (const Size(844, 390), 1.3),
  ]) {
    testWidgets('holds up at $size with text at $scale', (tester) async {
      late Habit habit;
      final app = await AppHarness.pump(
        tester,
        Builder(builder: (_) => PomodoroScreen(habit: habit)),
        size: size,
        textScale: scale,
        seed: (db) async {
          habit = await _habit(db);
          await db
              .update(db.habits)
              .write(HabitsCompanion(name: Value('Meditasi pagi ' * 9)));
        },
      );
      await app.tap(find.byKey(_action));
      await app.tap(find.byKey(_action));
      expect(tester.takeException(), isNull);
      await app.close();
    });
  }
}
