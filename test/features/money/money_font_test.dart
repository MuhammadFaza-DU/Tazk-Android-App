import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/app_typography.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/features/money/money_keypad.dart';
import 'package:tazk/features/money/money_screen.dart';
import 'package:tazk/features/money/money_starting_sheet.dart';

import 'money_harness.dart';

void main() {
  /// Every visible piece of text with the font it is painted in.
  List<(String, String?)> painted(WidgetTester tester) {
    final found = <(String, String?)>[];
    void walk(InlineSpan span, String? inherited) {
      if (span is! TextSpan) return;
      final family = span.style?.fontFamily ?? inherited;
      if (span.text case final text?) found.add((text, family));
      for (final child in span.children ?? const <InlineSpan>[]) {
        walk(child, family);
      }
    }

    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      walk(text.text, null);
    }
    return found;
  }

  void expectAmountsInTitleFont(WidgetTester tester, {required int atLeast}) {
    final amounts =
        painted(tester).where((t) => t.$1.contains(RegExp(r'Rp\d'))).toList();
    expect(amounts.length, greaterThanOrEqualTo(atLeast));
    expect(amounts.where((t) => t.$2 != AppTypography.titleFont), isEmpty);
  }

  Future<void> seed(AppDatabase db) async {
    await db.into(db.moneySettings).insert(
          const MoneySettingsCompanion(startingBalance: Value(100000)),
        );
    await seedEntry(db, 'gaji', 50000, moneyTestNow);
    await seedEntry(db, 'makan', 20000, moneyTestNow);
  }

  testWidgets('nominal dan label kartu memakai font judul', (tester) async {
    final h = await MoneyHarness.pump(tester, seed: seed);
    // Kartu 3, judul hari 2, baris catatan 2.
    expectAmountsInTitleFont(tester, atLeast: 7);
    for (final label in ['Sisa uang', 'Uang masuk', 'Uang keluar']) {
      expect(
        painted(tester).singleWhere((t) => t.$1 == label).$2,
        AppTypography.titleFont,
        reason: label,
      );
    }
    await h.dispose();
  });

  testWidgets('nominal di rekap memakai font judul', (tester) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: seed,
      size: const Size(360, 1400),
    );
    await h.tap(find.text('Rekap'));
    // Tengah donat, baris kategori, dan dua keterangan grafik.
    expectAmountsInTitleFont(tester, atLeast: 4);
    await h.dispose();
  });

  testWidgets('nominal dan tombol angka saat mencatat memakai font judul',
      (tester) async {
    final h = await MoneyHarness.pump(tester);
    await h.tap(find.byKey(moneyAddButtonKey));
    expectAmountsInTitleFont(tester, atLeast: 1);
    final digit = tester.widget<Text>(
      find.descendant(
        of: find.byKey(moneyPadKeyKey(MoneyPadKey.seven)),
        matching: find.byType(Text),
      ),
    );
    expect(digit.style?.fontFamily, AppTypography.titleFont);
    await h.dispose();
  });

  testWidgets('isian uang awal memakai font judul, termasuk contohnya',
      (tester) async {
    final h = await MoneyHarness.pump(tester);
    await h.tap(find.byKey(moneyStartingButtonKey));
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(moneyStartingFieldKey),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.style.fontFamily, AppTypography.titleFont);
    expect(
      painted(tester).lastWhere((t) => t.$1 == 'Rp0').$2,
      AppTypography.titleFont,
    );
    await h.dispose();
  });
}