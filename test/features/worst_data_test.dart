import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/calendar/calendar_screen.dart';
import 'package:tazk/features/habits/habit_detail_screen.dart';
import 'package:tazk/features/habits/habit_form_screen.dart';
import 'package:tazk/features/money/money_entry_screen.dart';
import 'package:tazk/features/onboarding/onboarding_screen.dart';
import 'package:tazk/features/pomodoro/pomodoro_screen.dart';
import 'package:tazk/features/profile/profile_screen.dart';
import 'package:tazk/features/settings/about_screen.dart';
import 'package:tazk/features/settings/backup_screen.dart';
import 'package:tazk/features/settings/categories_screen.dart';
import 'package:tazk/features/settings/notification_settings_screen.dart';
import 'package:tazk/features/settings/settings_screen.dart';
import 'package:tazk/features/stats/stats_screen.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';

import '../support/app_harness.dart';
import '../support/worst_data.dart';

/// Every screen with unkind data. An overflow fails the test by itself.
void main() {
  late Habit habit;
  late Task task;
  final screens = <String, Widget Function()>{
    'calendar': () => const CalendarScreen(),
    'stats': () => const StatsScreen(),
    'focus': () => const PomodoroScreen(),
    'profile': () => const ProfileScreen(),
    'settings': () => const SettingsScreen(),
    'notifications': () => const NotificationSettingsScreen(),
    'categories': () => const CategoriesScreen(),
    'backup': () => const BackupScreen(),
    'about': () => const AboutScreen(),
    'introduction': () => const OnboardingScreen(),
    'task form': () => TaskFormScreen(task: task),
    'habit form': () => HabitFormScreen(habit: habit),
    'habit': () => HabitDetailScreen(habit: habit),
    'money form': () => const MoneyEntryScreen(),
  };
  const phones = [
    (size: Size(320, 640), scale: 1.0, language: 'id', dark: false),
    (size: Size(360, 740), scale: 1.6, language: 'en', dark: true),
    (size: Size(320, 640), scale: 2.0, language: 'id', dark: true),
    (size: Size(320, 640), scale: 2.0, language: 'en', dark: false),
  ];

  Future<void> scrollDown(AppHarness app) async {
    final list = find.byType(Scrollable).hitTestable();
    for (var i = 0; i < 6 && list.evaluate().isNotEmpty; i++) {
      await app.tester.drag(
        list.first,
        const Offset(0, -500),
        warnIfMissed: false,
      );
      await app.settle();
    }
  }

  for (final phone in phones) {
    final name =
        '${phone.size.width.toInt()} wide, text ${phone.scale}, ${phone.language}';
    Future<AppHarness> pump(WidgetTester tester, Widget screen) =>
        AppHarness.pump(
          tester,
          screen,
          size: phone.size,
          textScale: phone.scale,
          language: phone.language,
          dark: phone.dark,
          reduceMotion: phone.scale == 2,
          seed: (db) async {
            await seedWorstData(db);
            habit = await (db.select(db.habits)..limit(1)).getSingle();
            task = await (db.select(db.tasks)..limit(1)).getSingle();
          },
        );

    for (final MapEntry(key: screen, value: build) in screens.entries) {
      testWidgets('$screen fits, $name', (tester) async {
        final app = await pump(tester, Builder(builder: (_) => build()));
        await scrollDown(app);
        await app.close();
      });
    }

    testWidgets('the tabs fit, $name', (tester) async {
      final app = await pump(tester, const AppShell());
      for (var tab = 0; tab < 4; tab++) {
        await app.tap(find.byKey(shellTabItemKey(tab)));
        await scrollDown(app);
      }
      await app.tap(find.byKey(shellTabMoreKey));
      await app.close();
    });

    testWidgets('empty screens fit, $name', (tester) async {
      final app = await AppHarness.pump(
        tester,
        const AppShell(),
        size: phone.size,
        textScale: phone.scale,
        language: phone.language,
        dark: phone.dark,
        reduceMotion: phone.scale == 2,
      );
      for (var tab = 0; tab < 4; tab++) {
        await app.tap(find.byKey(shellTabItemKey(tab)));
      }
      await app.close();
    });
  }

  testWidgets('a thousand tasks build only what is on screen', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const AppShell(),
      seed: (db) => db.batch(
        (batch) => batch.insertAll(db.tasks, [
          for (var i = 0; i < 1000; i++)
            TasksCompanion.insert(
              title: 'Tugas $i',
              date: testToday,
              priority: TaskPriority.values[i % 3],
              isCompleted: Value(i.isOdd),
            ),
        ]),
      ),
    );
    await app.tap(find.byKey(shellTabItemKey(1)));
    expect(
      find.textContaining('Tugas ', skipOffstage: false).evaluate().length,
      lessThan(60),
    );
    await app.close();
  });
}
