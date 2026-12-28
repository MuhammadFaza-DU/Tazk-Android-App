import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/widgets/home_widget_service.dart';
import 'package:tazk/widgets/widget_push_gate.dart';

/// After a restart the launcher draws `initialLayout` until the app answers,
/// then shows the list's empty view until the list service connects. Both used
/// to look like a day without any tasks.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const res = 'android/app/src/main/res';
  const kotlinDir = 'android/app/src/main/kotlin/com/tazk/tazk';

  test('every widget starts on a loading layout', () {
    final infos = Directory('$res/xml')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('_widget_info.xml'));
    expect(infos, hasLength(6));
    for (final info in infos) {
      final name = RegExp(r'android:initialLayout="@layout/(\w+)"')
          .firstMatch(info.readAsStringSync())![1]!;
      expect(name, startsWith('widget_loading'), reason: info.path);
      final layout = File('$res/layout/$name.xml').readAsStringSync();
      expect(layout, contains('<ProgressBar'));
      expect(layout, contains('@string/widget_loading'));
      // The calendar never carries the mascot.
      expect(
        layout.contains('mascot'),
        !info.path.contains('calendar'),
        reason: info.path,
      );
    }
  });

  test('a list that has rows says it is loading, not that it is empty', () {
    final source = File('$kotlinDir/WidgetList.kt').readAsStringSync();
    expect(source, contains('R.string.widget_loading'));
    expect(source, contains('R.id.widget_spinner'));
    expect(
      File('$kotlinDir/TazkRemoteViewsFactory.kt').readAsStringSync(),
      contains('R.layout.widget_item_loading'),
    );
  });

  test('every widget asks for data when it has none or an old one', () {
    for (final name in [
      'WidgetList',
      'TazkCalendarTasksHabitsWidgetProvider',
      'TazkStreakWidgetProvider',
      'TazkMoneyWidgetProvider',
    ]) {
      expect(
        File('$kotlinDir/$name.kt').readAsStringSync(),
        contains('refreshIfOutdated(context, widgetData, '),
        reason: name,
      );
    }
    expect(
      File('lib/widgets/home_widget_callback.dart').readAsStringSync(),
      contains("case 'refresh':"),
    );
  });

  group('pushes', () {
    late AppDatabase db;
    late SettingsRepository settings;
    late Map<String, Object?> saved;
    late Completer<void> listWritten;

    setUp(() {
      listWritten = Completer<void>();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      settings = SettingsRepository(db);
      saved = {};
      final messenger = TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger;
      const channel = MethodChannel('home_widget');
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'saveWidgetData') {
          final args = (call.arguments as Map).cast<String, Object?>();
          saved[args['id'] as String] = args['data'];
          if (args['id'] == 'tazk_list_today' && !listWritten.isCompleted) {
            listWritten.complete();
            // Long enough for the test to write in the middle of this push.
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
        }
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    });
    tearDown(() => db.close());

    test('carry the day they were made for and the loading text', () async {
      final service = HomeWidgetService(db, settings, gate: _Gate());
      final now = DateTime.now();
      await service.refreshAll();
      expect(
        saved['tazk_widget_day'],
        now.year * 10000 + now.month * 100 + now.day,
      );
      expect(saved['tazk_widget_loading'], 'Memuat…');
    });

    test('include a task added while the previous push was running', () async {
      final service = HomeWidgetService(db, settings, gate: _Gate());
      final first = service.refreshAll();
      // The rows of the first push are read by the time it writes the list.
      await listWritten.future;
      expect(saved['tazk_list_today'], isNot(contains('terlambat')));
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              title: 'terlambat',
              date: DateTime.now(),
              priority: TaskPriority.low,
            ),
          );
      final second = service.refreshAll();
      await Future.wait([first, second]);
      expect(saved['tazk_list_today'], contains('terlambat'));
    });

    test('are shared by calls made before anything was read', () async {
      final service = HomeWidgetService(db, settings, gate: _Gate());
      await Future.wait([for (var i = 0; i < 5; i++) service.refreshAll()]);
      expect(service.debugPushCount, 1);
    });
  });
}

class _Gate extends WidgetPushGate {
  @override
  Future<Set<String>> mountedProviders() async =>
      WidgetPushGate.allProviderNames;
}
