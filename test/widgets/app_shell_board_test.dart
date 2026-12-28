import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tazk/core/motion/slide_pages.dart';
import 'package:tazk/core/motion/sliding_pill.dart';
import 'package:tazk/core/theme/app_colors.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_sheet.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/database_provider.dart';

/// Uji fidelity board untuk shell navigasi (AGENTS.md §11).
///
/// Sumber kebenaran: `design-export/01 Home.png` (tab bar mengambang),
/// `design-export/01b Home - Sheet Lainnya.png` (isi sheet), dan
/// `design-export/15 Navigation Map.png` (aturan navigasi).
Future<void> _pumpShell(
  WidgetTester tester, {
  bool disableAnimations = false,
}) async {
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableAnimations),
          child: child!,
        ),
        home: const AppShell(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _disposeShell(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

BoxDecoration _barDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(find.byKey(shellTabBarKey));
  return container.decoration! as BoxDecoration;
}

SlidingPill _indicator(WidgetTester tester) =>
    tester.widget<SlidingPill>(find.byKey(shellTabIndicatorKey));

void main() {
  group('tab bar floating pill vs board 01 Home', () {
    testWidgets('tinggi 62, radius pill 999, bg surface, border 1px',
        (tester) async {
      await _pumpShell(tester);

      final container = tester.widget<Container>(find.byKey(shellTabBarKey));
      expect(container.constraints?.maxHeight, AppShell.tabBarHeight);
      expect(AppShell.tabBarHeight, 62);

      final decoration = _barDecoration(tester);
      expect(decoration.color, AppColors.light.surface);
      expect(decoration.borderRadius, BorderRadius.circular(999));
      expect(decoration.borderRadius, BorderRadius.circular(AppShell.tabBarRadius));

      final border = decoration.border! as Border;
      expect(border.top.width, 1);
      expect(border.top.color, AppColors.light.border);

      await _disposeShell(tester);
    });

    testWidgets('margin 16 kiri/kanan/bawah + padding horizontal 8',
        (tester) async {
      await _pumpShell(tester);

      final padding = tester.widget<Padding>(find.byKey(shellTabBarInsetKey));
      expect(
        padding.padding,
        const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      );
      expect(AppShell.tabBarInset, 16);

      final container = tester.widget<Container>(find.byKey(shellTabBarKey));
      expect(
        container.padding,
        const EdgeInsets.symmetric(horizontal: 8),
      );
      expect(AppShell.tabBarPadding, 8);

      await _disposeShell(tester);
    });

    testWidgets('bar mengambang: tidak selebar layar', (tester) async {
      await _pumpShell(tester);

      final screenWidth = tester.getSize(find.byType(MaterialApp)).width;
      final barWidth = tester.getSize(find.byKey(shellTabBarKey)).width;
      expect(barWidth, screenWidth - 2 * AppShell.tabBarInset);

      await _disposeShell(tester);
    });

    testWidgets('penanda primaryContainer berada di belakang tab aktif',
        (tester) async {
      await _pumpShell(tester);
      expect(_indicator(tester).color, AppColors.light.primaryContainer);
      expect(_indicator(tester).index, 0);

      await tester.tap(find.byKey(shellTabItemKey(2)));
      await tester.pumpAndSettle();
      expect(_indicator(tester).index, 2);

      await _disposeShell(tester);
    });

    testWidgets('ikon 22 dan label bodySmall 12 seperti board', (tester) async {
      await _pumpShell(tester);

      final item = find.byKey(shellTabItemKey(0));
      final icon = tester.widget<Icon>(
        find.descendant(of: item, matching: find.byType(Icon)),
      );
      expect(icon.size, 22);
      // Item aktif memakai `primary`, bukan `inkMuted`.
      expect(icon.color, AppColors.light.primary);

      final label = tester.widget<Text>(
        find.descendant(of: item, matching: find.byType(Text)),
      );
      expect(label.style?.fontSize, 12);
      expect(label.style?.color, AppColors.light.primary);

      final inactiveIcon = tester.widget<Icon>(
        find.descendant(
          of: find.byKey(shellTabItemKey(1)),
          matching: find.byType(Icon),
        ),
      );
      expect(inactiveIcon.color, AppColors.light.inkMuted);

      await _disposeShell(tester);
    });

    testWidgets('tap target tiap item minimal 48dp', (tester) async {
      await _pumpShell(tester);

      for (var i = 0; i < AppShell.tabCount; i++) {
        final size = tester.getSize(
          find.descendant(
            of: find.byKey(shellTabItemKey(i)),
            matching: find.byType(InkWell),
          ),
        );
        expect(size.height, greaterThanOrEqualTo(48));
        expect(size.width, greaterThanOrEqualTo(48));
      }

      await _disposeShell(tester);
    });

    testWidgets('reduce motion: tab berganti tanpa gerak', (tester) async {
      await _pumpShell(tester, disableAnimations: true);
      await tester.tap(find.byKey(shellTabItemKey(1)));
      await tester.pump();
      final edges = tester
          .state<SlidingPillState>(find.byKey(shellTabIndicatorKey))
          .edges;
      expect(edges.$1, closeTo(1 / 5, .001));

      await _disposeShell(tester);
    });
  });

  group('sheet "Lainnya" vs board 01b', () {
    testWidgets('tab "Lainnya" membuka sheet dan tidak mengubah tab aktif',
        (tester) async {
      await _pumpShell(tester);

      await tester.tap(find.byKey(shellTabMoreKey));
      await tester.pump();
      await tester.pumpAndSettle();

      // Sheet memakai handle tema (bukan drag bar bawaan M3).
      expect(find.byType(AppSheetHandle), findsOneWidget);

      expect(tester.widget<SlidePages>(find.byType(SlidePages)).index, 0);
      expect(_indicator(tester).index, 0);

      await _disposeShell(tester);
    });

    testWidgets('isi sheet 5 tujuan: Kalender di atas, lalu Statistik, Profil, '
        'Pengaturan, Tentang', (tester) async {
      await _pumpShell(tester);

      await tester.tap(find.byKey(shellTabMoreKey));
      await tester.pump();
      await tester.pumpAndSettle();

      // Kalender pindah ke sini sejak tab ke-4 menjadi Uang.
      final calendar = tester.getTopLeft(find.text('Kalender')).dy;
      final stats = tester.getTopLeft(find.text('Statistik')).dy;
      final profile = tester.getTopLeft(find.text('Profil')).dy;
      final settings = tester.getTopLeft(find.text('Pengaturan')).dy;
      final about = tester.getTopLeft(find.text('Tentang')).dy;

      expect(calendar, lessThan(stats));
      expect(stats, lessThan(profile));
      expect(profile, lessThan(settings));
      expect(settings, lessThan(about));

      await _disposeShell(tester);
    });
  });
}