import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/motion/swap_text.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/calendar/calendar_screen.dart';
import 'package:tazk/features/habits/habit_card.dart';
import 'package:tazk/features/habits/habit_detail_screen.dart';
import 'package:tazk/features/tasks/task_card.dart';
import 'package:tazk/features/tasks/task_form_screen.dart';

import '../../support/app_harness.dart';

/// Today is Monday, 28 December 2026.
Future<int> _task(AppDatabase db, String title, int day, {int? hour}) => db
    .into(db.tasks)
    .insert(
      TasksCompanion.insert(
        title: title,
        date: DateTime(2026, 12, day),
        time: Value(hour == null ? null : DateTime(2026, 12, day, hour, 30)),
        priority: TaskPriority.medium,
      ),
    );

Future<int> _habit(AppDatabase db, String name) => db
    .into(db.habits)
    .insert(
      HabitsCompanion.insert(
        name: name,
        frequency: HabitFrequency.daily,
        createdAt: Value(DateTime(2026, 12)),
      ),
    );

void main() {
  testWidgets('an English calendar card identifies one Habit', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const CalendarScreen(),
      language: 'en',
      seed: (db) async {
        await _habit(db, 'Read');
      },
    );
    expect(
      find.descendant(of: find.byType(HabitCard), matching: find.text('Habit')),
      findsOneWidget,
    );
    await app.close();
  });

  for (final id in [true, false]) {
    testWidgets('localized calendar semantics, selection and activity: $id', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const CalendarScreen(),
        size: const Size(320, 640),
        textScale: 2,
        reduceMotion: true,
        language: id ? 'id' : 'en',
        dark: !id,
        seed: (db) async {
          await _task(db, 'Laporan', 28);
          await _task(db, 'Outside', 32);
        },
      );
      final current = find.byKey(calendarDayKey(testToday));
      final date = id ? 'Senin, 28 Desember 2026' : 'Monday, December 28, 2026';
      final node = tester.getSemantics(current);
      expect(node.label, startsWith(date));
      expect(node.label, contains(id ? 'hari ini' : 'today'));
      expect(node.label, contains(id ? 'belum selesai' : 'left to do'));
      expect(
        node,
        matchesSemantics(
          label: node.label,
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          hasLongPressAction: true,
        ),
      );
      expect(
        find.byKey(calendarMarkerKey(DateTime(2027, 1, 1))),
        findsOneWidget,
      );
      expect(
        tester
            .getSemantics(find.byKey(calendarDayKey(DateTime(2027, 1, 1))))
            .label,
        contains(id ? 'di luar bulan ini' : 'outside this month'),
      );
      expect(
        tester.getSize(find.byKey(calendarMarkerKey(testToday))),
        const Size(8, 8),
      );
      await app.tap(find.byKey(calendarDayKey(DateTime(2026, 12, 29))));
      expect(tester.getSemantics(current).label, contains(date));
      expect(
        tester.getSemantics(current).flagsCollection.isSelected.name,
        'isFalse',
      );
      expect(
        tester.widget<SwapText>(find.byKey(calendarMonthLabelKey)).maxLines,
        isNull,
      );
      await app.tap(find.byTooltip(id ? 'Daftar Tanggal' : 'Date List'));
      final first = find.byType(ListTile).first;
      expect(tester.getSize(first).height, greaterThanOrEqualTo(48));
      await app.tap(first);
      expect(
        tester
            .getSemantics(find.byKey(calendarDayKey(DateTime(2026, 12, 1))))
            .flagsCollection
            .isSelected
            .name,
        'isTrue',
      );
      expect(tester.takeException(), isNull);
      await app.close();
    });
  }

  testWidgets('move without dragging preserves the time and supports undo', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const CalendarScreen(),
      seed: (db) async => _task(db, 'Laporan', 28, hour: 13),
    );
    final move = find.byTooltip('Pindahkan Tugas');
    expect(tester.getSize(move), const Size(48, 48));
    await app.tap(move);
    await app.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('16'),
      ),
    );
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await app.settle();
    Future<Task> stored() => app.db.select(app.db.tasks).getSingle();
    expect((await stored()).time, DateTime(2026, 12, 16, 13, 30));
    await app.tap(find.text('Urungkan'));
    expect((await stored()).time, DateTime(2026, 12, 28, 13, 30));
    await app.close();
  });

  testWidgets(
    'a long press moves a task with its time, and undo puts it back',
    (tester) async {
      late int id;
      final app = await AppHarness.pump(
        tester,
        const CalendarScreen(),
        seed: (db) async => id = await _task(db, 'Laporan', 28, hour: 13),
      );
      Future<Task> stored() => app.db.select(app.db.tasks).getSingle();

      final finger = await tester.startGesture(
        tester.getCenter(find.text('Laporan')),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await finger.moveTo(
        tester.getCenter(find.byKey(calendarDayKey(DateTime(2026, 12, 16)))),
      );
      await tester.pump();
      await finger.up();
      await app.settle();

      expect((await stored()).date, DateTime(2026, 12, 16));
      expect((await stored()).time, DateTime(2026, 12, 16, 13, 30));
      expect(find.byKey(taskCardKey(id)), findsNothing);
      expect(find.text('"Laporan" dipindah ke Rabu, 16 Des'), findsOneWidget);
      expect(
        find.byKey(calendarMarkerKey(DateTime(2026, 12, 16))),
        findsOneWidget,
      );

      await app.tap(find.text('Urungkan'));
      expect((await stored()).time, DateTime(2026, 12, 28, 13, 30));
      expect(find.byKey(taskCardKey(id)), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('dragging without holding scrolls instead', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const CalendarScreen(),
      seed: (db) async {
        for (var i = 0; i < 9; i++) {
          await _task(db, 'Tugas $i', 28);
        }
      },
    );
    final before = tester.getTopLeft(find.text('Tugas 1')).dy;
    await tester.drag(find.text('Tugas 1'), const Offset(0, -90));
    await app.settle();
    expect(tester.getTopLeft(find.text('Tugas 1')).dy, lessThan(before));
    expect(
      (await app.db.select(app.db.tasks).get()).every((t) => t.date.day == 28),
      isTrue,
    );
    await app.close();
  });

  testWidgets('cards open what they show', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const CalendarScreen(),
      seed: (db) async {
        await _task(db, 'Laporan', 28);
        await _habit(db, 'Lari');
      },
    );
    await app.tap(find.byKey(habitCardKey(1)));
    expect(find.byType(HabitDetailScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await app.settle();
    await app.tap(find.byKey(taskCardKey(1)));
    expect(find.byType(TaskFormScreen), findsOneWidget);
    await app.close();
  });

  testWidgets('a new task starts on the chosen day', (tester) async {
    final app = await AppHarness.pump(tester, const CalendarScreen());
    await app.tap(find.byKey(calendarDayKey(DateTime(2026, 12, 9))));
    await app.tap(find.byKey(calendarAddButtonKey));
    expect(find.text('9 Des 2026'), findsOneWidget);
    await app.close();
  });

  testWidgets('the grid and its name change month together', (tester) async {
    final app = await AppHarness.pump(tester, const CalendarScreen());
    String month() =>
        tester.widget<SwapText>(find.byKey(calendarMonthLabelKey)).text;

    await app.tap(find.byKey(calendarNextMonthKey));
    expect(month(), 'Januari 2027');
    expect(find.byKey(calendarDayKey(DateTime(2027, 1, 20))), findsOneWidget);
    // The chosen day stays what it was.
    expect(find.text('Senin, 28 Des'), findsOneWidget);

    await tester.fling(
      find.byKey(calendarGridCardKey),
      const Offset(300, 0),
      1200,
    );
    await app.settle();
    expect(month(), 'Desember 2026');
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
        const CalendarScreen(),
        size: size,
        textScale: scale,
        seed: (db) async {
          await _task(db, 'Rechtsschutzversicherungsgesellschaften', 28);
          await _task(db, 'Laporan praktikum ' * 5, 28, hour: 23);
          await _habit(db, 'Meditasi pagi sebelum matahari terbit ' * 2);
        },
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -900));
      await app.settle();
      expect(tester.takeException(), isNull);
      await app.close();
    });
  }

  testWidgets('a day keeps its dot only while something is left', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const CalendarScreen(),
      seed: (db) async {
        await _task(db, 'sisa', 28);
        final done = await _task(db, 'beres', 29);
        await (db.update(db.tasks)..where((t) => t.id.equals(done))).write(
          const TasksCompanion(isCompleted: Value(true)),
        );
      },
    );
    await app.settle();
    expect(
      find.byWidgetPredicate(
        (w) => w.key.toString().contains('calendar_marker_'),
      ),
      findsOneWidget,
    );
    await app.close();
  });
}
