import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/month_picker_sheet.dart';
import 'package:tazk/features/money/money_category_grid.dart';
import 'package:tazk/features/money/money_category_sheets.dart';
import 'package:tazk/features/money/money_entry_screen.dart';
import 'package:tazk/features/money/money_keypad.dart';
import 'package:tazk/features/money/money_recap.dart';
import 'package:tazk/features/money/money_screen.dart';

import 'money_harness.dart';

void main() {
  const size = Size(320, 640);
  testWidgets(
    'short form switches kind and receives a new category without motion',
    (tester) async {
      final h = await MoneyHarness.pump(
        tester,
        size: size,
        textScale: 2,
        reduceMotion: true,
      );
      await h.tap(find.byKey(moneyAddButtonKey));
      await h.tap(find.text('Uang Masuk'));
      expect(tester.takeException(), isNull);
      await h.tap(find.byKey(moneyCategoryAddTileKey));
      expect(find.byKey(moneyCategoryNewKey), findsNothing);
      expect(find.byKey(moneyCategoryNameKey), findsOneWidget);
      expect(find.text('Kategori Uang Baru'), findsOneWidget);
      const name = 'Pekerjaan sampingan';
      await tester.enterText(find.byKey(moneyCategoryNameKey), name);
      await tester.pump();
      await h.tap(find.byKey(moneyCategorySaveKey));
      final saved = (await h.db.select(h.db.moneyCategories).get()).single;
      expect(saved.name, name);
      expect(find.text(name), findsOneWidget);
      expect(tester.getSize(find.text(name)).width, greaterThan(150));
      await h.tap(find.byKey(moneyCategoryAddTileKey));
      expect(find.byKey(moneyCategoryOwnKey(saved.id)), findsOneWidget);
      await h.tap(find.byKey(moneyCategoryNewKey));
      expect(find.text('Kategori Uang Baru'), findsOneWidget);
      expect(find.byKey(moneyCategoryNameKey), findsOneWidget);
      await tester.binding.handlePopRoute();
      await h.settle();
      expect(find.byKey(moneyCategoryNameKey), findsNothing);
      expect(find.text(name), findsOneWidget);
      expect(find.text('Catatan (opsional)'), findsOneWidget);
      await h.tap(find.byKey(moneyNoteFieldKey));
      await tester.enterText(find.byKey(moneyNoteFieldKey), 'Proyek');
      for (final inset in [120.0, 300.0, 0.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: inset);
        await h.settle();
        expect(find.text('Proyek'), findsOneWidget);
        expect(
          find.byType(MoneyKeypad),
          inset == 0 ? findsOneWidget : findsNothing,
        );
      }
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(moneyCategoryAddTileKey)).shortestSide,
        greaterThanOrEqualTo(48),
      );
      await h.dispose();
    },
  );

  testWidgets('hint has its own line and rejected digits explain the maximum', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(
      tester,
      size: size,
      textScale: 2,
      language: 'en',
    );
    await h.tap(find.byKey(moneyAddButtonKey));
    expect(
      find.descendant(
        of: find.byKey(moneySaveKey),
        matching: find.text('Pick a Category'),
      ),
      findsNothing,
    );
    expect(find.text('Pick a Category'), findsOneWidget);
    await h.tap(find.byKey(moneyCategoryTileKey('jajan')));
    final nine = find.byKey(moneyPadKeyKey(MoneyPadKey.nine));
    for (var i = 0; i < 8; i++) {
      await tester.ensureVisible(nine);
      await tester.pump();
      await tester.tap(nine);
      await tester.pump();
    }
    await h.tap(find.byKey(moneyPadKeyKey(MoneyPadKey.tripleZero)));
    expect(find.text('Maximum: Rp9,999,999,999'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(moneyAmountKey)).data,
      'Rp99,999,999',
    );
    await h.tap(nine);
    expect(find.textContaining('Maximum:'), findsNothing);
    await h.tap(nine);
    await h.tap(nine);
    expect(
      tester.widget<Text>(find.byKey(moneyAmountKey)).data,
      'Rp9,999,999,999',
    );
    expect(find.text('Maximum: Rp9,999,999,999'), findsOneWidget);
    final backspace = find.byKey(moneyPadKeyKey(MoneyPadKey.backspace));
    await tester.ensureVisible(backspace);
    await h.tap(backspace);
    expect(find.textContaining('Maximum:'), findsNothing);
    await h.tap(nine);
    await h.tap(find.byKey(moneySaveKey));
    expect((await h.entries()).single.amount, 9999999999);
    await h.dispose();
  });

  testWidgets('September, negative balance, full total and chart at 200%', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(
      tester,
      size: size,
      textScale: 2,
      reduceMotion: true,
      seed: (db) async {
        await seedEntry(db, 'gaji', 100, DateTime(2026, 8));
        await seedEntry(db, 'jajan', 9999999999, DateTime(2026, 9));
        await seedEntry(db, 'makan', 200, DateTime(2026, 9));
      },
    );
    await h.tap(find.byKey(moneyMonthLabelKey));
    final september = find.byKey(monthPickerMonthKey(9));
    expect(tester.getSize(september).width, greaterThan(200));
    expect(
      find.descendant(of: september, matching: find.byType(FittedBox)),
      findsNothing,
    );
    expect(tester.getSize(september).shortestSide, greaterThanOrEqualTo(48));
    await h.tap(september);
    expect(find.text('September 2026'), findsOneWidget);
    expect(find.text('−Rp10.000.000.099'), findsOneWidget);
    expect(find.text('Sisa Uang Akhir September'), findsOneWidget);
    expect(find.textContaining('bulan sebelumnya'), findsOneWidget);
    expect(find.textContaining('lebih besar'), findsOneWidget);
    final scroll = find.byKey(const PageStorageKey('money-scroll'));
    expect(
      tester.getBottomLeft(scroll).dy,
      lessThan(tester.getTopLeft(find.byKey(moneyAddButtonKey)).dy),
    );
    await tester.drag(scroll, const Offset(0, -420));
    await h.settle();
    await h.tap(find.text('Rekap'));
    expect(find.text('Rp10 M'), findsOneWidget);
    expect(find.text('Total September: Rp10.000.000.199'), findsOneWidget);
    expect(find.textContaining('Persentase dibulatkan'), findsOneWidget);
    final chart = find.byKey(moneyChartMonthKey(DateTime(2026, 9)));
    await tester.ensureVisible(chart);
    await h.settle();
    expect(tester.getSize(chart).width, greaterThanOrEqualTo(48));
    expect(
      tester.getBottomLeft(chart).dy,
      lessThan(tester.getTopLeft(find.byKey(moneyAddButtonKey)).dy),
    );
    expect(tester.takeException(), isNull);
    await h.dispose();
  });
}
