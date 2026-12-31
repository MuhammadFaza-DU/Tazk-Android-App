import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/features/calendar/calendar_screen.dart';
import 'package:tazk/features/habits/habit_form_screen.dart';
import 'package:tazk/features/profile/profile_screen.dart';
import 'package:tazk/features/stats/stats_screen.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';
import 'package:tazk/features/home/backup_reminder_card.dart';
import 'package:tazk/features/home/home_screen.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/providers/gamification_providers.dart';
import 'package:tazk/providers/backup_reminder_provider.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets('Home announces the saved XP total on an external refresh', (
    tester,
  ) async {
    final app = await AppHarness.pump(tester, const HomeScreen());
    expect(find.text('0 / 100 XP'), findsOneWidget);
    // A write outside Drift's foreground stream, as with an Android widget.
    await app.db.customStatement('UPDATE user_profile SET xp = 15');
    app.db.markTablesUpdated(app.db.allTables);
    await app.settle();
    expect(find.text('15 / 100 XP'), findsOneWidget);
    final node = tester.getSemantics(find.text('15 / 100 XP'));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    expect(node.label, '15 / 100 XP');
    await app.close();
  });

  testWidgets('Home actions open the intended screens and return', (
    tester,
  ) async {
    final app = await AppHarness.pump(tester, const HomeScreen());
    for (final (target, screen) in [
      (find.byTooltip('Kalender'), CalendarScreen),
      (find.text('Tambah Tugas'), TaskFormScreen),
      (find.text('Tambah Habit'), HabitFormScreen),
      (find.text('Level 1'), ProfileScreen),
      (find.text('Lihat Statistik'), StatsScreen),
    ]) {
      await app.tap(target);
      expect(find.byType(screen), findsOneWidget);
      Navigator.of(tester.element(find.byType(screen))).pop();
      await app.settle();
      expect(find.byType(HomeScreen), findsOneWidget);
    }
    await app.close();
  });
  testWidgets('new user sees a short greeting and XP above both actions', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const HomeScreen(),
      size: const Size(320, 640),
      textScale: 2,
      dark: true,
      reduceMotion: true,
      overrides: [
        userProfileProvider.overrideWith(
          (ref) => Stream.value(
            UserProfileData(
              id: 1,
              name: 'Aleksandra Putri Permatasari',
              avatarId: 'default',
              xp: 0,
              level: 1,
              createdAt: testToday,
            ),
          ),
        ),
      ],
    );
    expect(find.text('Halo, Aleksandra'), findsOneWidget);
    for (final label in ['Tambah Tugas', 'Tambah Habit']) {
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
    final level = find.byKey(const Key('home_level_card'));
    expect(level.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(level).dy,
      lessThan(tester.getTopLeft(find.text('Tambah Tugas')).dy),
    );
    await app.close();
  });
  testWidgets(
    'late backup reminder appears and disappears without animated size',
    (tester) async {
      final due = StateProvider((ref) => false);
      final app = await AppHarness.pump(
        tester,
        const Scaffold(
          body: SingleChildScrollView(child: BackupReminderCard()),
        ),
        size: const Size(320, 640),
        textScale: 2,
        reduceMotion: true,
        overrides: [
          backupReminderDueProvider.overrideWith((ref) => ref.watch(due)),
        ],
      );
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(BackupReminderCard)),
        listen: false,
      );
      scope.read(due.notifier).state = true;
      await app.settle();
      expect(tester.takeException(), isNull);
      expect(find.text('Cadangkan').hitTestable(), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BackupReminderCard),
          matching: find.byType(AnimatedSize),
        ),
        findsNothing,
      );
      scope.read(due.notifier).state = false;
      await app.settle();
      expect(find.text('Cadangkan'), findsNothing);
      await app.close();
    },
  );
}
