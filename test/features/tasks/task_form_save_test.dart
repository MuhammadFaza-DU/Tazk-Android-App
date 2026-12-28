import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';

import '../../support/app_harness.dart';

void main() {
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
