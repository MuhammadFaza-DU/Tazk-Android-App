import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/completion_checkbox.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_page_route.dart';
import 'package:tazk/core/widgets/app_scaffold.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/habits/habit_form_screen.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/database_provider.dart';

/// Saving the task and habit forms: nothing typed gets lost, and nothing is
/// written twice.
void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 2400));
  }

  Future<void> open(WidgetTester tester, Widget form) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1600);
    addTearDown(tester.view.reset);
    late BuildContext below;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('id'),
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              below = context;
              return const Scaffold(body: Text('di bawah form'));
            },
          ),
        ),
      ),
    );
    unawaited(
      Navigator.of(below).push(AppPageRoute<void>(builder: (_) => form)),
    );
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  }

  Future<Task> seedTask() => db
      .into(db.tasks)
      .insertReturning(
        TasksCompanion.insert(
          title: 'Laporan',
          date: DateTime(2026, 12, 28),
          priority: TaskPriority.low,
        ),
      );

  Future<List<String>> subtasks() async => [
    for (final s in await db.select(db.subtasks).get()) s.title,
  ];

  Future<void> typeItem(WidgetTester tester, String text) =>
      tester.enterText(find.byKey(taskFormAddItemFieldKey), text);

  testWidgets('item checklist yang ditambahkan saat mengedit tersimpan', (
    tester,
  ) async {
    await open(tester, TaskFormScreen(task: await seedTask()));
    await typeItem(tester, 'Cari sumber');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(find.text('Cari sumber'), findsOneWidget);
    expect(await subtasks(), isEmpty);
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await settle(tester);
    expect(await subtasks(), ['Cari sumber']);
    await close(tester);
  });

  for (final editing in [false, true]) {
    testWidgets('item yang masih diketik ikut tersimpan saat '
        '${editing ? 'mengedit' : 'membuat'} tugas', (tester) async {
      await open(
        tester,
        TaskFormScreen(task: editing ? await seedTask() : null),
      );
      await tester.enterText(find.byType(TextFormField).first, 'Laporan');
      await typeItem(tester, 'Tulis bab 1');
      await tester.tap(find.byKey(taskFormSaveButtonKey));
      await settle(tester);

      expect(await subtasks(), ['Tulis bab 1']);
      await close(tester);
    });
  }

  testWidgets('item checklist tersimpan bisa dihapus', (tester) async {
    final task = await seedTask();
    for (final title in ['satu', 'dua']) {
      await db
          .into(db.subtasks)
          .insert(SubtasksCompanion.insert(taskId: task.id, title: title));
    }
    await open(tester, TaskFormScreen(task: task));
    await tester.tap(find.byKey(taskFormRemoveSubtaskKey(1)));
    await settle(tester);

    expect(await subtasks(), ['satu', 'dua']);
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await settle(tester);
    expect(await subtasks(), ['dua']);
    await close(tester);
  });

  testWidgets('dua ketukan cepat pada Simpan hanya membuat satu tugas', (
    tester,
  ) async {
    await open(tester, const TaskFormScreen());
    await tester.enterText(find.byType(TextFormField).first, 'Laporan');
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await tester.tap(find.byKey(taskFormSaveButtonKey), warnIfMissed: false);
    await settle(tester);

    expect(await db.select(db.tasks).get(), hasLength(1));
    expect(find.text('di bawah form'), findsOneWidget);
    await close(tester);
  });

  testWidgets('dua ketukan cepat pada Simpan hanya membuat satu habit', (
    tester,
  ) async {
    await open(tester, const HabitFormScreen());
    await tester.enterText(find.byType(TextFormField).first, 'Minum air');
    await tester.tap(find.byKey(habitFormSaveButtonKey));
    await tester.tap(find.byKey(habitFormSaveButtonKey), warnIfMissed: false);
    await settle(tester);

    expect(await db.select(db.habits).get(), hasLength(1));
    expect(find.text('di bawah form'), findsOneWidget);
    await close(tester);
  });

  for (final (name, form, save) in [
    ('tugas', const TaskFormScreen(), taskFormSaveButtonKey),
    ('habit', const HabitFormScreen(), habitFormSaveButtonKey),
  ]) {
    testWidgets('kembali saat $name sedang disimpan tidak menutup layar lain', (
      tester,
    ) async {
      await open(tester, form);
      await tester.enterText(find.byType(TextFormField).first, 'x');
      await tester.tap(find.byKey(save));
      await tester.tap(find.byKey(appScaffoldBackKey));
      await settle(tester);

      expect(find.text('di bawah form'), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('menyimpan form tidak membatalkan tugas yang baru selesai', (
    tester,
  ) async {
    final task = await seedTask();
    await db
        .into(db.subtasks)
        .insert(SubtasksCompanion.insert(taskId: task.id, title: 'satu'));
    await open(tester, TaskFormScreen(task: task));
    // Mencentang item terakhir menyelesaikan tugasnya.
    await tester.tap(find.byType(CompletionCheckbox));
    await settle(tester);
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await settle(tester);

    expect((await db.select(db.tasks).getSingle()).isCompleted, isTrue);
    expect((await db.select(db.userProfile).getSingle()).xp, 5);
    await close(tester);
  });
}
