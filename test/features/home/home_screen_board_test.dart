import 'dart:io';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:tazk/core/theme/app_colors.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_chip.dart';
import 'package:tazk/core/widgets/completion_checkbox.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/home/home_screen.dart';
import 'package:tazk/features/pomodoro/pomodoro_controller.dart';
import 'package:tazk/features/pomodoro/pomodoro_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/backup_reminder_provider.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/gamification_providers.dart';
import 'package:tazk/providers/habit_providers.dart';
import 'package:tazk/providers/task_providers.dart';

/// Board `01 Home` (390×872dp): greeting + tanggal + avatar, kartu level
/// `primary`, kartu tiap tugas dan habit, lalu kartu Fokus selebar konten.
void main() {
  final today = DateTime.now();

  // Ahem memberi semua digit lebar yang sama dan bisa menyamarkan timer yang bergeser.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Future<ByteData> bytes(String path) =>
        Future.value(ByteData.sublistView(File(path).readAsBytesSync()));
    await (FontLoader(
      'Fredoka',
    )..addFont(bytes('assets/fonts/Fredoka-Variable.ttf'))).load();
    await (FontLoader('PlusJakartaSans')
          ..addFont(bytes('assets/fonts/PlusJakartaSans-Regular.ttf'))
          ..addFont(bytes('assets/fonts/PlusJakartaSans-SemiBold.ttf')))
        .load();
  });

  final profile = UserProfileData(
    id: 1,
    name: 'Faza',
    avatarId: 'default',
    xp: 620,
    level: 12,
    createdAt: DateTime(2026, 1, 1),
  );

  const streakState = StreakStateData(
    id: 1,
    currentStreak: 15,
    longestStreak: 15,
    freezeCount: 0,
    freezeProgressDays: 0,
  );

  final tasks = <Task>[
    Task(
      id: 1,
      title: 'Tugas Kuliah A',
      date: today,
      time: DateTime(2026, 1, 1, 8),
      priority: TaskPriority.high,
      isCompleted: true,
      autoCompleteSubtasks: true,
      createdAt: today,
    ),
    Task(
      id: 2,
      title: 'Rapat Organisasi',
      date: today,
      time: DateTime(2026, 1, 1, 13),
      priority: TaskPriority.medium,
      isCompleted: false,
      autoCompleteSubtasks: true,
      createdAt: today,
    ),
    Task(
      id: 3,
      title: 'Belanja bulanan',
      date: today,
      priority: TaskPriority.low,
      isCompleted: false,
      autoCompleteSubtasks: true,
      createdAt: today,
    ),
  ];

  final habits = <Habit>[
    Habit(
      id: 1,
      name: 'Olahraga pagi',
      frequency: HabitFrequency.daily,
      hasProgress: false,
      isActive: true,
      createdAt: DateTime(2025),
    ),
    Habit(
      id: 2,
      name: 'Baca buku',
      frequency: HabitFrequency.daily,
      hasProgress: true,
      targetMinutes: 30,
      isActive: true,
      createdAt: DateTime(2025),
    ),
  ];

  /// Olahraga pagi: 23 in a row, done today. Baca buku: 12 in a row, 15 of 30
  /// minutes today.
  final records = <int, Map<DateTime, HabitDay>>{
    1: {
      for (var i = 0; i < 23; i++)
        DateTime(today.year, today.month, today.day - i): (
          done: true,
          minutes: 0,
        ),
    },
    2: {
      DateTime(today.year, today.month, today.day): (done: false, minutes: 15),
      for (var i = 1; i <= 12; i++)
        DateTime(today.year, today.month, today.day - i): (
          done: true,
          minutes: 0,
        ),
    },
  };

  Future<void> pumpHome(
    WidgetTester tester, {
    ThemeData? theme,
    PomodoroController? focus,
    Locale locale = const Locale('id'),
    bool backupDue = false,
    Size size = const Size(780, 2000),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          if (focus != null)
            pomodoroControllerProvider.overrideWith((ref) => focus),
          // Keep asynchronous reads on the same fixture as today's tasks.
          openTasksProvider.overrideWith((ref) => Stream.value(tasks)),
          backupReminderDueProvider.overrideWithValue(backupDue),
          userProfileProvider.overrideWith((ref) => Stream.value(profile)),
          streakStateProvider.overrideWith((ref) => Stream.value(streakState)),
          todayTasksProvider.overrideWith((ref) => Stream.value(tasks)),
          activeHabitsProvider.overrideWith((ref) => Stream.value(habits)),
          habitRecordsProvider.overrideWith((ref) => Stream.value(records)),
          taskSubtasksProvider.overrideWith(
            (ref, id) => Stream.value(const <Subtask>[]),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          theme: theme ?? AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
    // Frame pertama: skeleton. Pump singkat supaya stream provider selesai.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('changing Home numbers use tabular digits ($name)', (
      tester,
    ) async {
      await pumpHome(tester, theme: theme);
      for (final value in [
        '15 hari',
        '620 / 1200 XP · Petarung',
        'Tersisa 2 tugas',
        '1 dari 2',
      ]) {
        final text = tester.widget<Text>(find.text(value));
        expect(
          text.style?.fontFeatures,
          contains(const FontFeature.tabularFigures()),
          reason: value,
        );
      }
    });

    testWidgets('streak metadata stays readable in the $name theme', (
      tester,
    ) async {
      await pumpHome(tester, theme: theme);

      final meta = find.byKey(const Key('home_streak_meta'));
      final fill =
          (tester
                      .widget<Container>(
                        find.byKey(const Key('home_level_card')),
                      )
                      .decoration!
                  as BoxDecoration)
              .color!
              .computeLuminance();
      double contrast(Color color) {
        final other = color.computeLuminance();
        final (hi, lo) = fill > other ? (fill, other) : (other, fill);
        return (hi + 0.05) / (lo + 0.05);
      }

      final label = tester.widget<Text>(
        find.descendant(of: meta, matching: find.byType(Text)),
      );
      final flame = tester.widget<Icon>(
        find.descendant(of: meta, matching: find.byType(Icon)),
      );
      expect(contrast(label.style!.color!), greaterThanOrEqualTo(4.5));
      expect(contrast(flame.color!), greaterThanOrEqualTo(3));
    });
  }

  testWidgets('header board: sapaan, tanggal hari ini, avatar inisial 48dp', (
    tester,
  ) async {
    await pumpHome(tester);

    // "Halo, Faza" tanpa tanda seru (board), Fredoka 28sp.
    final greeting = tester.widget<Text>(find.text('Halo, Faza'));
    expect(greeting.style?.fontSize, 28);
    expect(greeting.style?.color, AppColors.light.ink);

    // Tanggal hari ini mengikuti locale aktif ("Rabu, 29 Oktober").
    final expectedDate = DateFormat(
      'EEEE, d MMMM',
      'id',
    ).format(DateTime.now());
    expect(find.text(expectedDate), findsOneWidget);

    // Avatar kanan: lingkaran 48dp `honeyContainer` berisi inisial nama.
    final avatar = find.byKey(const Key('home_avatar'));
    expect(avatar, findsOneWidget);
    expect(
      tester.widget<Material>(avatar).color,
      AppColors.light.honeyContainer,
    );
    expect(tester.getSize(avatar).width, 48);
    expect(tester.getSize(avatar).height, 48);
    expect(
      find.descendant(of: avatar, matching: find.text('F')),
      findsOneWidget,
    );
  });

  for (final (lang, width, scale) in [
    ('en', 420.0, 1.0),
    ('id', 390.0, 1.0),
    ('id', 320.0, 2.0),
    ('en', 320.0, 2.0),
  ]) {
    testWidgets('Level keeps a compact tappable footer ($lang, $width dp)', (
      tester,
    ) async {
      await pumpHome(
        tester,
        locale: Locale(lang),
        size: Size(width * 2, 1800),
        theme: AppTheme.dark,
        textScale: scale,
      );
      final level = tester.getRect(find.byKey(const Key('home_level_card')));
      final stats = find.text(lang == 'id' ? 'Lihat Statistik' : 'View Stats');
      final target = find
          .ancestor(of: stats, matching: find.byType(InkWell))
          .first;
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
      expect(stats.hitTestable(), findsOneWidget);
      expect(
        level.bottom - tester.getBottomLeft(stats).dy,
        inInclusiveRange(10, 18),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('kartu gamifikasi berlatar primary dengan XP bar honey', (
    tester,
  ) async {
    await pumpHome(tester);

    final card = tester.widget<Container>(
      find.byKey(const Key('home_level_card')),
    );
    final decoration = card.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.light.primary);
    expect(
      (decoration.borderRadius! as BorderRadius).topLeft.x,
      24, // rounded.xl
    );

    expect(find.text('Level 12'), findsOneWidget);
    expect(find.text('15 hari'), findsOneWidget);
    // "620 / 1200 XP · Petarung"
    expect(find.text('620 / 1200 XP · Petarung'), findsOneWidget);

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.minHeight, 8);
    expect(bar.backgroundColor, AppColors.light.xpTrack);
    expect(bar.valueColor?.value, AppColors.light.honey);
  });

  testWidgets('section header menampilkan hitungan di kanan', (tester) async {
    await pumpHome(tester);

    expect(find.text('Tugas Hari Ini'), findsOneWidget);
    expect(find.text('Tersisa 2 tugas'), findsOneWidget);
    expect(find.text('Habits Hari Ini'), findsOneWidget);
    expect(find.text('1 dari 2'), findsOneWidget);
    double top(String key) => tester.getTopLeft(find.byKey(Key(key))).dy;
    expect(top('home_task_card_2'), lessThan(top('home_task_card_1')));
    expect(top('home_habit_card_2'), lessThan(top('home_habit_card_1')));
  });

  testWidgets('item task = kartu per item dengan chip prioritas + jam', (
    tester,
  ) async {
    await pumpHome(tester);

    // Satu kartu per task (bukan satu kartu berdivider).
    expect(find.byKey(const Key('home_task_card_1')), findsOneWidget);
    expect(find.byKey(const Key('home_task_card_2')), findsOneWidget);
    expect(find.byKey(const Key('home_task_card_3')), findsOneWidget);
    expect(find.byType(CompletionCheckbox), findsNWidgets(5));

    // Chip prioritas untuk tiap item + jam / "Tanpa jam".
    expect(find.byType(AppChip), findsNWidgets(3));
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Med'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.text('08.00'), findsOneWidget);
    expect(find.text('13.00'), findsOneWidget);
  });

  testWidgets('item habit menampilkan streak dan progress menit', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.byKey(const Key('home_habit_card_1')), findsOneWidget);
    expect(find.byKey(const Key('home_habit_card_2')), findsOneWidget);
    expect(find.text('23 kali beruntun'), findsOneWidget);
    expect(find.text('12 kali beruntun'), findsOneWidget);
    expect(find.text('15 / 30 mnt'), findsOneWidget);
  });

  testWidgets('Home orders the header, level, tasks, habits and focus', (
    tester,
  ) async {
    await pumpHome(tester);

    double bottom = 0;
    for (final target in [
      find.byKey(const Key('home_avatar')),
      find.byKey(const Key('home_level_card')),
      find.text('Tugas Hari Ini'),
      find.text('Habits Hari Ini'),
      find.byKey(const Key('home_habit_card_1')),
      find.byKey(const Key('home_focus_card')),
    ]) {
      final bounds = tester.getRect(target);
      expect(bounds.top, greaterThanOrEqualTo(bottom));
      bottom = bounds.bottom;
    }
  });

  final card = find.byKey(const Key('home_focus_card'));
  final timer = find.byKey(const Key('home_focus_timer'));
  final action = find.byKey(const Key('home_focus_action'));

  void checkFocusLayout(WidgetTester tester) {
    final clock = find.byKey(const Key('home_focus_clock'));
    expect(find.byIcon(Icons.self_improvement_rounded), findsNothing);
    expect(tester.widget<CustomPaint>(clock).painter, isNotNull);
    expect(tester.getSize(clock).width, greaterThanOrEqualTo(40));
    final bounds = tester.getRect(card);
    final page = tester.getRect(find.byType(CustomScrollView));
    expect(bounds.left, closeTo(page.left + 20, 0.1));
    expect(bounds.right, closeTo(page.right - 20, 0.1));
    var bottom = bounds.top;
    for (final target in [
      clock,
      timer,
      find.byKey(const Key('home_focus_status')),
      action,
    ]) {
      final rect = tester.getRect(find.descendant(of: card, matching: target));
      expect(rect.center.dx, closeTo(bounds.center.dx, 0.5), reason: '$target');
      expect(rect.left, greaterThanOrEqualTo(bounds.left + 16));
      expect(rect.right, lessThanOrEqualTo(bounds.right - 16));
      expect(rect.top, greaterThanOrEqualTo(bottom));
      expect(rect.bottom, lessThanOrEqualTo(bounds.bottom));
      bottom = rect.bottom;
    }
    expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
    expect(action.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  PomodoroController controller(WidgetTester tester) => PomodoroController(
    loadSession: () async => null,
    saveSession: (_) async {},
    finishSession: (_, _) async => throw StateError('Unexpected completion'),
    scheduleCompletionNotification: (_) async {},
    cancelCompletionNotification: () async {},
    now: tester.binding.clock.now,
  );

  testWidgets('idle Home Focus card centers timer status and start action', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('Siap fokus'), findsOneWidget);
    expect(find.text('Mulai Sesi Fokus'), findsOneWidget);
    checkFocusLayout(tester);
  });

  testWidgets(
    'running Home Focus card shows controller remaining time and status',
    (tester) async {
      final focus = controller(tester)..setDurationMinutes(10);
      await pumpHome(tester, focus: focus);
      await focus.start();
      await tester.pump(const Duration(seconds: 83));
      expect(find.text('08:37'), findsOneWidget);
      expect(find.text('Fokus berjalan'), findsOneWidget);
      expect(find.text('Kembali ke Sesi Fokus'), findsOneWidget);
      final width = tester.getSize(timer).width;
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('08:31'), findsOneWidget);
      expect(tester.getSize(timer).width, closeTo(width, 0.1));
    },
  );

  testWidgets(
    'paused Home Focus card shows controller remaining time and status',
    (tester) async {
      final focus = controller(tester)..setDurationMinutes(8);
      await pumpHome(tester, focus: focus);
      await focus.start();
      await tester.pump(const Duration(seconds: 51));
      await focus.pause();
      await tester.pumpAndSettle();
      expect(find.text('07:09'), findsOneWidget);
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('07:09'), findsOneWidget);
      expect(find.text('Dijeda'), findsOneWidget);
      expect(find.text('Kembali ke Sesi Fokus'), findsOneWidget);
    },
  );

  testWidgets('Home opens Pomodoro without starting or resetting the session', (
    tester,
  ) async {
    final focus = controller(tester);
    await pumpHome(tester, focus: focus);
    for (final state in [
      PomodoroSessionStatus.idle,
      PomodoroSessionStatus.running,
      PomodoroSessionStatus.paused,
    ]) {
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      await tester.tap(action);
      await tester.pumpAndSettle();
      final screen = find.byType(PomodoroScreen);
      expect(screen, findsOneWidget);
      expect(focus.isScreenOpen, isTrue);
      expect(focus.status, state);
      if (state == PomodoroSessionStatus.idle) {
        await focus.start();
        await tester.pump(const Duration(seconds: 12));
      } else {
        expect(
          focus.remaining,
          lessThanOrEqualTo(const Duration(minutes: 24, seconds: 48)),
        );
        if (state == PomodoroSessionStatus.running) await focus.pause();
      }
      Navigator.of(tester.element(screen)).pop();
      await tester.pumpAndSettle();
      expect(focus.isScreenOpen, isFalse);
      expect(action.hitTestable(), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    for (final lang in ['id', 'en']) {
      testWidgets(
        '320dp, 200%: Focus and backup reminder ($lang, ${theme.brightness})',
        (tester) async {
          final focus = controller(tester);
          await pumpHome(
            tester,
            theme: theme,
            locale: Locale(lang),
            focus: focus,
            size: const Size(640, 1280),
            textScale: 2,
            backupDue: true,
          );
          final scroll = find.byType(Scrollable).first;
          await tester.scrollUntilVisible(card, 150, scrollable: scroll);
          await tester.pumpAndSettle();
          expect(find.text('25:00'), findsOneWidget);
          expect(
            find.text(lang == 'id' ? 'Siap fokus' : 'Ready to focus'),
            findsOneWidget,
          );
          expect(
            find.text(
              lang == 'id' ? 'Mulai Sesi Fokus' : 'Start Focus Session',
            ),
            findsOneWidget,
          );
          checkFocusLayout(tester);
          final height = tester.getSize(timer).height;
          focus.setDurationMinutes(180);
          await focus.start();
          await tester.pumpAndSettle();
          expect(find.text('180:00'), findsOneWidget);
          expect(
            find.text(lang == 'id' ? 'Fokus berjalan' : 'Focus running'),
            findsOneWidget,
          );
          expect(
            find.text(
              lang == 'id'
                  ? 'Kembali ke Sesi Fokus'
                  : 'Back to Your Focus Session',
            ),
            findsOneWidget,
          );
          checkFocusLayout(tester);
          expect(tester.getSize(timer).height, lessThanOrEqualTo(height + 1));
          await focus.pause();
          await tester.pumpAndSettle();
          expect(find.text(lang == 'id' ? 'Dijeda' : 'Paused'), findsOneWidget);
          checkFocusLayout(tester);
          final backup = find.text(lang == 'id' ? 'Cadangkan' : 'Back Up');
          await tester.scrollUntilVisible(backup, 120, scrollable: scroll);
          await tester.pumpAndSettle();
          expect(backup.hitTestable(), findsOneWidget);
          expect(
            tester.getTopLeft(backup).dy,
            greaterThan(tester.getBottomLeft(card).dy),
          );
        },
      );
    }
  }
}
