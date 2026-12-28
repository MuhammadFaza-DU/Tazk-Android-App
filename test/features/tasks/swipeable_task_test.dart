import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/features/tasks/swipeable_task.dart';
import 'package:tazk/features/tasks/tasks_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/home_widget_provider.dart';
import 'package:tazk/widgets/home_widget_service.dart';

class _SilentWidgets extends HomeWidgetService {
  // Super parameter tak bisa dipakai: parameter superclass privat (`_db`).
  // ignore: use_super_parameters
  _SilentWidgets(AppDatabase db, SettingsRepository settings)
      : super(db, settings);

  @override
  Future<void> refreshAll() async {}
}

class _StuckWidgets extends _SilentWidgets {
  _StuckWidgets(super.db, super.settings);

  @override
  Future<void> refreshAll() => Completer<void>().future;
}

void main() {
  late AppDatabase db;

  Future<void> pump(
    WidgetTester tester, {
    List<String> titles = const ['Laporan', 'Belanja'],
    bool reduceMotion = false,
    double textScale = 1,
    bool stuckWidgets = false,
  }) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final today = DateTime.now();
    for (final title in titles) {
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              title: title,
              date: DateTime(today.year, today.month, today.day),
              priority: TaskPriority.medium,
            ),
          );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          homeWidgetServiceProvider
              .overrideWith((ref) => stuckWidgets
                  ? _StuckWidgets(db, SettingsRepository(db))
                  : _SilentWidgets(db, SettingsRepository(db))),
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reduceMotion,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: const TasksScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Finder card(String title) => find.ancestor(
        of: find.text(title),
        matching: find.byType(SwipeableTask),
      );

  Future<Task?> stored(String title) =>
      (db.select(db.tasks)..where((t) => t.title.equals(title)))
          .getSingleOrNull();

  Future<void> swipe(WidgetTester tester, String title, double dx) async {
    await tester.timedDrag(
      card(title),
      Offset(dx, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('swiping right completes a task, and again reopens it',
      (tester) async {
    await pump(tester);

    await swipe(tester, 'Laporan', 200);
    expect((await stored('Laporan'))!.isCompleted, isTrue);
    expect(find.text('Laporan'), findsOneWidget);

    await swipe(tester, 'Laporan', 200);
    expect((await stored('Laporan'))!.isCompleted, isFalse);
    expect((await stored('Belanja'))!.isCompleted, isFalse);

    await unmount(tester);
  });

  testWidgets('swiping left deletes a task and Undo restores it',
      (tester) async {
    await pump(tester);
    final before = await stored('Laporan');

    await swipe(tester, 'Laporan', -300);
    expect(await stored('Laporan'), isNull);
    expect(find.text('Laporan'), findsNothing);
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Tugas dihapus'), findsOneWidget);

    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();
    expect(await stored('Laporan'), before);
    expect(find.text('Laporan'), findsOneWidget);
    expect(tester.getSize(card('Laporan')).height, greaterThan(60));

    await unmount(tester);
  });

  testWidgets('Undo does not wait for the home-screen widgets',
      (tester) async {
    await pump(tester, stuckWidgets: true);

    await swipe(tester, 'Laporan', -300);
    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('Undo still works after deleting the last task', (tester) async {
    await pump(tester, titles: const ['Laporan']);

    await swipe(tester, 'Laporan', -300);
    expect(find.text('Belum ada tugas hari ini'), findsOneWidget);

    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('a short or cancelled swipe changes nothing', (tester) async {
    await pump(tester);
    final rest = tester.getTopLeft(find.text('Laporan'));

    await swipe(tester, 'Laporan', 50);
    await swipe(tester, 'Laporan', -90);
    // Past the delete line, then back again before letting go.
    final gesture = await tester.startGesture(tester.getCenter(card('Laporan')));
    for (var i = 0; i < 15; i++) {
      await gesture.moveBy(const Offset(-20, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 14; i++) {
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 200));
    await gesture.up();
    await tester.pumpAndSettle();

    expect((await stored('Laporan'))!.isCompleted, isFalse);
    expect(tester.getTopLeft(find.text('Laporan')), rest);

    await unmount(tester);
  });

  testWidgets('flicking back past the delete line cancels it', (tester) async {
    await pump(tester);

    final gesture = await tester.startGesture(tester.getCenter(card('Laporan')));
    var time = Duration.zero;
    Future<void> move(double dx) async {
      time += const Duration(milliseconds: 16);
      await gesture.moveBy(Offset(dx, 0), timeStamp: time);
      await tester.pump(const Duration(milliseconds: 16));
    }

    for (var i = 0; i < 17; i++) {
      await move(-20);
    }
    for (var i = 0; i < 4; i++) {
      await move(30);
    }
    await gesture.up(timeStamp: time);
    await tester.pumpAndSettle();

    expect(await stored('Laporan'), isNotNull);

    await unmount(tester);
  });

  testWidgets('a touch cancelled by the system changes nothing',
      (tester) async {
    await pump(tester);

    for (final dx in const [-250.0, 200.0]) {
      final gesture =
          await tester.startGesture(tester.getCenter(card('Laporan')));
      await gesture.moveBy(Offset(dx.sign * 20, 0));
      await gesture.moveBy(Offset(dx, 0));
      await tester.pump();
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect((await stored('Laporan'))?.isCompleted, isFalse);
    }

    // The next real swipe still works.
    await swipe(tester, 'Laporan', 200);
    expect((await stored('Laporan'))!.isCompleted, isTrue);

    await unmount(tester);
  });

  testWidgets('deleting two in a row offers Undo for the second',
      (tester) async {
    await pump(tester, titles: const ['Laporan', 'Belanja', 'Telepon']);

    for (final title in const ['Laporan', 'Belanja']) {
      await tester.timedDrag(
        card(title),
        const Offset(-300, 0),
        const Duration(milliseconds: 300),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    expect(find.text('Urungkan').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();
    expect(await stored('Belanja'), isNotNull);
    expect(await stored('Laporan'), isNull);

    await unmount(tester);
  });

  testWidgets('vertical drags still scroll the list', (tester) async {
    await pump(tester, titles: [for (var i = 0; i < 20; i++) 'Tugas $i']);
    final before = tester.getTopLeft(find.text('Tugas 3')).dy;

    await tester.drag(find.text('Tugas 3'), const Offset(12, -200));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Tugas 3')).dy, lessThan(before - 100));
    expect(await db.select(db.tasks).get(), hasLength(20));

    await unmount(tester);
  });

  testWidgets('works with reduced motion', (tester) async {
    await pump(tester, reduceMotion: true);

    await swipe(tester, 'Laporan', 200);
    expect((await stored('Laporan'))!.isCompleted, isTrue);
    await swipe(tester, 'Belanja', -300);
    expect(await stored('Belanja'), isNull);

    await unmount(tester);
  });

  testWidgets('long titles at 200% text stay inside the card while swiping',
      (tester) async {
    final long = 'Menyelesaikan laporan praktikum ' * 6;
    await pump(tester, titles: [long], textScale: 2);

    final gesture = await tester.startGesture(tester.getCenter(card(long)));
    for (final dx in const [-20.0, -120.0, 260.0]) {
      await gesture.moveBy(Offset(dx, 0));
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    }
    await gesture.cancel();
    await tester.pumpAndSettle();

    await unmount(tester);
  });

  testWidgets('screen readers can delete without swiping', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    final action = CustomSemanticsAction.getIdentifier(
      const CustomSemanticsAction(label: 'Hapus'),
    );
    SemanticsNode? target;
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.customSemanticsActionIds?.contains(action) ?? false) {
        target ??= node;
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ??
        tester.getSemantics(find.byType(TasksScreen)));
    expect(target, isNotNull);
    target!.owner!.performAction(
      target!.id,
      SemanticsAction.customAction,
      action,
    );
    await tester.pumpAndSettle();

    expect(await db.select(db.tasks).get(), hasLength(1));
    semantics.dispose();
    await unmount(tester);
  });
}
