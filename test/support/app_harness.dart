import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/app_motion.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/repositories/habit_repository.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/current_date_provider.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/home_widget_provider.dart';
import 'package:tazk/providers/notification_provider.dart';
import 'package:tazk/providers/repository_providers.dart';

/// Monday morning, 28 December 2026.
final testNow = DateTime(2026, 12, 28, 9);
final testToday = DateTime(2026, 12, 28);

class _FixedDate extends CurrentDateNotifier {
  @override
  DateTime build() => testToday;
}

/// One screen of the app on [testToday], with a database of its own.
class AppHarness {
  AppHarness._(this.tester, this.db);

  final WidgetTester tester;
  final AppDatabase db;

  static Future<AppHarness> pump(
    WidgetTester tester,
    Widget screen, {
    Future<void> Function(AppDatabase db)? seed,
    Size size = const Size(390, 844),
    double textScale = 1,
    String language = 'id',
    bool dark = false,
    bool reduceMotion = false,
    List<Override> overrides = const [],
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);

    // Without a native side this channel never answers, and saving waits.
    const channel = MethodChannel('home_widget');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seed?.call(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          currentDateProvider.overrideWith(_FixedDate.new),
          habitRepositoryProvider.overrideWith(
            (ref) => HabitRepository(
              db,
              ref.watch(gamificationRepositoryProvider),
              ref.watch(notificationServiceProvider),
              ref.watch(settingsRepositoryProvider),
              ref.watch(homeWidgetServiceProvider),
              clock: () => testNow,
            ),
          ),
          ...overrides,
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(language),
          theme: dark ? AppTheme.dark : AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    final harness = AppHarness._(tester, db);
    await harness.settle();
    return harness;
  }

  /// Not `pumpAndSettle`: a skeleton may keep pulsing.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Long enough for one transition and the frame that ends it.
    await tester.pump(AppMotion.base);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> tap(Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pump();
    }
    await tester.tap(finder);
    await settle();
  }

  /// Ends database streams and message timers before the test does.
  Future<void> close() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  }
}
