import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/app_motion.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/money.dart';
import 'package:tazk/data/repositories/money_repository.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/current_date_provider.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/repository_providers.dart';

/// Sunday, 27 December 2026, 13:05.
final moneyTestNow = DateTime(2026, 12, 27, 13, 5);

class _FixedDate extends CurrentDateNotifier {
  @override
  DateTime build() => DateUtils.dateOnly(moneyTestNow);
}

/// The app shell on its money tab, over an in-memory database.
class MoneyHarness {
  MoneyHarness._(this.tester, this.db, this.repo);

  final WidgetTester tester;
  final AppDatabase db;
  final MoneyRepository repo;

  static Future<MoneyHarness> pump(
    WidgetTester tester, {
    Future<void> Function(AppDatabase db)? seed,
    MoneyRepository Function(AppDatabase db)? repository,
    Size size = const Size(360, 800),
    double textScale = 1,
    bool reduceMotion = false,
    String language = 'id',
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seed?.call(db);
    final repo =
        repository?.call(db) ?? MoneyRepository(db, clock: () => moneyTestNow);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          currentDateProvider.overrideWith(_FixedDate.new),
          moneyRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          locale: Locale(language),
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: const AppShell(),
        ),
      ),
    );
    final harness = MoneyHarness._(tester, db, repo);
    await harness.settle();
    await tester.tap(find.byKey(shellTabItemKey(AppShell.moneyTab)));
    await harness.settle();
    return harness;
  }

  /// Not `pumpAndSettle`: other tabs may keep a skeleton pulsing.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Long enough for one transition and the frame that ends it.
    await tester.pump(AppMotion.base);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle();
  }

  Future<List<MoneyEntry>> entries() => db.select(db.moneyEntries).get();

  /// Lets Drift's stream timers finish before the binding checks for them.
  Future<void> dispose() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  }
}

Future<int> seedEntry(
  AppDatabase db,
  String category,
  int amount,
  DateTime at, {
  String? note,
}) {
  return db
      .into(db.moneyEntries)
      .insert(
        MoneyEntriesCompanion.insert(
          category: category,
          isIncome: kBuiltInMoneyCategories.any(
            (c) => c.key == category && c.isIncome,
          ),
          amount: amount,
          occurredAt: at,
          note: Value(note),
          createdAt: Value(at),
        ),
      );
}
