import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/core/widgets/app_scaffold.dart';
import 'package:tazk/features/calendar/calendar_screen.dart';
import 'package:tazk/features/stats/stats_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/database_provider.dart';

/// Uji entri "Kalender" dan "Statistik" di sheet "Lainnya" (board `15`).
void main() {
  Future<void> pumpShell(WidgetTester tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('id'),
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AppShell(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(shellTabMoreKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2400));
  }

  Future<void> disposeShell(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('sheet "Lainnya": Statistik ada dan di atas Profil',
      (tester) async {
    await pumpShell(tester);
    await openSheet(tester);

    expect(find.text('Statistik'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    final statsTop = tester.getTopLeft(find.text('Statistik')).dy;
    final profileTop = tester.getTopLeft(find.text('Profil')).dy;
    expect(statsTop, lessThan(profileTop));

    await disposeShell(tester);
  });

  testWidgets('tap baris Kalender membuka CalendarScreen yang bisa ditutup',
      (tester) async {
    await pumpShell(tester);
    await openSheet(tester);

    await tester.tap(find.text('Kalender'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2400));
    expect(find.byType(CalendarScreen), findsOneWidget);

    await tester.tap(find.byKey(appScaffoldBackKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2400));
    expect(find.byType(CalendarScreen), findsNothing);

    await disposeShell(tester);
  });

  testWidgets('tap baris Statistik menavigasi ke StatsScreen', (tester) async {
    await pumpShell(tester);
    await openSheet(tester);

    expect(find.byType(StatsScreen), findsNothing);

    await tester.tap(find.text('Statistik'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2400));

    expect(find.byType(StatsScreen), findsOneWidget);

    await disposeShell(tester);
  });
}