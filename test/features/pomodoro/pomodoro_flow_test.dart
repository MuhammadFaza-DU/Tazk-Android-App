import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/focus_repository.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/home_widget_provider.dart';
import 'package:tazk/providers/notification_provider.dart';
import 'package:tazk/providers/repository_providers.dart';
import 'package:tazk/features/habits/habit_detail_screen.dart';
import 'package:tazk/features/pomodoro/pomodoro_controller.dart';
import 'package:tazk/features/pomodoro/pomodoro_screen.dart';

import '../../support/app_harness.dart';

const _action = Key('pomodoro_primary_action');

// Exercise the same completion write as a widget that wins the XP award.
class _WidgetFirst extends HabitRepository {
  _WidgetFirst(Ref ref)
    : super(
        ref.read(appDatabaseProvider),
        ref.read(gamificationRepositoryProvider),
        ref.read(notificationServiceProvider),
        ref.read(settingsRepositoryProvider),
        ref.read(homeWidgetServiceProvider),
        clock: () => testNow,
      );

  @override
  Future<int> addMinutesInTransaction(
    int habitId,
    int minutes,
    DateTime on,
  ) async {
    await completeInTransaction(habitId, on);
    return super.addMinutesInTransaction(habitId, minutes, on);
  }
}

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
    ProviderScope.containerOf(tester.element(find.byType(screen)))
        .read(pomodoroControllerProvider);

void main() {
  testWidgets('elapsed and paused clocks never offer editing', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const PomodoroScreen(),
      size: const Size(320, 640),
      textScale: 2,
      reduceMotion: true,
    );
    expect(find.text('Fokus Bebas'), findsOneWidget);
    await app.tap(find.byKey(_action));
    expect(find.text('Jeda'), findsOneWidget);
    expect(find.textContaining('tidak akan tercatat'), findsOneWidget);
    expect(find.text('Ubah Pilihan Durasi'), findsNothing);
    PomodoroRingPainter ring() =>
        tester
                .widget<CustomPaint>(
                  find.byKey(const Key('pomodoro_timer_ring')),
                )
                .painter!
            as PomodoroRingPainter;
    final running = ring();
    expect(find.text('Fokus berjalan'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Ketuk waktu untuk mengubah durasi'),
      findsNothing,
    );
    await app.tap(find.byKey(_action));
    expect(find.text('Dijeda'), findsOneWidget);
    expect(ring().strokeWidth, lessThan(running.strokeWidth));
    expect(find.text('Lanjutkan'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Ketuk waktu untuk mengubah durasi'),
      findsNothing,
    );
    await app.close();
  });

  testWidgets('edit preset without long press at 200%', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const PomodoroScreen(),
      language: 'en',
      dark: true,
      size: const Size(320, 640),
      textScale: 2,
    );
    await app.tap(find.text('Edit Presets'));
    await app.tap(find.text('15 minutes'));
    await tester.enterText(
      find.byKey(const Key('pomodoro_duration_field')),
      '42',
    );
    await app.tap(find.byKey(const Key('pomodoro_duration_save')));
    await app.tap(find.byKey(const Key('pomodoro_duration_chip_42')));
    expect(_controllerOf(tester, PomodoroScreen).durationMinutes, 42);
    await app.close();
  });

  for (final widgetFirst in [false, true]) {
    testWidgets(
      widgetFirst
          ? 'widget wins race: restored completion cannot claim its XP'
          : 'restored completion records XP once and offers another session',
      (tester) async {
        final app = await AppHarness.pump(
          tester,
          const PomodoroScreen(),
          size: const Size(320, 640),
          textScale: 2,
          reduceMotion: true,
          overrides: [
            if (widgetFirst)
              focusRepositoryProvider.overrideWith(
                (ref) => FocusRepository(
                  ref.read(appDatabaseProvider),
                  ref.read(settingsRepositoryProvider),
                  _WidgetFirst(ref),
                ),
              ),
          ],
          seed: (db) async {
            final habit = await _habit(db, progress: 5);
            await db
                .into(db.appSettings)
                .insert(
                  AppSettingsCompanion.insert(
                    focusSession: Value(
                      '{"minutes":25,"left":1500,"endsAt":${testNow.millisecondsSinceEpoch},"habitId":${habit.id}}',
                    ),
                  ),
                );
          },
        );
        final controller = _controllerOf(tester, PomodoroScreen);
        var restored = false;
        final restoring = controller.restore().then((_) => restored = true);
        // Widget refresh awaits timers in the test clock.
        for (var i = 0; i < 100 && !restored; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          restored,
          isTrue,
          reason:
              'restore pending after 5s: '
              '${controller.status}, serial=${controller.completionSerial}',
        );
        await restoring;
        await app.settle();
        expect(find.textContaining('25 menit tercatat'), findsOneWidget);
        expect((await app.db.select(app.db.userProfile).getSingle()).xp, 15);
        expect((await app.db.select(app.db.xpEvents).getSingle()).amount, 15);
        expect(
          find.text('+15 XP'),
          widgetFirst ? findsNothing : findsOneWidget,
        );
        expect(controller.lastHabitXp, widgetFirst ? 0 : 15);
        expect(find.text('Istirahat'), findsOneWidget);
        await app.tap(find.text('Mulai Fokus Bebas'));
        expect(controller.status, PomodoroSessionStatus.running);
        expect(controller.selectedHabit, isNull);
        expect((await app.db.select(app.db.xpEvents).getSingle()).amount, 15);
        expect(
          (await app.db.select(app.db.habitLogs).getSingle()).progressMinutes,
          30,
        );
        expect(
          (await app.db.select(app.db.focusSessions).getSingle()).minutes,
          25,
        );
        await app.close();
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );
  }

  testWidgets('long press remains available', (tester) async {
    final app = await AppHarness.pump(tester, const PomodoroScreen());
    await tester.longPress(find.byKey(const Key('pomodoro_duration_chip_15')));
    await app.settle();
    expect(find.text('Ubah Durasi Pilihan'), findsOneWidget);
    await app.close();
  });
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
    expect(find.text('Jeda'), findsOneWidget);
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
