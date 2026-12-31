import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('launcher taps reach our own receiver, not a JobScheduler service', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    // Widget taps must be handled by a BroadcastReceiver. The home_widget
    // plugin routes them through a JobIntentService, and JobScheduler holds
    // back jobs for an idle app: taps sat in the queue forever and the widget
    // looked frozen until the app was reopened (docs/LESSONS.md L-005).
    //
    // exported="false" since Strix vuln-0001: every tap arrives as an explicit
    // Intent(context, TazkWidgetTapReceiver) wrapped in PendingIntent, delivered
    // with our own UID, so self-delivery still works while other apps can no
    // longer forge a broadcast to toggle tasks or cancel reminders. Verified on
    // a Galaxy A52 (tap toggles a task both ways with exported="false").
    expect(
      manifest,
      matches(
        RegExp(
          r'<receiver\s+android:name="\.TazkWidgetTapReceiver"\s+android:exported="false">',
          multiLine: true,
        ),
      ),
      reason: 'taps must reach our receiver, and no other app may forge them',
    );
    expect(
      manifest,
      contains('android:name="es.antonborri.home_widget.action.BACKGROUND"'),
    );

    // Regression guard: bringing the plugin's job-based path back would
    // silently reintroduce the frozen-widget bug.
    expect(
      manifest,
      isNot(contains('HomeWidgetBackgroundReceiver')),
      reason:
          'the plugin receiver defers taps to JobScheduler and must stay out',
    );
    expect(
      manifest,
      isNot(contains('HomeWidgetBackgroundService')),
      reason:
          'the plugin service defers taps to JobScheduler and must stay out',
    );
  });

  test(
    'WorkManager auto initializer is disabled for classic RemoteViews widgets',
    () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();

      expect(
        manifest,
        contains('xmlns:tools="http://schemas.android.com/tools"'),
      );
      expect(
        manifest,
        contains('android:name="androidx.startup.InitializationProvider"'),
      );
      expect(
        manifest,
        contains('android:name="androidx.work.WorkManagerInitializer"'),
      );
      expect(manifest, contains('tools:node="remove"'));
    },
  );

  test('calendar widget asks launcher for a compact footprint', () {
    final info = File(
      'android/app/src/main/res/xml/tazk_calendar_tasks_habits_widget_info.xml',
    ).readAsStringSync();

    expect(info, contains('android:minHeight="110dp"'));
    expect(info, contains('android:minResizeHeight="110dp"'));
    expect(info, contains('android:targetCellWidth="4"'));
    expect(info, contains('android:targetCellHeight="2"'));
  });

  test('calendar widget layout renders one week strip, not a month grid', () {
    final layout = File(
      'android/app/src/main/res/layout/widget_calendar_tasks_habits.xml',
    ).readAsStringSync();

    expect(layout, contains('android:id="@+id/calendar_week_strip"'));
    for (var i = 0; i < 7; i++) {
      expect(
        layout,
        contains('android:id="@+id/calendar_day_$i"'),
        reason: 'day cell $i exists',
      );
      expect(
        layout,
        contains('android:id="@+id/calendar_day_${i}_dow"'),
        reason: 'day cell $i has a weekday label',
      );
    }
    expect(layout, isNot(contains('@+id/calendar_day_7"')));
    // One list, so nothing competes with it for room.
    expect('<ListView'.allMatches(layout), hasLength(1));

    final provider = File(
      'android/app/src/main/kotlin/com/tazk/tazk/TazkCalendarTasksHabitsWidgetProvider.kt',
    ).readAsStringSync();
    expect(provider, isNot(contains('R.id.calendar_day_7')));
  });

  test('calendar widget chrome leaves room for list rows', () {
    final layout = File(
      'android/app/src/main/res/layout/widget_calendar_tasks_habits.xml',
    ).readAsStringSync();
    int dp(String pattern) =>
        int.parse(RegExp(pattern).firstMatch(layout)!.group(1)!);

    final header = dp(
      r'android:layout_height="(\d+)dp"\s+android:orientation="horizontal"',
    );
    final strip = dp(
      r'@\+id/calendar_week_strip"[^>]*android:layout_height="(\d+)dp"',
    );
    final padding =
        dp(r'android:paddingTop="(\d+)dp"') +
        dp(r'android:paddingBottom="(\d+)dp"');
    expect(header, greaterThanOrEqualTo(48));
    expect(strip, greaterThanOrEqualTo(48));
    // Leave two compact rows in 180dp, including the outer padding.
    expect(header + strip + padding, lessThanOrEqualTo(100));
  });

  test('the date in the calendar widget opens the app', () {
    final provider = File(
      'android/app/src/main/kotlin/com/tazk/tazk/TazkCalendarTasksHabitsWidgetProvider.kt',
    ).readAsStringSync();
    expect(
      provider,
      contains(
        'setOnClickPendingIntent(R.id.calendar_header, openApp(context))',
      ),
    );
  });

  test('home widget background callback registers plugins in its isolate', () {
    final callback = File('lib/widgets/home_widget_callback.dart')
        .readAsStringSync();

    expect(callback, contains('DartPluginRegistrant.ensureInitialized();'));
  });

  test('the callback knows every address the widgets send', () {
    final callback = File('lib/widgets/home_widget_callback.dart')
        .readAsStringSync();
    for (final host in ['refresh', 'calendar', 'task', 'habit']) {
      expect(callback, contains("case '$host'"));
    }
  });
}
