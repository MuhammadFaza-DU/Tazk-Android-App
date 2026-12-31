import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_button.dart';
import 'package:tazk/core/widgets/completion_checkbox.dart';
import 'package:tazk/core/widgets/leave_guard.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/tasks/task_card.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';
import 'package:tazk/features/tasks/tasks_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/repository_providers.dart';
import 'package:tazk/providers/task_providers.dart';

import '../../support/app_harness.dart';

const _longTitle =
    'Kumpulkan laporan praktikum bagian pertama dan periksa catatan terakhir';

Future<AppHarness> _open(
  WidgetTester tester, {
  List<Override> overrides = const [],
  bool compact = false,
  bool checked = false,
  String language = 'id',
}) async {
  late Task task;
  final app = await AppHarness.pump(
    tester,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => openTaskForm(context, task: task),
          child: const Text('open'),
        ),
      ),
    ),
    size: compact ? const Size(320, 640) : const Size(390, 1600),
    textScale: compact ? 2 : 1,
    dark: language == 'en',
    language: language,
    reduceMotion: compact,
    overrides: overrides,
    seed: (db) async {
      task = await db
          .into(db.tasks)
          .insertReturning(
            TasksCompanion.insert(
              title: 'Original',
              date: testToday,
              priority: TaskPriority.medium,
              time: Value(DateTime(2026, 12, 28, 23, 59)),
              location: Value(
                compact ? 'Jalan panjang nomor 100 ${'abc' * 30}' : 'A',
              ),
            ),
          );
      for (final title in [compact ? _longTitle : 'first', 'second']) {
        await db
            .into(db.subtasks)
            .insert(
              SubtasksCompanion.insert(
                taskId: task.id,
                title: title,
                isCompleted: Value(checked),
              ),
            );
      }
    },
  );
  await app.tap(find.text('open'));
  return app;
}

void main() {
  final save = find.byKey(taskFormSaveButtonKey);
  final boxes = find.byType(CompletionCheckbox);

  for (final edit in ['add', 'tick', 'untick', 'move', 'remove', 'all']) {
    testWidgets('discard task draft: $edit', (tester) async {
      final app = await _open(tester, checked: edit == 'untick');
      final db = app.db;
      final task = await db.select(db.tasks).getSingle();
      final before = await db.select(db.subtasks).get();
      final profile = await db.select(db.userProfile).getSingleOrNull();
      if (edit == 'add' || edit == 'all') {
        await tester.enterText(find.byKey(taskFormAddItemFieldKey), 'extra');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await app.settle();
        expect(find.text('extra'), findsOneWidget);
      }
      if (edit == 'tick' || edit == 'untick' || edit == 'all') {
        await app.tap(boxes.first);
      }
      if (edit == 'move' || edit == 'all') {
        tester
            .widget<ReorderableListView>(find.byType(ReorderableListView))
            .onReorderItem!(0, 1);
        await app.settle();
      }
      if (edit == 'remove' || edit == 'all') {
        await app.tap(find.byKey(taskFormRemoveSubtaskKey(before.last.id)));
      }
      await tester.binding.handlePopRoute();
      await app.settle();
      await app.tap(find.byKey(leaveGuardDiscardKey));
      expect(find.byType(TaskFormScreen), findsNothing);
      expect(await db.select(db.subtasks).get(), before);
      expect(await db.select(db.tasks).getSingle(), task);
      expect(await db.select(db.xpEvents).get(), isEmpty);
      expect(await db.select(db.userProfile).getSingleOrNull(), profile);
      await app.close();
    });
  }

  testWidgets('loading and failed checklist block Save until retry succeeds', (
    tester,
  ) async {
    final stream = StreamController<List<Subtask>>();
    addTearDown(stream.close);
    var reads = 0;
    final app = await _open(
      tester,
      overrides: [
        taskSubtasksProvider.overrideWith(
          (ref, id) => ++reads == 1
              ? stream.stream
              : ref.watch(taskRepositoryProvider).watchSubtasks(id),
        ),
      ],
    );
    final db = app.db;
    expect(find.text('Memuat subtugas…'), findsOneWidget);
    expect(tester.widget<AppButton>(save).onPressed, isNull);
    await tester.enterText(find.byType(TextFormField).first, 'Revised');
    stream.addError(StateError('read failed'));
    await app.settle();
    expect(find.text('Subtugas belum bisa dimuat.'), findsOneWidget);
    expect(tester.widget<AppButton>(save).onPressed, isNull);
    await app.tap(find.text('Coba Lagi'));
    expect(boxes, findsNWidgets(2));
    await app.tap(save);
    expect((await db.select(db.tasks).getSingle()).title, 'Revised');
    expect(await db.select(db.subtasks).get(), hasLength(2));
    await app.close();
  });

  testWidgets(
    'external completion, metadata and additional row survive a form reorder',
    (tester) async {
      final app = await _open(tester);
      final db = app.db;
      final repo = ProviderScope.containerOf(
        tester.element(save),
        listen: false,
      ).read(taskRepositoryProvider);
      final original = await db.select(db.tasks).getSingle();
      await tester.enterText(find.byType(TextFormField).first, 'Revised');
      tester
          .widget<ReorderableListView>(find.byType(ReorderableListView))
          .onReorderItem!(0, 1);
      await app.settle();
      final updated = repo.updateTask(
        original.copyWith(
          location: const Value('Other'),
          priority: TaskPriority.high,
        ),
      );
      await app.settle();
      await updated;
      final inserted = repo.addSubtask(original.id, 'outside');
      await app.settle();
      final id = await inserted;
      final completed = Future.wait([
        repo.completeTask(original.id),
        repo.completeTask(original.id),
      ]);
      await app.settle();
      await completed;
      await app.tap(save);
      final task = await db.select(db.tasks).getSingle();
      expect(task.title, 'Revised');
      expect(task.location, 'Other');
      expect(task.priority, TaskPriority.high);
      expect(task.isCompleted, isTrue);
      final rows = await db.select(db.subtasks).get();
      expect(rows.map((s) => s.id), contains(id));
      expect(rows.every((s) => s.isCompleted), isTrue);
      expect(rows.firstWhere((s) => s.title == 'second').position, 1);
      expect(await db.select(db.xpEvents).get(), hasLength(1));
      expect((await db.select(db.userProfile).getSingle()).xp, 15);
      await app.close();
    },
  );

  testWidgets(
    'saving a tick keeps an external deletion and awards the remaining task once',
    (tester) async {
      final app = await _open(tester);
      final db = app.db;
      final repo = ProviderScope.containerOf(
        tester.element(save),
        listen: false,
      ).read(taskRepositoryProvider);
      final rows = await db.select(db.subtasks).get();
      final removed = rows.singleWhere((s) => s.title == 'first');
      final kept = rows.singleWhere((s) => s.title == 'second');
      await app.tap(boxes.last);
      await repo.deleteSubtask(removed.id);
      await app.settle();
      await app.tap(save);
      expect(find.byType(TaskFormScreen), findsNothing);
      final remaining = await db.select(db.subtasks).getSingle();
      expect(remaining.id, kept.id);
      expect(remaining.isCompleted, isTrue);
      expect((await db.select(db.tasks).getSingle()).isCompleted, isTrue);
      expect(await db.select(db.xpEvents).get(), hasLength(1));
      expect((await db.select(db.userProfile).getSingle()).xp, 10);
      await app.close();
    },
  );

  testWidgets(
    'new unchecked item prevents completion even after checking all stored rows',
    (tester) async {
      final app = await _open(tester);
      final db = app.db;
      await app.tap(boxes.first);
      await app.tap(boxes.last);
      await tester.enterText(find.byKey(taskFormAddItemFieldKey), 'pending');
      await app.tap(save);
      expect((await db.select(db.tasks).getSingle()).isCompleted, isFalse);
      expect(await db.select(db.xpEvents).get(), isEmpty);
      expect(await db.select(db.subtasks).get(), hasLength(3));
      await app.close();
    },
  );

  for (final action in [
    'DELETE',
    'UPDATE OF position',
    'UPDATE OF is_completed',
    'undo',
  ]) {
    testWidgets('draft $action handles rejected writes and retry', (
      tester,
    ) async {
      final app = await _open(tester);
      final db = app.db;
      final before = await db.select(db.subtasks).get();
      final sql = action == 'undo' ? 'DELETE' : action;
      await db.customStatement(
        "CREATE TRIGGER reject BEFORE $sql ON subtasks BEGIN SELECT RAISE(ABORT, 'reject'); END",
      );
      await tester.enterText(find.byType(TextFormField).first, 'Revised');
      if (sql == 'DELETE') {
        await app.tap(find.byKey(taskFormRemoveSubtaskKey(before.first.id)));
        expect(find.text('0/1'), findsOneWidget);
        if (action == 'undo') {
          await app.tap(find.text('Urungkan'));
          expect(find.text('0/2'), findsOneWidget);
        }
      } else if (sql.endsWith('position')) {
        tester
            .widget<ReorderableListView>(find.byType(ReorderableListView))
            .onReorderItem!(0, 1);
        await app.settle();
      } else {
        await app.tap(boxes.first);
        await app.tap(boxes.last);
      }
      await app.tap(save);
      if (action != 'undo') {
        expect(find.byType(TaskFormScreen), findsOneWidget);
        expect(await db.select(db.subtasks).get(), before);
        expect((await db.select(db.tasks).getSingle()).title, 'Original');
        expect(await db.select(db.xpEvents).get(), isEmpty);
        await db.customStatement('DROP TRIGGER reject');
        await app.tap(find.text('Coba Lagi'));
      }
      expect(find.byType(TaskFormScreen), findsNothing);
      expect((await db.select(db.tasks).getSingle()).title, 'Revised');
      final after = await db.select(db.subtasks).get();
      switch (action) {
        case 'undo':
          expect(after, before);
        case 'DELETE':
          expect(after.single.id, before.last.id);
        case 'UPDATE OF position':
          expect(after.firstWhere((s) => s.id == before.last.id).position, 1);
        default:
          expect(after.every((s) => s.isCompleted), isTrue);
          expect(await db.select(db.xpEvents).get(), hasLength(1));
      }
      await app.close();
    });
  }

  for (final language in ['id', 'en']) {
    testWidgets(
      '320x640 200% $language: full labels, clock, long subtask and touch targets',
      (tester) async {
        final app = await _open(tester, compact: true, language: language);
        final context = tester.element(save);
        final l10n = AppLocalizations.of(context)!;
        final time = find.byKey(taskFormTimeBoxKey);
        expect(
          tester.getRect(time).top,
          greaterThan(tester.getRect(find.byKey(taskFormDateBoxKey)).bottom),
        );
        final clock = const TimeOfDay(hour: 23, minute: 59).format(context);
        expect(tester.widget<Text>(find.text(clock)).maxLines, 1);
        expect(
          tester.widget<Text>(find.text(l10n.fieldTimeOptionalLabel)).maxLines,
          isNull,
        );
        expect(
          tester.getSize(find.byKey(taskFormLocationFieldKey)).height,
          greaterThan(100),
        );
        for (final xp in [5, 10, 15]) {
          expect(find.textContaining(' $xp XP'), findsOneWidget);
        }
        await tester.ensureVisible(find.text(_longTitle));
        await app.settle();
        expect(tester.getSize(find.text(_longTitle)).height, greaterThan(100));
        expect(find.bySemanticsLabel(_longTitle), findsOneWidget);
        final remove = find.byKey(taskFormRemoveSubtaskKey(1));
        expect(
          tester
              .widget<IconButton>(
                find.descendant(
                  of: remove,
                  matching: find.bySubtype<IconButton>(),
                ),
              )
              .tooltip,
          l10n.taskRemoveSubtask(_longTitle),
        );
        for (final target in [boxes.first, remove]) {
          final size = tester.getSize(target);
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }
        await app.tap(save);
        expect(find.byType(TaskFormScreen), findsNothing);
        expect(tester.takeException(), isNull);
        await app.close();
      },
    );
  }

  testWidgets('swipe instruction can be dismissed; Med has a complete label', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      seed: (db) async {
        await db
            .into(db.tasks)
            .insert(
              TasksCompanion.insert(
                title: 'Task',
                date: testToday,
                priority: TaskPriority.medium,
              ),
            );
      },
    );
    expect(find.textContaining('Geser ke kanan'), findsOneWidget);
    await app.tap(find.byKey(tasksDismissSwipeHintKey));
    expect(find.textContaining('Geser ke kanan'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Medium')), findsOneWidget);
    await app.close();
  });
}
