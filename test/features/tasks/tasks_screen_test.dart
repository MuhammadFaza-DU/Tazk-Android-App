import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_scaffold.dart';
import 'package:tazk/core/widgets/completion_checkbox.dart';
import 'package:tazk/core/widgets/empty_state.dart';
import 'package:tazk/core/widgets/leave_guard.dart';
import 'package:tazk/core/widgets/search_header.dart';
import 'package:tazk/core/widgets/skeleton_list.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/tasks/task_card.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';
import 'package:tazk/features/tasks/tasks_screen.dart';
import 'package:tazk/providers/task_providers.dart';

import '../../support/app_harness.dart';

/// Today is Monday, 28 December 2026.
Future<int> _add(
  AppDatabase db,
  String title,
  int day, {
  bool done = false,
  String? place,
  int? category,
  int? hour,
}) => db
    .into(db.tasks)
    .insert(
      TasksCompanion.insert(
        title: title,
        date: DateTime(2026, 12, day),
        time: Value(hour == null ? null : DateTime(2026, 12, day, hour)),
        priority: TaskPriority.medium,
        isCompleted: Value(done),
        location: Value(place),
        categoryId: Value(category),
      ),
    );

Future<void> _seed(AppDatabase db) async {
  await _add(db, 'Lama beres', 20, done: true);
  await _add(db, 'Revisi', 26);
  await _add(db, 'Laporan', 28, hour: 13);
  await _add(db, 'Belanja', 28, done: true);
  await _add(db, 'Presentasi', 29);
  await _add(db, 'Ujian', 40);
}

void main() {
  testWidgets('tasks are grouped by when they are due', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      seed: _seed,
      size: const Size(390, 1200),
    );
    final order = [
      'Terlambat',
      'Revisi',
      'Hari Ini',
      'Laporan',
      'Belanja',
      'Besok',
      'Presentasi',
      'Nanti',
      'Ujian',
    ];
    for (var i = 1; i < order.length; i++) {
      expect(
        tester.getTopLeft(find.text(order[i])).dy,
        greaterThan(tester.getTopLeft(find.text(order[i - 1])).dy),
        reason: '${order[i]} comes after ${order[i - 1]}',
      );
    }
    // Finished tasks of earlier days are history.
    expect(find.text('Lama beres'), findsNothing);
    // The day is named where the heading does not say it.
    expect(find.text('Sab, 26 Des'), findsOneWidget);
    expect(find.text('Sab, 9 Jan'), findsOneWidget);
    expect(find.text('Sel, 29 Des'), findsNothing);
    expect(find.text('13.00'), findsOneWidget);
    await app.close();
  });

  testWidgets('finishing a late task takes it away, and undo brings it back', (
    tester,
  ) async {
    late int id;
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      seed: (db) async => id = await _add(db, 'Revisi', 26),
    );
    await app.tap(find.byType(CompletionCheckbox));
    expect(find.byKey(taskCardKey(id)), findsNothing);
    expect(find.text('Revisi selesai'), findsOneWidget);

    await app.tap(find.text('Urungkan'));
    expect(find.byKey(taskCardKey(id)), findsOneWidget);
    expect(
      (await app.db.select(app.db.tasks).getSingle()).isCompleted,
      isFalse,
    );
    await app.close();
  });

  testWidgets('a task finished today stays where it is', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      seed: (db) => _add(db, 'Laporan', 28),
    );
    final before = tester.getTopLeft(find.text('Laporan'));
    await app.tap(find.byType(CompletionCheckbox));
    expect(tester.getTopLeft(find.text('Laporan')), before);
    expect(find.text('beres'), findsOneWidget);
    await app.close();
  });

  testWidgets('subtasks are counted on the card', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      seed: (db) async {
        final id = await _add(db, 'Belanja', 28);
        for (final (title, done) in [('Beras', true), ('Gula', false)]) {
          await db
              .into(db.subtasks)
              .insert(
                SubtasksCompanion.insert(
                  taskId: id,
                  title: title,
                  isCompleted: Value(done),
                ),
              );
        }
      },
    );
    expect(find.text('1/2 subtugas'), findsOneWidget);
    await app.close();
  });

  testWidgets('search finds tasks of any day, by title, place, or category', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      size: const Size(390, 1200),
      seed: (db) async {
        await _seed(db);
        await _add(db, 'Rapat', 28, place: 'Gedung 50%');
        final id = await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                name: 'Kampus',
                color: CategoryColor.sage,
              ),
            );
        await _add(db, 'Skripsi', 30, category: id);
      },
    );
    Future<void> search(String text) async {
      await tester.enterText(find.byKey(searchFieldKey), text);
      await app.settle();
    }

    await app.tap(find.byKey(searchOpenKey));
    await search('BERES');
    expect(find.text('Lama beres'), findsOneWidget);
    expect(find.text('1 ditemukan'), findsOneWidget);
    expect(find.text('Laporan'), findsNothing);

    await search('50%');
    expect(find.text('Rapat'), findsOneWidget);
    await search('%');
    expect(find.text('1 ditemukan'), findsOneWidget);
    await search('kampus');
    expect(find.text('Skripsi'), findsOneWidget);
    await search('zzz');
    expect(find.text('Tidak ada yang cocok dengan "zzz".'), findsOneWidget);

    await app.tap(find.byKey(searchCloseKey));
    expect(find.text('Terlambat'), findsOneWidget);
    await app.close();
  });

  testWidgets('without tasks there is a way to add one', (tester) async {
    final app = await AppHarness.pump(tester, const TasksScreen());
    expect(find.text('Belum ada tugas'), findsOneWidget);
    expect(
      find.text('Tambahkan tugas pertamamu untuk mulai mengatur hari ini.'),
      findsOneWidget,
    );
    // In the middle, like the empty Habits tab.
    expect(
      tester.getCenter(find.byType(EmptyState)).dy,
      moreOrLessEquals(tester.getCenter(find.byType(ListView)).dy, epsilon: 1),
    );
    await app.tap(find.text('Tambah Tugas'));
    expect(find.byType(TaskFormScreen), findsOneWidget);
    await app.close();
  });

  testWidgets('the form asks before throwing away what was typed', (
    tester,
  ) async {
    final app = await AppHarness.pump(tester, const TasksScreen());
    await app.tap(find.byKey(tasksAddButtonKey));
    // Nothing typed: it just closes.
    await app.tap(find.byKey(appScaffoldBackKey));
    expect(find.byType(TaskFormScreen), findsNothing);

    await app.tap(find.byKey(tasksAddButtonKey));
    await app.tap(find.byKey(taskFormPrioritySegmentKey(TaskPriority.high)));
    await app.tap(find.byKey(appScaffoldBackKey));
    await app.tap(find.byKey(leaveGuardKeepKey));
    expect(find.byType(TaskFormScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await app.settle();
    await app.tap(find.byKey(leaveGuardDiscardKey));
    expect(find.byType(TaskFormScreen), findsNothing);
    await app.close();
  });

  testWidgets('deleting from the form can be undone', (tester) async {
    late int id;
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      size: const Size(390, 1200),
      seed: (db) async => id = await _add(db, 'Laporan', 28),
    );
    await app.tap(find.byKey(taskCardKey(id)));
    await app.tap(find.byKey(taskFormDeleteButtonKey));
    await app.tap(find.byKey(taskFormDeleteConfirmKey));
    expect(find.byType(TaskFormScreen), findsNothing);
    expect(find.byKey(taskCardKey(id)), findsNothing);
    expect(find.text('Tugas dihapus'), findsOneWidget);

    await app.tap(find.text('Urungkan'));
    expect(find.byKey(taskCardKey(id)), findsOneWidget);
    await app.close();
  });

  testWidgets('shows a skeleton while loading', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const TasksScreen(),
      overrides: [
        openTasksProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );
    expect(find.byType(SkeletonList), findsOneWidget);
    await app.close();
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 740), 2.0),
    (const Size(844, 390), 1.3),
  ]) {
    testWidgets('holds up at $size with text at $scale', (tester) async {
      final app = await AppHarness.pump(
        tester,
        const TasksScreen(),
        size: size,
        textScale: scale,
        seed: (db) async {
          await _add(
            db,
            'Menyelesaikan laporan praktikum fisika dasar tentang getaran',
            26,
            hour: 23,
          );
          await _add(db, 'Rechtsschutzversicherungsgesellschaften', 28);
          await _add(db, '🦦', 40, hour: 1);
        },
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await app.settle();
      await app.tap(find.byKey(searchOpenKey));
      await tester.enterText(find.byKey(searchFieldKey), 'x' * 60);
      await app.settle();
      expect(tester.takeException(), isNull);
      await app.close();
    });
  }
}
