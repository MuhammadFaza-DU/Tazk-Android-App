import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/utils/habit_due.dart';
import 'package:tazk/core/widgets/app_scaffold.dart';
import 'package:tazk/core/widgets/completion_checkbox.dart';
import 'package:tazk/core/widgets/day_picker_sheet.dart';
import 'package:tazk/core/widgets/leave_guard.dart';
import 'package:tazk/core/widgets/search_header.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/habits/habit_delete_sheet.dart';
import 'package:tazk/features/habits/habit_detail_screen.dart';
import 'package:tazk/features/habits/habit_form_screen.dart';
import 'package:tazk/features/habits/habits_screen.dart';

import '../../support/app_harness.dart';

/// Today is Monday, 28 December 2026.
const _wednesday = 4;
final _nextWednesday = DateTime(2026, 12, 30);

Future<int> _add(
  AppDatabase db,
  String name, {
  int? days,
  int? every,
  int? monthDay,
  int? hour,
  int? target,
  DateTime? start,
  List<DateTime> done = const [],
}) async {
  final type = days != null
      ? 0
      : every != null
      ? 1
      : monthDay != null
      ? 2
      : null;
  final id = await db
      .into(db.habits)
      .insert(
        HabitsCompanion.insert(
          name: name,
          frequency: type == null
              ? HabitFrequency.daily
              : HabitFrequency.custom,
          customFrequencyType: Value(type),
          customDaysOfWeek: Value(days),
          customInterval: Value(every),
          customDayOfMonth: Value(monthDay),
          hasProgress: Value(target != null),
          targetMinutes: Value(target),
          scheduledTime: Value(
            hour == null ? null : DateTime(2026, 1, 1, hour),
          ),
          createdAt: Value(start ?? DateTime(2026, 12, 1)),
        ),
      );
  for (final day in done) {
    await db
        .into(db.habitLogs)
        .insert(
          HabitLogsCompanion.insert(
            habitId: id,
            date: day,
            isCompleted: const Value(true),
          ),
        );
  }
  return id;
}

Future<void> _seed(AppDatabase db) async {
  await _add(db, 'Minum air');
  await _add(db, 'Lari pagi', hour: 6);
  await _add(db, 'Tidur awal', hour: 21);
  await _add(db, 'Berenang', days: _wednesday, hour: 16);
  await _add(db, 'Bayar kos', monthDay: 5);
  await _add(db, 'Siram kaktus', every: 3);
}

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

Future<Habit> _habit(AppDatabase db, [int id = 1]) =>
    (db.select(db.habits)..where((h) => h.id.equals(id))).getSingle();

void main() {
  const tall = Size(390, 1600);

  group('per day', () {
    testWidgets('shows the habits of today by time of day, then what is next', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        seed: _seed,
        size: tall,
      );

      final order = [
        'Senin, 28 Des',
        'Pagi',
        'Lari pagi',
        'Malam',
        'Tidur awal',
        'Kapan Saja',
        'Minum air',
        'Berikutnya',
        'Berenang',
        'Bayar kos',
      ];
      for (var i = 1; i < order.length; i++) {
        expect(
          _top(tester, order[i]),
          greaterThan(_top(tester, order[i - 1])),
          reason: '${order[i]} comes after ${order[i - 1]}',
        );
      }
      expect(find.text('Siang dan Sore'), findsNothing);
      expect(find.text('Rab, 30 Des'), findsOneWidget);
      expect(find.text('2 hari lagi'), findsOneWidget);
      // Every third day since 1 December: the 28th is one of them.
      expect(
        _top(tester, 'Siram kaktus'),
        lessThan(_top(tester, 'Berikutnya')),
      );
      expect(find.text('0/4'), findsOneWidget);
      await app.close();
    });

    testWidgets('another day shows its own habits, not ready to tick yet', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        seed: _seed,
        size: tall,
      );
      await app.tap(find.byKey(habitsDayKey(_nextWednesday)));

      expect(
        find.text('Rabu, 30 Des belum tiba, jadi belum bisa dicentang.'),
        findsOneWidget,
      );
      expect(find.text('Siang dan Sore'), findsOneWidget);
      expect(find.byKey(habitsSummaryKey), findsNothing);
      for (final box in tester.widgetList<CompletionCheckbox>(
        find.byType(CompletionCheckbox),
      )) {
        expect(box.onComplete, isNull);
      }
      await app.close();
    });

    testWidgets('ticking fills the ring and stays on the day', (tester) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        seed: (db) => _add(db, 'Minum air'),
      );
      await app.tap(find.byType(CompletionCheckbox));

      expect(find.text('1/1'), findsOneWidget);
      expect(find.text('Semua beres. Istirahat dulu.'), findsOneWidget);
      final log = await app.db.select(app.db.habitLogs).getSingle();
      expect(log.date, testToday);
      expect(log.isCompleted, isTrue);
      await app.close();
    });

    testWidgets('a past day can still be ticked', (tester) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        seed: (db) => _add(db, 'Minum air'),
      );
      await app.tap(find.byTooltip('Pekan sebelumnya'));
      await app.tap(find.byKey(habitsDayKey(DateTime(2026, 12, 23))));
      await app.tap(find.byType(CompletionCheckbox));

      final log = await app.db.select(app.db.habitLogs).getSingle();
      expect(log.date, DateTime(2026, 12, 23));
      await app.close();
    });

    testWidgets('the month opens from the dates and jumps to a day', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        seed: _seed,
        size: tall,
      );
      await app.tap(find.byKey(habitsWeekLabelKey));
      await app.tap(find.byTooltip('Bulan berikutnya'));
      await app.tap(find.byKey(dayPickerDayKey(DateTime(2027, 1, 5))));

      expect(find.text('4 Jan sampai 10 Jan'), findsOneWidget);
      expect(
        _top(tester, 'Bayar kos'),
        greaterThan(_top(tester, 'Kapan Saja')),
      );
      await app.close();
    });

    testWidgets('a habit made for Wednesday leaves last Wednesday empty', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        seed: (db) => _add(db, 'Berenang', days: _wednesday, start: testToday),
      );
      await app.tap(find.byTooltip('Pekan sebelumnya'));
      await app.tap(find.byKey(habitsDayKey(DateTime(2026, 12, 23))));

      expect(find.text('Tidak ada habit di Rabu, 23 Des.'), findsOneWidget);
      await app.close();
    });
  });

  testWidgets('all habits are sorted by how often they come back', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const HabitsScreen(),
      seed: _seed,
      size: tall,
    );
    expect(find.text('Per Hari'), findsOneWidget);
    await app.tap(find.text('Semua Habit'));

    final order = [
      'Tiap Hari',
      'Minum air',
      'Hari Tertentu',
      'Berenang',
      'Tiap Beberapa Hari',
      'Siram kaktus',
      'Tiap Bulan',
      'Bayar kos',
      'Tiap tanggal 5',
    ];
    for (var i = 1; i < order.length; i++) {
      expect(
        tester.getTopLeft(find.text(order[i]).first).dy,
        greaterThan(tester.getTopLeft(find.text(order[i - 1]).first).dy),
        reason: '${order[i]} comes after ${order[i - 1]}',
      );
    }
    expect(find.text('3 habit'), findsOneWidget);
    await app.close();
  });

  testWidgets('search looks through habits only, and back closes it', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const HabitsScreen(),
      seed: _seed,
      size: tall,
    );
    await app.tap(find.byKey(searchOpenKey));
    await tester.enterText(find.byKey(searchFieldKey), 'kos');
    await app.settle();
    expect(find.text('Bayar kos'), findsOneWidget);
    expect(find.text('Minum air'), findsNothing);
    expect(find.text('1 ditemukan'), findsOneWidget);

    await tester.enterText(find.byKey(searchFieldKey), 'zzz');
    await app.settle();
    expect(find.text('Tidak ada yang cocok dengan "zzz".'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text('Minum air'), findsOneWidget);
    await app.close();
  });

  group('form', () {
    for (final limit in [1, 1440]) {
      testWidgets('one switch, invalid targets and boundary $limit', (
        tester,
      ) async {
        final app = await AppHarness.pump(
          tester,
          const HabitsScreen(),
          size: const Size(320, 640),
          textScale: 2,
          reduceMotion: true,
        );
        await app.tap(find.byKey(habitsAddButtonKey));
        await tester.enterText(find.byType(TextFormField).first, 'Baca');
        await app.tap(find.byKey(habitFormRhythmKey(HabitRhythm.weekdays)));
        final day = find.byKey(habitFormDayKey(1));
        expect(tester.getSize(day).width, greaterThanOrEqualTo(48));
        await app.tap(day);
        final toggle = find.text('Gunakan Target Waktu');
        await tester.scrollUntilVisible(
          toggle,
          240,
          scrollable: find.byType(Scrollable).first,
        );
        await app.tap(toggle);
        final named = find.bySemanticsLabel('Gunakan Target Waktu');
        expect(named, findsOneWidget);
        expect(
          tester.getSemantics(named).flagsCollection.isToggled.name,
          'isTrue',
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        final field = find.descendant(
          of: find.byKey(habitFormTargetRowKey),
          matching: find.byType(TextFormField),
        );
        final save = find.byKey(habitFormSaveButtonKey);
        for (final value in ['', '0', '1441', '14400']) {
          await tester.enterText(field, value);
          await tester.scrollUntilVisible(
            save,
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await app.tap(save);
          expect(
            find.text('Masukkan target antara 1 dan 1.440 menit.'),
            findsOneWidget,
          );
          expect(await app.db.select(app.db.habits).get(), isEmpty);
        }
        await tester.enterText(field, '$limit');
        await app.tap(save);
        expect((await _habit(app.db)).targetMinutes, limit);
        await app.close();
      });
    }
    testWidgets('week targets and readable dated history at 200%', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        size: const Size(320, 640),
        textScale: 2,
        seed: (db) => _add(db, 'Baca', target: 1440),
      );
      expect(
        tester.getSize(find.byKey(habitsDayKey(testToday))).width,
        greaterThanOrEqualTo(48),
      );
      await tester.scrollUntilVisible(
        find.byKey(habitCardKey(1)),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await app.tap(find.byKey(habitCardKey(1)));
      final scroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Frekuensi'),
        200,
        scrollable: scroll,
      );
      expect(_top(tester, 'Frekuensi'), lessThan(_top(tester, 'Tiap Hari')));
      await tester.scrollUntilVisible(
        find.text('Lihat Tanggal'),
        200,
        scrollable: scroll,
      );
      await app.tap(find.text('Lihat Tanggal'));
      expect(
        find.textContaining('28 Desember 2026: belum selesai'),
        findsOneWidget,
      );
      expect(find.textContaining('27 Desember 2026: terlewat'), findsOneWidget);
      await app.close();
    });

    testWidgets('a Wednesday habit says when it first shows up', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        size: tall,
      );
      await app.tap(find.byKey(habitsAddButtonKey));
      await tester.enterText(find.byType(TextFormField).first, 'Berenang');
      await app.tap(find.byKey(habitFormRhythmKey(HabitRhythm.weekdays)));
      expect(find.text('Pilih minimal satu hari'), findsOneWidget);

      await app.tap(find.byKey(habitFormDayKey(DateTime.wednesday)));
      expect(
        find.text(
          'Pertama kali muncul Rabu, 30 Des. Hari sebelumnya tidak ikut terisi.',
        ),
        findsOneWidget,
      );
      await app.tap(find.byKey(habitFormSaveButtonKey));

      expect(find.text('Tersimpan. Mulai Rabu, 30 Des'), findsOneWidget);
      final habit = await _habit(app.db);
      expect(habit.startDate, testToday);
      expect(isHabitDueOnDate(habit, DateTime(2026, 12, 23)), isFalse);
      expect(isHabitDueOnDate(habit, _nextWednesday), isTrue);
      await app.close();
    });

    testWidgets('without a day it does not save', (tester) async {
      final app = await AppHarness.pump(
        tester,
        const HabitFormScreen(),
        size: tall,
      );
      await tester.enterText(find.byType(TextFormField).first, 'Berenang');
      await app.tap(find.byKey(habitFormRhythmKey(HabitRhythm.weekdays)));
      await app.tap(find.byKey(habitFormSaveButtonKey));

      expect(await app.db.select(app.db.habits).get(), isEmpty);
      expect(find.byType(HabitFormScreen), findsOneWidget);
      await app.close();
    });

    testWidgets('the interval has to make sense', (tester) async {
      final app = await AppHarness.pump(
        tester,
        const HabitFormScreen(),
        size: tall,
      );
      await tester.enterText(find.byType(TextFormField).first, 'Siram');
      await app.tap(find.byKey(habitFormRhythmKey(HabitRhythm.interval)));
      await tester.enterText(find.byKey(habitFormIntervalKey), '0');
      await app.tap(find.byKey(habitFormSaveButtonKey));
      expect(find.text('Isi angka 2 sampai 365'), findsOneWidget);
      expect(await app.db.select(app.db.habits).get(), isEmpty);
      await app.close();
    });

    testWidgets('new days apply from today and keep the past', (tester) async {
      late int id;
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        size: tall,
        seed: (db) async =>
            id = await _add(db, 'Lari', done: [DateTime(2026, 12, 27)]),
      );
      await app.tap(find.byKey(habitCardKey(id)));
      await app.tap(find.byKey(habitDetailEditKey));
      expect(find.byKey(habitFormInfoKey), findsNothing);

      await app.tap(find.byKey(habitFormRhythmKey(HabitRhythm.weekdays)));
      await app.tap(find.byKey(habitFormDayKey(DateTime.wednesday)));
      expect(find.text('Hari ini, 28 Des'), findsOneWidget);
      expect(
        find.text(
          'Jadwal baru berlaku mulai Rabu, 30 Des. Catatan sebelumnya tetap.',
        ),
        findsOneWidget,
      );
      await app.tap(find.byKey(habitFormSaveButtonKey));

      final habit = await _habit(app.db, id);
      expect(isHabitDueOnDate(habit, DateTime(2026, 12, 27)), isTrue);
      expect(isHabitDueOnDate(habit, testToday), isFalse);
      // The detail screen under the form shows the new days at once.
      expect(find.text('Rab'), findsWidgets);
      await app.close();
    });

    testWidgets('renaming leaves the days of an old weekly habit alone', (
      tester,
    ) async {
      final app = await AppHarness.pump(
        tester,
        const SizedBox(),
        size: tall,
        seed: (db) => db
            .into(db.habits)
            .insert(
              HabitsCompanion.insert(
                name: 'Kelas',
                frequency: HabitFrequency.weekly,
                createdAt: Value(DateTime(2026, 12, 2)),
              ),
            ),
      );
      final before = await _habit(app.db);
      Navigator.of(tester.element(find.byType(SizedBox).last)).push(
        MaterialPageRoute<void>(builder: (_) => HabitFormScreen(habit: before)),
      );
      await app.settle();
      await tester.enterText(find.byType(TextFormField).first, 'Kelas renang');
      await app.tap(find.byKey(habitFormSaveButtonKey));

      expect(await _habit(app.db), before.copyWith(name: 'Kelas renang'));
      await app.close();
    });

    testWidgets('asks before throwing away what was typed', (tester) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        size: tall,
      );
      await app.tap(find.byKey(habitsAddButtonKey));
      // Nothing typed: it just closes.
      await app.tap(find.byKey(appScaffoldBackKey));
      expect(find.byType(HabitFormScreen), findsNothing);

      await app.tap(find.byKey(habitsAddButtonKey));
      await tester.enterText(find.byType(TextFormField).first, 'x');
      await tester.pump();
      await app.tap(find.byKey(appScaffoldBackKey));
      await app.tap(find.byKey(leaveGuardKeepKey));
      expect(find.byType(HabitFormScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await app.settle();
      await app.tap(find.byKey(leaveGuardDiscardKey));
      expect(find.byType(HabitFormScreen), findsNothing);
      await app.close();
    });
  });

  group('deleting', () {
    Future<AppHarness> openWednesday(WidgetTester tester) async {
      final app = await AppHarness.pump(
        tester,
        const HabitsScreen(),
        size: tall,
        seed: (db) => _add(db, 'Lari'),
      );
      await app.tap(find.byKey(habitsDayKey(_nextWednesday)));
      await app.tap(find.byKey(habitCardKey(1)));
      await app.tap(find.byKey(habitDetailDeleteKey));
      return app;
    }

    Future<List<bool>> due(AppHarness app) async {
      final habit = await _habit(app.db);
      return [
        for (var day = 29; day <= 31; day++)
          habit.isActive && isHabitDueOnDate(habit, DateTime(2026, 12, day)),
      ];
    }

    testWidgets('takes out one day, and undo brings it back', (tester) async {
      final app = await openWednesday(tester);
      expect(find.text('Hanya Rabu, 30 Des'), findsOneWidget);
      await app.tap(find.byKey(habitDeleteConfirmKey));

      expect(find.byType(HabitDetailScreen), findsNothing);
      expect(find.text('Lari dilewati pada Rabu, 30 Des'), findsOneWidget);
      expect(await due(app), [true, false, true]);

      await app.tap(find.text('Urungkan'));
      expect(await due(app), [true, true, true]);
      await app.close();
    });

    testWidgets('stops the habit from a day on', (tester) async {
      final app = await openWednesday(tester);
      await app.tap(find.byKey(habitDeleteFromKey));
      await app.tap(find.byKey(habitDeleteConfirmKey));

      expect(find.text('Lari berhenti mulai Rabu, 30 Des'), findsOneWidget);
      expect(await due(app), [true, false, false]);
      await app.close();
    });
  });

  group('holds up', () {
    const long =
        'Membaca buku pengembangan diri selama tiga puluh menit setiap malam';
    Future<void> seed(AppDatabase db) async {
      await _add(db, long, target: 1440, hour: 23, start: DateTime(2025));
      await _add(db, 'Donaudampfschifffahrtsgesellschaftskapitaen', days: 125);
      await _add(db, '🦦', monthDay: 31);
      await _add(db, 'قراءة القرآن', every: 365, start: DateTime(2026, 12, 20));
    }

    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(360, 740), 2.0),
      (const Size(844, 390), 1.3),
    ]) {
      testWidgets('at $size with text at $scale', (tester) async {
        for (final (dark, language) in [(false, 'id'), (true, 'en')]) {
          final app = await AppHarness.pump(
            tester,
            const HabitsScreen(),
            seed: seed,
            size: size,
            textScale: scale,
            dark: dark,
            language: language,
          );
          await app.tap(find.byKey(habitsWeekLabelKey));
          await tester.binding.handlePopRoute();
          await app.settle();
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, 900),
          );
          await app.settle();
          final byDay = find.text(language == 'id' ? 'Per Hari' : 'By Day');
          final all = find.text(
            language == 'id' ? 'Semua Habit' : 'All Habits',
          );
          expect(byDay, findsOneWidget);
          expect(all, findsOneWidget);
          await app.tap(all);
          expect(find.byKey(habitsWeekLabelKey), findsNothing);
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -900),
          );
          await app.settle();
          await app.tap(byDay);
          expect(find.byKey(habitsWeekLabelKey), findsOneWidget);
          await app.close();

          final habit = Habit(
            id: 1,
            name: long,
            frequency: HabitFrequency.custom,
            customFrequencyType: 0,
            customDaysOfWeek: 63,
            hasProgress: true,
            targetMinutes: 1440,
            scheduledTime: DateTime(2026, 1, 1, 23, 59),
            isActive: true,
            createdAt: DateTime(2025),
            endDate: DateTime(2027, 9, 29),
          );
          for (final screen in [
            HabitDetailScreen(habit: habit),
            HabitFormScreen(habit: habit),
            const HabitFormScreen(),
          ]) {
            final app = await AppHarness.pump(
              tester,
              screen,
              size: size,
              textScale: scale,
              dark: dark,
              language: language,
            );
            for (var i = 0; i < 4; i++) {
              await tester.drag(
                find.byType(Scrollable).first,
                const Offset(0, -300),
              );
              await app.settle();
            }
            await app.close();
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('every control has a name and room for a finger', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await AppHarness.pump(
      tester,
      const HabitsScreen(),
      seed: _seed,
      size: tall,
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await app.tap(find.byKey(habitsAddButtonKey));
    await app.tap(find.byKey(habitFormRhythmKey(HabitRhythm.weekdays)));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await app.close();
    handle.dispose();
    SystemChannels.textInput.setMethodCallHandler(null);
  });
}
