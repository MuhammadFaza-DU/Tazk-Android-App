import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/update/update_controller.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/repositories/daily_maintenance_service.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/features/settings/notification_settings_screen.dart';
import 'package:tazk/features/settings/settings_screen.dart';
import 'package:tazk/features/settings/update_check_row.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/notifications/notification_service.dart';
import 'package:tazk/providers/repository_providers.dart';
import 'package:tazk/providers/notification_permission_provider.dart';
import 'package:tazk/providers/exact_alarm_permission_provider.dart';

import '../../support/app_harness.dart';

class _Scheduler extends Fake implements DailyMaintenanceService {
  int calls = 0;

  @override
  Future<void> rescheduleAllReminders() async {
    if (++calls == 1) throw StateError('schedule failed');
  }
}

Future<void> _rejectWrites(AppDatabase db) async {
  await SettingsRepository(db).ensureSettings();
  await db.customStatement('''
    CREATE TRIGGER reject_settings BEFORE UPDATE ON app_settings
    BEGIN SELECT RAISE(ABORT, 'write failed'); END
  ''');
}

void main() {
  testWidgets('each reminder is one named toggle with a tap action', (
    tester,
  ) async {
    final h = await AppHarness.pump(tester, const NotificationSettingsScreen());
    final l = AppLocalizations.of(
      tester.element(find.byType(NotificationSettingsScreen)),
    )!;
    for (final label in [
      l.notifTaskLabel,
      l.notifHabitLabel,
      l.notifStreakWarningLabel,
      l.notifFreezeLabel,
      l.notifFocusSessionLabel,
    ]) {
      final finder = find.bySemanticsLabel(label);
      expect(finder, findsOneWidget);
      final node = tester.getSemantics(finder);
      expect(node.flagsCollection.isToggled, ui.Tristate.isTrue);
      expect(node.getSemanticsData().hasAction(ui.SemanticsAction.tap), isTrue);
      expect(node.rect.height, greaterThanOrEqualTo(48));
      expect(node.hasChildren, isFalse);
    }
    await h.tap(find.text(l.notifFreezeLabel));
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(l.notifFreezeLabel))
          .flagsCollection
          .isToggled,
      ui.Tristate.isFalse,
    );
    await h.close();
  });

  testWidgets(
    'failed write preserves switch, skips schedule; retry reports schedule failure separately',
    (tester) async {
      final scheduler = _Scheduler();
      final h = await AppHarness.pump(
        tester,
        const NotificationSettingsScreen(),
        seed: _rejectWrites,
        overrides: [
          dailyMaintenanceServiceProvider.overrideWithValue(scheduler),
        ],
      );
      final repo = SettingsRepository(h.db);
      await h.tap(find.text('Tugas'));
      expect(
        find.text('Perubahan belum tersimpan. Coba lagi.'),
        findsOneWidget,
      );
      expect((await repo.ensureSettings()).notifyTasks, isTrue);
      expect(scheduler.calls, 0);
      await h.db.customStatement('DROP TRIGGER reject_settings');
      await h.tap(find.text('Tugas'));
      expect((await repo.ensureSettings()).notifyTasks, isFalse);
      expect(
        find.textContaining('Jadwal pengingat belum diperbarui'),
        findsOneWidget,
      );
      expect(scheduler.calls, 1);
      await h.tap(find.text('Tugas'));
      expect(scheduler.calls, 2);
      expect((await repo.ensureSettings()).notifyTasks, isTrue);
      await h.close();
    },
  );

  testWidgets('unknown permissions and failed theme/language changes', (
    tester,
  ) async {
    const channel = MethodChannel('com.tazk.tazk/app_settings');
    const notifications = MethodChannel(
      'dexterous.com/flutter/local_notifications',
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(
      notifications,
      (_) async => throw PlatformException(code: 'unavailable'),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(notifications, null));
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final h = await AppHarness.pump(
      tester,
      const SettingsScreen(),
      seed: _rejectWrites,
      size: const Size(390, 1500),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
      listen: false,
    );
    await container.read(notificationPermissionProvider.notifier).check();
    await container.read(exactAlarmProvider.notifier).check();
    await h.settle();
    expect(find.text('Status belum diketahui'), findsNWidgets(3));
    final repo = SettingsRepository(h.db);
    final before = await repo.ensureSettings();
    for (final label in ['Gelap', 'English']) {
      await h.tap(find.text(label));
      expect(
        find.text('Perubahan belum tersimpan. Coba lagi.'),
        findsOneWidget,
      );
      expect(await repo.ensureSettings(), before);
      await tester.pump(const Duration(seconds: 6));
      await h.settle();
    }
    await h.close();
  });

  testWidgets(
    'a failed Android cancellation keeps the chosen setting and reports the schedule problem',
    (tester) async {
      const channel = MethodChannel(
        'dexterous.com/flutter/local_notifications',
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      var attempts = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'pendingNotificationRequests') {
          return [
            {'id': 200001},
          ];
        }
        if (call.method == 'cancel') {
          attempts++;
          throw PlatformException(code: 'offline');
        }
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final h = await AppHarness.pump(
        tester,
        const NotificationSettingsScreen(),
      );
      await h.tap(find.text('Habit'));
      expect(attempts, 1);
      expect(
        (await SettingsRepository(h.db).ensureSettings()).notifyHabits,
        isFalse,
      );
      expect(
        find.textContaining('Jadwal pengingat belum diperbarui'),
        findsOneWidget,
      );
      expect(find.textContaining('belum tersimpan'), findsNothing);
      await h.close();
    },
  );

  testWidgets('unknown notification permission at startup stays unknown', (
    tester,
  ) async {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final messenger = tester.binding.defaultBinaryMessenger;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final granted = await NotificationService.instance.requestPermission();
    container
        .read(notificationPermissionProvider.notifier)
        .applyRequestResult(granted);
    expect(
      container.read(notificationPermissionProvider).status,
      NotificationPermissionStatus.unknown,
    );
  });

  for (final language in ['id', 'en']) {
    testWidgets(
      'manual result has a local timestamp without motion at 200% ($language)',
      (tester) async {
        final pending = Completer<String>();
        var calls = 0;
        final h = await AppHarness.pump(
          tester,
          const Scaffold(body: SingleChildScrollView(child: UpdateCheckRow())),
          size: const Size(320, 640),
          textScale: 2,
          reduceMotion: true,
          dark: language == 'en',
          language: language,
          overrides: [
            updateControllerProvider.overrideWith(
              () => UpdateController(
                currentVersion: '2.0.0',
                fetch: (_) {
                  calls++;
                  return pending.future;
                },
              ),
            ),
          ],
        );
        expect(calls, 0);
        final label = find.text(
          language == 'id' ? 'Periksa Pembaruan' : 'Check for Updates',
        );
        await h.tap(label);
        await h.tap(label);
        expect(calls, 1);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          find.descendant(
            of: find.byType(UpdateCheckRow),
            matching: find.byType(AnimatedSize),
          ),
          findsNothing,
        );
        pending.complete(
          '{"version":"2.8.0","downloadUrl":"https://tazk-manager-mfdu.vercel.app/#pindah"}',
        );
        await h.settle();
        expect(
          find.textContaining(
            RegExp(r'^(Diperiksa|Checked) .*\d{1,2}[:.]\d{2}'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await h.tap(find.text(language == 'id' ? 'Nanti' : 'Later'));
        expect(find.textContaining('2.8.0'), findsNothing);
        expect(calls, 1);
        await h.close();
      },
    );
  }
}
