import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/backup_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/features/home/backup_reminder_card.dart';
import 'package:tazk/features/settings/backup_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/database_provider.dart';

DateTime _daysFromNow(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, 12);
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
  });

  Future<void> seed({
    required int joinedDaysAgo,
    DateTime? remindAt,
    bool withTask = true,
  }) async {
    await db.into(db.userProfile).insert(
          UserProfileCompanion.insert(
            createdAt: Value(_daysFromNow(-joinedDaysAgo)),
          ),
        );
    await db
        .into(db.appSettings)
        .insert(AppSettingsCompanion.insert(backupRemindAt: Value(remindAt)));
    if (withTask) {
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              title: 'Laporan',
              date: DateTime(2026, 12, 1),
              priority: TaskPriority.low,
            ),
          );
    }
  }

  Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(640, 1280); // 320dp wide
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('id'),
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Scaffold(
            body: SingleChildScrollView(child: BackupReminderCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  final message = find.textContaining('belum dicadangkan');

  Future<int> daysUntilReminder() async {
    final at = (await db.select(db.appSettings).getSingle()).backupRemindAt!;
    final now = DateTime.now();
    return DateTime.utc(at.year, at.month, at.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
  }

  for (final (name, joined, remindAt, withTask, shown) in [
    ('stays hidden in the first 30 days', 29, null, true, false),
    ('shows after 30 days without a backup', 30, null, true, true),
    ('stays hidden when there is nothing to lose', 90, null, false, false),
    ('stays hidden until the next date', 90, _daysFromNow(1), true, false),
    ('shows again once that date arrives', 90, _daysFromNow(0), true, true),
  ]) {
    testWidgets(name, (tester) async {
      await seed(joinedDaysAgo: joined, remindAt: remindAt, withTask: withTask);
      await pump(tester);
      expect(message, shown ? findsOneWidget : findsNothing);
      await unmount(tester);
    });
  }

  testWidgets('Later hides the card for a week', (tester) async {
    await seed(joinedDaysAgo: 90);
    await pump(tester);

    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();

    expect(message, findsNothing);
    expect(await daysUntilReminder(), 7);
    await unmount(tester);
  });

  testWidgets('Back up opens the backup screen and keeps the reminder',
      (tester) async {
    await seed(joinedDaysAgo: 90);
    await pump(tester);

    await tester.tap(find.text('Cadangkan'));
    await tester.pumpAndSettle();

    expect(find.byType(BackupScreen), findsOneWidget);
    expect(
      (await db.select(db.appSettings).getSingle()).backupRemindAt,
      isNull,
    );
    await unmount(tester);
  });

  testWidgets('fits a 320dp screen at 200% text', (tester) async {
    await seed(joinedDaysAgo: 90);
    await pump(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    for (final label in const ['Nanti', 'Cadangkan']) {
      await tester.ensureVisible(find.text(label));
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
    await unmount(tester);
  });

  test('restoring a file starts a fresh 30 days', () async {
    await seed(joinedDaysAgo: 90, remindAt: _daysFromNow(-5));
    final backup = BackupRepository(db);
    final json = await backup.exportBackupJson();
    expect(json, isNot(contains('backupRemindAt')));

    await backup.importBackupJson(json);

    expect(await daysUntilReminder(), backupReminderInterval.inDays);
  });
}
