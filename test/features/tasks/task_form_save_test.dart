import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';
import 'package:tazk/features/tasks/task_card.dart';
import 'package:tazk/core/widgets/completion_checkbox.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets('failed insert rolls back parent, ticks and XP; retry once', (
    tester,
  ) async {
    late Task task;
    final app = await AppHarness.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => openTaskForm(context, task: task),
          child: const Text('open'),
        ),
      ),
      size: const Size(390, 1600),
      seed: (db) async {
        task = await db
            .into(db.tasks)
            .insertReturning(
              TasksCompanion.insert(
                title: 'Draft',
                date: testToday,
                priority: TaskPriority.high,
              ),
            );
        await db
            .into(db.subtasks)
            .insert(SubtasksCompanion.insert(taskId: task.id, title: 'old'));
        await db.customStatement(
          "CREATE TRIGGER reject_insert BEFORE INSERT ON subtasks BEGIN SELECT RAISE(ABORT, 'reject'); END",
        );
      },
    );
    final db = app.db;
    await app.tap(find.text('open'));
    await tester.enterText(find.byType(TextFormField).first, 'changed');
    await app.tap(find.byType(CompletionCheckbox));
    await tester.enterText(find.byKey(taskFormAddItemFieldKey), 'new');
    await app.tap(find.byKey(taskFormSaveButtonKey));
    expect((await db.select(db.tasks).getSingle()).title, 'Draft');
    expect((await db.select(db.subtasks).getSingle()).isCompleted, isFalse);
    expect(await db.select(db.xpEvents).get(), isEmpty);
    expect((await db.select(db.userProfile).getSingleOrNull())?.xp ?? 0, 0);
    expect(find.byType(TaskFormScreen), findsOneWidget);
    expect(find.text('new'), findsOneWidget);
    expect(find.text('changed'), findsOneWidget);
    await db.customStatement('DROP TRIGGER reject_insert');
    expect(find.text('1/2'), findsOneWidget);
    await app.tap(find.byType(CompletionCheckbox).last);
    expect(find.text('2/2'), findsOneWidget);
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await app.settle();
    expect(find.byType(TaskFormScreen), findsNothing);
    expect((await db.select(db.tasks).getSingle()).title, 'changed');
    expect((await db.select(db.tasks).getSingle()).isCompleted, isTrue);
    expect((await db.select(db.subtasks).get()).map((s) => s.title), [
      'old',
      'new',
    ]);
    expect(await db.select(db.xpEvents).get(), hasLength(1));
    expect((await db.select(db.userProfile).getSingle()).xp, 15);
    await app.close();
  });

  testWidgets('checklist items added while editing are kept', (tester) async {
    late Task task;
    final seeded = await AppHarness.pump(
      tester,
      Builder(builder: (_) => TaskFormScreen(task: task)),
      size: const Size(390, 1400),
      seed: (db) async => task = await db
          .into(db.tasks)
          .insertReturning(
            TasksCompanion.insert(
              title: 'x',
              date: testToday,
              priority: TaskPriority.low,
            ),
          ),
    );
    await seeded.settle();
    await tester.enterText(find.byKey(taskFormAddItemFieldKey), 'baru');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await seeded.settle();
    expect(find.text('baru'), findsOneWidget);
    await seeded.close();
  });

  testWidgets('two quick taps on Save make one task', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const TaskFormScreen(),
      size: const Size(390, 1400),
    );
    await app.settle();
    await tester.enterText(find.byType(TextFormField).first, 'x');
    await tester.pump();
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await tester.tap(find.byKey(taskFormSaveButtonKey));
    await app.settle();
    expect(await app.db.select(app.db.tasks).get(), hasLength(1));
    await app.close();
  });
}
