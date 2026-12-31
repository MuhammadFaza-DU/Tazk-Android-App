import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/backup_repository.dart';
import 'package:tazk/data/repositories/daily_maintenance_service.dart';
import 'package:tazk/data/repositories/focus_repository.dart';
import 'package:tazk/data/repositories/gamification_repository.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/data/repositories/task_repository.dart';
import 'package:tazk/features/settings/backup_io.dart';
import 'package:tazk/features/pomodoro/pomodoro_controller.dart';
import 'package:tazk/features/settings/backup_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/home_widget_provider.dart';
import 'package:tazk/providers/repository_providers.dart';
import 'package:tazk/widgets/home_widget_service.dart';
import 'package:tazk/widgets/widget_push_gate.dart';

import '../../support/app_harness.dart';

/// Pengganti `PlatformBackupIo`: mencatat payload ekspor dan mengembalikan teks
/// pilihan impor tanpa menyentuh berbagi/pemilih file OS.
class _FakeBackupIo implements BackupIo {
  _FakeBackupIo();

  String? pickResult;
  Object? pickError;
  Object? shareError;
  ShareResultStatus shareResult = ShareResultStatus.success;
  String? sharedJson;
  String? sharedFileName;
  int shareCalls = 0;
  int pickCalls = 0;

  @override
  Future<ShareResultStatus> shareJson(String json, String fileName) async {
    shareCalls += 1;
    if (shareError case final error?) throw error;
    sharedJson = json;
    sharedFileName = fileName;
    return shareResult;
  }

  @override
  Future<String?> pickJson() async {
    pickCalls += 1;
    if (pickError case final error?) throw error;
    return pickResult;
  }
}

/// Launcher tidak punya widget di test: pintu push langsung selesai, tanpa
/// MethodChannel dan tanpa timer timeout yang menahan penyegaran.
class _NoWidgetGate extends WidgetPushGate {
  @override
  Future<Set<String>> mountedProviders() async => const <String>{};
}

/// Mencatat penyegaran widget tanpa menyentuh platform.
class _RecordingWidgets extends HomeWidgetService {
  // Super parameter tak bisa dipakai: parameter superclass privat (`_db`).
  // ignore: use_super_parameters
  _RecordingWidgets(AppDatabase database, SettingsRepository settingsRepo)
    : super(database, settingsRepo, gate: _NoWidgetGate());

  int refreshCalls = 0;
  bool failRefresh = false;

  @override
  Future<void> refreshAll() async {
    refreshCalls += 1;
    if (failRefresh) throw StateError('push failed');
  }
}

/// Mencatat penjadwalan ulang pengingat tanpa menyentuh plugin notifikasi.
class _RecordingMaintenance extends DailyMaintenanceService {
  _RecordingMaintenance({
    required TaskRepository tasks,
    required HabitRepository habits,
    required GamificationRepository gamification,
    required HomeWidgetService widget,
  }) : super(tasks, habits, gamification, widget);

  int rescheduleCalls = 0;

  /// Saat true, penjadwalan melempar: membuktikan penyegaran widget tetap jalan
  /// walau langkah pertama gagal.
  bool failReschedule = false;

  @override
  Future<void> rescheduleAfterRestore() async {
    rescheduleCalls += 1;
    if (failReschedule) throw StateError('reminder plugin unavailable');
  }
}

/// Layar yang sudah terpasang plus pengintip efek sampingnya.
class _Screen {
  _Screen(this.db, this.maintenance, this.widgets);

  final AppDatabase db;
  final _RecordingMaintenance maintenance;
  final _RecordingWidgets widgets;
}

/// Menyiapkan layar dengan DB memori sungguhan (lewat `backupRepositoryProvider`
/// asli) dan [BackupIo] palsu. Kirim [existing] untuk memakai DB yang sama
/// setelah isinya diubah.
Future<_Screen> _pumpScreen(
  WidgetTester tester,
  _FakeBackupIo io, {
  AppDatabase? existing,
}) async {
  tester.view.physicalSize = const Size(1170, 2532); // 390×844 dp
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final db = existing ?? AppDatabase.forTesting(NativeDatabase.memory());
  if (existing == null) addTearDown(db.close);

  final settings = SettingsRepository(db);
  final widgets = _RecordingWidgets(db, settings);
  final notifications = NotificationService.instance;
  final gamification = GamificationRepository(
    db,
    notifications,
    settings,
    widgets,
  );
  final tasks = TaskRepository(
    db,
    gamification,
    notifications,
    settings,
    widgets,
  );
  final habits = HabitRepository(
    db,
    gamification,
    notifications,
    settings,
    widgets,
  );
  final maintenance = _RecordingMaintenance(
    tasks: tasks,
    habits: habits,
    gamification: gamification,
    widget: widgets,
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        homeWidgetServiceProvider.overrideWith((ref) => widgets),
        dailyMaintenanceServiceProvider.overrideWith((ref) => maintenance),
      ],
      child: MaterialApp(
        locale: const Locale('id'),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BackupScreen(io: io),
      ),
    ),
  );
  await tester.pump();
  return _Screen(db, maintenance, widgets);
}

/// Lepas tree supaya stream Drift berhenti sebelum cek pending-timer binding.
Future<void> _disposeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

Future<void> _insertTask(AppDatabase db, String title) async {
  await db
      .into(db.tasks)
      .insert(
        TasksCompanion.insert(
          title: title,
          date: DateTime(2026, 11, 2, 9),
          priority: TaskPriority.medium,
        ),
      );
}

Future<List<String>> _taskTitles(AppDatabase db) async {
  final rows = await db.select(db.tasks).get();
  return [for (final row in rows) row.title];
}

void main() {
  test('overwrite rejects new starts, session loads, undo and reentry until unlocked', () async {
    final gate = Completer<void>();
    var loads = 0;
    final focus = PomodoroController(
      loadSession: () async {
        loads++;
        return null;
      },
      saveSession: (_) async {},
      finishSession: (_, _) async => throw StateError('unexpected finish'),
      scheduleCompletionNotification: (_) async {},
      cancelCompletionNotification: () async {},
    );
    addTearDown(focus.dispose);
    await focus.start();
    final undo = focus.stop()!;
    expect(focus.blocksBackupRestore, isTrue);
    await Future<void>.delayed(Duration.zero);
    final restore = focus.runBackupRestore(() => gate.future);
    expect(focus.blocksBackupRestore, isTrue);
    await focus.start();
    await focus.restore();
    await undo();
    expect(loads, 0);
    expect(focus.status, PomodoroSessionStatus.idle);
    expect(
      await focus.runBackupRestore(() async => fail('nested restore')),
      isFalse,
    );
    gate.complete();
    expect(await restore, isTrue);
    await undo();
    expect(focus.status, PomodoroSessionStatus.idle);
    expect(focus.blocksBackupRestore, isFalse);
    await focus.start();
    expect(focus.status, PomodoroSessionStatus.running);
  });

  for (final fail in [false, true]) {
    testWidgets(
      'overwrite locks focus; undo and selection survive only rollback ($fail)',
      (tester) async {
        final io = _FakeBackupIo();
        final screen = await _pumpScreen(tester, io);
        final db = screen.db;
        await db
            .into(db.habits)
            .insert(
              HabitsCompanion.insert(
                name: 'Imported',
                frequency: HabitFrequency.daily,
                hasProgress: const Value(true),
                targetMinutes: const Value(10),
              ),
            );
        io.pickResult = await BackupRepository(db).exportBackupJson();
        await db.customStatement("UPDATE habits SET name='Local'");
        final old = await db.select(db.habits).getSingle();
        final focus = ProviderScope.containerOf(
          tester.element(find.byType(BackupScreen)),
          listen: false,
        ).read(pomodoroControllerProvider);
        focus
          ..setHabitMode(true)
          ..selectHabit(old);
        await focus.start();
        final undo = focus.stop()!;
        await tester.pumpAndSettle();
        if (fail) {
          await db.customStatement(
            "CREATE TRIGGER deny BEFORE INSERT ON habits BEGIN SELECT RAISE(ABORT,'full'); END",
          );
        }
        await tester.tap(find.byKey(backupImportButtonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(backupConfirmActionKey));
        await tester.pumpAndSettle();
        final current = await db.select(db.habits).getSingle();
        expect(current.id, old.id);
        expect(current.name, fail ? 'Local' : 'Imported');
        expect(focus.selectedHabit, fail ? old : null);
        await undo();
        expect(
          focus.status,
          fail ? PomodoroSessionStatus.running : PomodoroSessionStatus.idle,
        );
        if (!fail) {
          await focus.start();
          expect(focus.status, PomodoroSessionStatus.idle);
          expect(await db.select(db.habitLogs).get(), isEmpty);
          focus.selectHabit(current);
          await focus.start();
          expect(focus.selectedHabit!.name, 'Imported');
          expect(focus.status, PomodoroSessionStatus.running);
        }
        focus.stop();
        await tester.pumpAndSettle();
        await _disposeScreen(tester);
      },
    );
  }

  testWidgets(
    'unknown share result never claims success or postpones the reminder',
    (tester) async {
      final io = _FakeBackupIo()..shareResult = ShareResultStatus.unavailable;
      final screen = await _pumpScreen(tester, io);
      await tester.tap(find.byKey(backupExportButtonKey));
      await tester.pumpAndSettle();
      expect(find.textContaining('belum bisa memastikan'), findsOneWidget);
      expect(find.textContaining('Pastikan aplikasi penerima'), findsNothing);
      expect(await screen.db.select(screen.db.appSettings).get(), isEmpty);
      await _disposeScreen(tester);
    },
  );
  for (final stage in [
    'running',
    'paused',
    'finishing',
    'loading',
    'after confirmation',
  ]) {
    testWidgets('restore blocks $stage focus even with a reused habit ID', (
      tester,
    ) async {
      final gate = Completer<void>();
      var now = testNow;
      late ActiveFocus session;
      late AppDatabase db;
      final focus = PomodoroController(
        now: () => now,
        loadSession: () async {
          await gate.future;
          return session;
        },
        saveSession: (_) async {},
        finishSession: (old, end) async {
          await gate.future;
          await db
              .into(db.habitLogs)
              .insert(
                HabitLogsCompanion.insert(
                  habitId: old.habit!.id,
                  date: testToday,
                  progressMinutes: Value(old.minutes),
                ),
              );
          return (
            minutes: old.minutes,
            habitName: old.habit!.name,
            minutesLeft: 0,
          );
        },
        scheduleCompletionNotification: (_) async {},
        cancelCompletionNotification: () async {},
      );
      final io = _FakeBackupIo();
      final app = await AppHarness.pump(
        tester,
        BackupScreen(io: io),
        overrides: [pomodoroControllerProvider.overrideWith((ref) => focus)],
      );
      db = app.db;
      await db
          .into(db.habits)
          .insert(
            HabitsCompanion.insert(
              name: 'Imported',
              frequency: HabitFrequency.daily,
              hasProgress: const Value(true),
              targetMinutes: const Value(5),
            ),
          );
      io.pickResult = await BackupRepository(db).exportBackupJson();
      await db.customStatement("UPDATE habits SET name='Local'");
      final habit = await db.select(db.habits).getSingle();
      session = ActiveFocus(
        minutes: 5,
        left: const Duration(minutes: 5),
        habit: habit,
      );
      focus
        ..setHabitMode(true)
        ..selectHabit(habit);
      Future<void>? pending;
      if (stage == 'loading') {
        pending = focus.restore();
      } else if (stage != 'after confirmation') {
        await focus.start();
        if (stage == 'paused') await focus.pause();
        if (stage == 'finishing') {
          now = now.add(const Duration(minutes: 6));
          pending = focus.catchUp();
          await tester.pump();
          expect(focus.isEditable, isTrue);
        }
      }
      await app.tap(find.byKey(backupImportButtonKey));
      if (stage == 'after confirmation') {
        await focus.start();
        await app.tap(find.byKey(backupConfirmActionKey));
      }
      final blocked =
          find.byKey(backupConfirmActionKey).evaluate().isEmpty &&
          find.textContaining('hentikan sesi fokus').evaluate().isNotEmpty;
      gate.complete();
      await tester.pump();
      await pending;
      await app.settle();
      final name = (await db.select(db.habits).getSingle()).name;
      final logs = await db.select(db.habitLogs).get();
      focus.stop();
      await app.close();
      expect(blocked, isTrue);
      expect(name, 'Local');
      expect(logs, hasLength(stage == 'finishing' ? 1 : 0));
    });
  }

  testWidgets(
    'failed database write keeps local data and skips refresh until confirmed again',
    (tester) async {
      final io = _FakeBackupIo();
      final screen = await _pumpScreen(tester, io);
      final db = screen.db;
      await _insertTask(db, 'Backup');
      io.pickResult = await BackupRepository(db).exportBackupJson();
      await db.customStatement("UPDATE tasks SET title = 'Local'");
      await db.customStatement(
        "CREATE TRIGGER reject BEFORE INSERT ON tasks BEGIN SELECT RAISE(ABORT, 'full'); END",
      );
      Future<void> confirm() async {
        await tester.tap(find.byKey(backupImportButtonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(backupConfirmActionKey));
        await tester.pumpAndSettle();
      }

      await confirm();
      expect(find.textContaining('Data sebelumnya tetap utuh'), findsOneWidget);
      expect(await _taskTitles(db), ['Local']);
      expect(screen.maintenance.rescheduleCalls, 0);
      expect(screen.widgets.refreshCalls, 0);
      await db.customStatement('DROP TRIGGER reject');
      await confirm();
      expect(await _taskTitles(db), ['Backup']);
      expect(screen.maintenance.rescheduleCalls, 1);
      expect(screen.widgets.refreshCalls, 1);
      await _disposeScreen(tester);
    },
  );

  testWidgets(
    'Android reminder failure after restore offers retry without reimport',
    (tester) async {
      const channel = MethodChannel(
        'dexterous.com/flutter/local_notifications',
      );
      const timezone = MethodChannel('flutter_timezone');
      final messenger = tester.binding.defaultBinaryMessenger;
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      messenger.setMockMethodCallHandler(
        timezone,
        (_) async => {'identifier': 'Asia/Jakarta'},
      );
      final pending = <int>{
        100099,
        NotificationService.streakWarningNotificationId,
        NotificationService.focusSessionNotificationId,
      };
      var reject = true;
      var rejectStreak = true;
      var attempts = 0;
      var streakAttempts = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'initialize':
          case 'canScheduleExactNotifications':
            return true;
          case 'pendingNotificationRequests':
            return [
              for (final id in pending) {'id': id},
            ];
          case 'cancel':
            if ((call.arguments as Map)['id'] ==
                NotificationService.streakWarningNotificationId) {
              streakAttempts++;
              if (rejectStreak) {
                throw PlatformException(code: 'streak-unavailable');
              }
            }
            pending.remove((call.arguments as Map)['id']);
          case 'zonedSchedule':
            attempts++;
            if (reject) throw PlatformException(code: 'unavailable');
            pending.add((call.arguments as Map)['id'] as int);
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        messenger.setMockMethodCallHandler(timezone, null);
      });
      await NotificationService.instance.initialize();
      final io = _FakeBackupIo();
      final app = await AppHarness.pump(tester, BackupScreen(io: io));
      var widgetWrites = 0;
      messenger.setMockMethodCallHandler(const MethodChannel('home_widget'), (
        call,
      ) async {
        if (call.method == 'saveWidgetData') widgetWrites++;
        return true;
      });
      final db = app.db;
      await db
          .into(db.appSettings)
          .insert(
            const AppSettingsCompanion(notifyStreakWarning: Value(false)),
          );
      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              title: 'Reminder',
              date: DateTime.now().add(const Duration(days: 2)),
              priority: TaskPriority.high,
            ),
          );
      io.pickResult = await BackupRepository(db).exportBackupJson();
      await db.delete(db.tasks).go();
      await db
          .update(db.appSettings)
          .write(const AppSettingsCompanion(notifyStreakWarning: Value(true)));
      await app.tap(find.byKey(backupImportButtonKey));
      await app.tap(find.byKey(backupConfirmActionKey));
      expect(await _taskTitles(db), ['Reminder']);
      expect(attempts, 1);
      expect(find.textContaining('belum diperbarui'), findsOneWidget);
      expect(streakAttempts, 1);
      expect(pending, {
        NotificationService.focusSessionNotificationId,
        NotificationService.streakWarningNotificationId,
      });
      final writesAfterRestore = widgetWrites;
      expect(writesAfterRestore, greaterThan(0));
      await db.customStatement("UPDATE tasks SET title = 'Edited'");
      reject = false;
      await app.tap(find.text('Coba Lagi'));
      expect(attempts, 2);
      expect(streakAttempts, 2);
      expect(find.textContaining('belum diperbarui'), findsOneWidget);
      expect(
        pending,
        contains(NotificationService.streakWarningNotificationId),
      );
      rejectStreak = false;
      await app.tap(find.text('Coba Lagi'));
      expect(attempts, 3);
      expect(streakAttempts, 3);
      expect(widgetWrites, writesAfterRestore);
      expect(pending, {100001, NotificationService.focusSessionNotificationId});
      expect(io.pickCalls, 1);
      expect(await _taskTitles(db), ['Edited']);
      expect(find.textContaining('sudah diperbarui'), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('read, format and share failures have distinct outcomes', (
    tester,
  ) async {
    final io = _FakeBackupIo()..pickError = StateError('unreadable');
    final h = await AppHarness.pump(tester, BackupScreen(io: io));
    await h.tap(find.byKey(backupImportButtonKey));
    expect(find.textContaining('tidak bisa dibaca'), findsOneWidget);
    io.pickError = const FormatException();
    await h.tap(find.byKey(backupImportButtonKey));
    expect(find.textContaining('format JSON'), findsOneWidget);
    io.shareError = StateError('share failed');
    await h.tap(find.byKey(backupExportButtonKey));
    expect(find.textContaining('gagal dibagikan'), findsOneWidget);
    expect(await h.db.select(h.db.appSettings).get(), isEmpty);
    await h.close();
  });

  testWidgets('retry widget push only, preserving edits after restore', (
    tester,
  ) async {
    final io = _FakeBackupIo();
    final screen = await _pumpScreen(tester, io);
    screen.widgets.failRefresh = true;
    io.pickResult = await BackupRepository(screen.db).exportBackupJson();
    await tester.tap(find.byKey(backupImportButtonKey));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dibuat:'), findsOneWidget);
    await tester.tap(find.byKey(backupConfirmActionKey));
    await tester.pumpAndSettle();
    expect(find.textContaining('belum diperbarui'), findsOneWidget);
    await _insertTask(screen.db, 'After');
    screen.widgets.failRefresh = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(screen.widgets.refreshCalls, 2);
    expect(screen.maintenance.rescheduleCalls, 1);
    expect(await _taskTitles(screen.db), ['After']);
    await _disposeScreen(tester);
  });
  testWidgets('oversized Tazk export never reaches the share sheet', (
    tester,
  ) async {
    final io = _FakeBackupIo();
    final h = await AppHarness.pump(tester, BackupScreen(io: io));
    final title = 'é' * 8192;
    await h.db.batch((batch) {
      for (var i = 0; i < 640; i++) {
        batch.insert(
          h.db.tasks,
          TasksCompanion.insert(
            title: title,
            date: testToday,
            priority: TaskPriority.medium,
          ),
        );
      }
    });
    await h.tap(find.byKey(backupExportButtonKey));
    expect(io.shareCalls, 0);
    expect(find.textContaining('10 MiB'), findsOneWidget);
    expect(await h.db.select(h.db.appSettings).get(), isEmpty);
    await h.close();
  });

  testWidgets(
    'foreign version, oversized input and invalid rows never ask to overwrite',
    (tester) async {
      final io = _FakeBackupIo();
      final h = await AppHarness.pump(tester, BackupScreen(io: io));
      await _insertTask(h.db, 'Keep');
      const data = {
        'tasks': [
          {'id': 1},
        ],
      };
      for (final (input, message) in [
        ('{"version":42}', 'versi cadangan'),
        ('[]', 'format JSON'),
        (' ' * (kMaxBackupBytes + 1), 'maksimal 10 MiB'),
        (
          jsonEncode({
            'version': 1,
            'data': data,
            'checksum': BackupRepository.checksumOf(data),
          }),
          'rusak',
        ),
      ]) {
        io.pickResult = input;
        await h.tap(find.byKey(backupImportButtonKey));
        expect(find.byKey(backupConfirmActionKey), findsNothing);
        expect(find.textContaining(message), findsOneWidget);
        expect(await _taskTitles(h.db), ['Keep']);
      }
      await h.close();
    },
  );

  for (final lang in ['id', 'en']) {
    testWidgets('backup confirmation remains usable at 200%, $lang', (
      tester,
    ) async {
      final io = _FakeBackupIo();
      final h = await AppHarness.pump(
        tester,
        BackupScreen(io: io),
        size: const Size(320, 640),
        textScale: 2,
        language: lang,
        dark: lang == 'en',
        reduceMotion: true,
      );
      await _insertTask(h.db, 'Long name ' * 100);
      io.pickResult = await BackupRepository(h.db).exportBackupJson();
      await tester.scrollUntilVisible(find.byKey(backupImportButtonKey), 240);
      await h.tap(find.byKey(backupImportButtonKey));
      expect(
        find.textContaining(lang == 'id' ? 'Tugas: 1' : 'Tasks: 1'),
        findsOneWidget,
      );
      expect(
        find.textContaining(lang == 'id' ? 'Versi: 1' : 'Version: 1'),
        findsOneWidget,
      );
      final confirm = find.byKey(backupConfirmActionKey);
      await tester.ensureVisible(confirm);
      expect(tester.getSize(confirm).height, greaterThanOrEqualTo(48));
      expect(confirm.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await h.close();
    });
  }

  group('BackupScreen — ekspor', () {
    testWidgets('menampilkan aksi ekspor dan pulihkan', (tester) async {
      await _pumpScreen(tester, _FakeBackupIo());

      expect(find.text('Ekspor Data'), findsOneWidget);
      expect(find.text('Pulihkan Data'), findsOneWidget);
      expect(
        find.textContaining('data pribadi dan catatan uang'),
        findsOneWidget,
      );

      await _disposeScreen(tester);
    });

    testWidgets('tap ekspor mengirim JSON versi 1 berchecksum lewat io', (
      tester,
    ) async {
      final io = _FakeBackupIo();
      final screen = await _pumpScreen(tester, io);
      await _insertTask(screen.db, 'Laporan bulanan');

      await tester.tap(find.byKey(backupExportButtonKey));
      await tester.pumpAndSettle();

      expect(io.shareCalls, 1);
      final payload = jsonDecode(io.sharedJson!) as Map<String, dynamic>;
      expect(payload['version'], 1);
      expect(payload['checksum'], isA<String>());
      expect((payload['checksum'] as String).length, 64);
      expect(io.sharedFileName, matches(r'^tazk-backup-\d{8}-\d{4}\.json$'));
      expect(find.textContaining('Pastikan aplikasi penerima'), findsOneWidget);
      final remindAt =
          (await screen.db.select(screen.db.appSettings).getSingle())
              .backupRemindAt!;
      expect(
        remindAt.difference(DateTime.now()).inDays,
        inInclusiveRange(29, 30),
      );

      await _disposeScreen(tester);
    });

    testWidgets(
      'closing the share sheet does not claim the backup was shared',
      (tester) async {
        final io = _FakeBackupIo()..shareResult = ShareResultStatus.dismissed;
        final screen = await _pumpScreen(tester, io);

        await tester.tap(find.byKey(backupExportButtonKey));
        await tester.pumpAndSettle();

        expect(io.shareCalls, 1);
        expect(find.textContaining('belum bisa memastikan'), findsNothing);
        expect(find.textContaining('Pastikan aplikasi penerima'), findsNothing);
        final settings = await screen.db.select(screen.db.appSettings).get();
        expect(settings.where((row) => row.backupRemindAt != null), isEmpty);

        await _disposeScreen(tester);
      },
    );
  });

  group('BackupScreen — impor', () {
    testWidgets('cadangan lama memperingatkan bahwa catatan uang akan hilang', (
      tester,
    ) async {
      const data = {'tasks': <Object>[]};
      final io = _FakeBackupIo()
        ..pickResult = jsonEncode({
          'version': 1,
          'checksum': BackupRepository.checksumOf(data),
          'data': data,
        });
      final screen = await _pumpScreen(tester, io);
      await screen.db
          .into(screen.db.moneyEntries)
          .insert(
            MoneyEntriesCompanion.insert(
              category: 'makan',
              isIncome: false,
              amount: 15000,
              occurredAt: DateTime(2026, 12, 27),
            ),
          );

      await tester.tap(find.byKey(backupImportButtonKey));
      await tester.pumpAndSettle();
      expect(find.textContaining('semua catatan uang'), findsOneWidget);
      expect(
        find.textContaining('Tanggal pembuatan tidak tersedia'),
        findsOneWidget,
      );

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(
        await screen.db.select(screen.db.moneyEntries).get(),
        hasLength(1),
      );

      await _disposeScreen(tester);
    });

    testWidgets('konfirmasi memulihkan isi file dan menyegarkan data', (
      tester,
    ) async {
      final io = _FakeBackupIo();
      final first = await _pumpScreen(tester, io);
      await _insertTask(first.db, 'Tugas lama');
      final validJson = await BackupRepository(first.db).exportBackupJson();

      await first.db.delete(first.db.tasks).go();
      await _insertTask(first.db, 'Tugas baru');
      expect(await _taskTitles(first.db), ['Tugas baru']);

      io.pickResult = validJson;
      final screen = await _pumpScreen(tester, io, existing: first.db);

      await tester.tap(find.byKey(backupImportButtonKey));
      await tester.pumpAndSettle();

      // Konfirmasi destruktif dulu, bukan langsung menimpa.
      expect(find.text('Timpa Data Lokal?'), findsOneWidget);
      expect(
        find.textContaining('Tindakan ini tidak bisa dibatalkan.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(backupConfirmActionKey));
      await tester.pumpAndSettle();

      expect(await _taskTitles(first.db), ['Tugas lama']);
      expect(find.text('Data berhasil dipulihkan.'), findsOneWidget);
      expect(io.pickCalls, 1);
      // Kedua efek samping sukses harus jalan, bukan cuma yang pertama.
      expect(screen.maintenance.rescheduleCalls, 1);
      expect(screen.widgets.refreshCalls, 1);

      await _disposeScreen(tester);
    });

    testWidgets('pengingat gagal tidak melewati penyegaran widget', (
      tester,
    ) async {
      final io = _FakeBackupIo();
      final first = await _pumpScreen(tester, io);
      await _insertTask(first.db, 'Tugas lama');
      io.pickResult = await BackupRepository(first.db).exportBackupJson();
      await first.db.delete(first.db.tasks).go();

      final screen = await _pumpScreen(tester, io, existing: first.db);
      screen.maintenance.failReschedule = true;

      await tester.tap(find.byKey(backupImportButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(backupConfirmActionKey));
      await tester.pumpAndSettle();

      expect(await _taskTitles(first.db), ['Tugas lama']);
      expect(screen.maintenance.rescheduleCalls, 1);
      expect(screen.widgets.refreshCalls, 1);
      expect(find.textContaining('belum diperbarui'), findsOneWidget);
      await tester.pump();
      await _insertTask(first.db, 'New');
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();
      expect(screen.maintenance.rescheduleCalls, 2);
      expect(screen.widgets.refreshCalls, 1);
      screen.maintenance.failReschedule = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();
      expect(screen.maintenance.rescheduleCalls, 3);
      expect(screen.widgets.refreshCalls, 1);
      expect(io.pickCalls, 1);
      expect(await _taskTitles(first.db), ['Tugas lama', 'New']);
      expect(find.textContaining('belum diperbarui'), findsNothing);

      await _disposeScreen(tester);
    });

    testWidgets('file rusak memberi pesan galat tanpa mengubah data', (
      tester,
    ) async {
      final io = _FakeBackupIo();
      final screen = await _pumpScreen(tester, io);
      await _insertTask(screen.db, 'Tugas tetap');
      final validJson = await BackupRepository(screen.db).exportBackupJson();
      io.pickResult = validJson.replaceFirst('Tugas tetap', 'Tugas diubah');

      await _pumpScreen(tester, io, existing: screen.db);

      await tester.tap(find.byKey(backupImportButtonKey));
      await tester.pumpAndSettle();
      expect(find.byKey(backupConfirmActionKey), findsNothing);
      expect(find.textContaining('rusak'), findsOneWidget);
      expect(await _taskTitles(screen.db), ['Tugas tetap']);

      await _disposeScreen(tester);
    });

    testWidgets('backup berawalan BOM tetap bisa dipulihkan', (tester) async {
      final io = _FakeBackupIo();
      final first = await _pumpScreen(tester, io);
      await _insertTask(first.db, 'Tugas lama');
      io.pickResult =
          '\uFEFF${await BackupRepository(first.db).exportBackupJson()}';
      await first.db.delete(first.db.tasks).go();

      await _pumpScreen(tester, io, existing: first.db);

      await tester.tap(find.byKey(backupImportButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(backupConfirmActionKey));
      await tester.pumpAndSettle();

      expect(await _taskTitles(first.db), ['Tugas lama']);
      expect(find.text('Data berhasil dipulihkan.'), findsOneWidget);

      await _disposeScreen(tester);
    });

    testWidgets('batal di dialog konfirmasi tidak mengimpor apa pun', (
      tester,
    ) async {
      final io = _FakeBackupIo();
      final first = await _pumpScreen(tester, io);
      await _insertTask(first.db, 'Tugas tetap');
      io.pickResult = await BackupRepository(first.db).exportBackupJson();

      await _pumpScreen(tester, io, existing: first.db);

      await tester.tap(find.byKey(backupImportButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(find.text('Timpa Data Lokal?'), findsNothing);
      expect(find.text('Data berhasil dipulihkan.'), findsNothing);
      expect(await _taskTitles(first.db), ['Tugas tetap']);

      await _disposeScreen(tester);
    });

    testWidgets('pemilih file dibatalkan tidak memunculkan dialog', (
      tester,
    ) async {
      final io = _FakeBackupIo();
      await _pumpScreen(tester, io);

      await tester.tap(find.byKey(backupImportButtonKey));
      await tester.pumpAndSettle();

      expect(io.pickCalls, 1);
      expect(find.text('Timpa Data Lokal?'), findsNothing);

      await _disposeScreen(tester);
    });
  });
}
