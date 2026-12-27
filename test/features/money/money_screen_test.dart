import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/models/money.dart';
import 'package:tazk/features/money/money_recap.dart';
import 'package:tazk/features/money/money_screen.dart';
import 'package:tazk/features/money/money_starting_sheet.dart';

import 'money_harness.dart';

void main() {
  String balance(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(moneyBalanceKey)).data!;

  testWidgets('sisa uang dan daftar mengikuti bulan yang dipilih',
      (tester) async {
    final h = await MoneyHarness.pump(tester, seed: (db) async {
      await db.into(db.moneySettings).insert(
            const MoneySettingsCompanion(startingBalance: Value(100000)),
          );
      await seedEntry(db, 'makan', 30000, DateTime(2026, 11, 30, 8));
      await seedEntry(db, 'gaji', 50000, DateTime(2026, 12, 27, 9, 15));
      await seedEntry(db, 'jajan', 20000, DateTime(2026, 12, 26, 9));
    });

    expect(balance(tester), 'Rp100.000');
    expect(find.text('Sisa uang'), findsOneWidget);
    expect(find.textContaining('Hari ini'), findsOneWidget);
    expect(find.textContaining('Kemarin'), findsOneWidget);
    expect(find.text('+Rp50.000'), findsWidgets);
    expect(find.text('−Rp20.000'), findsWidgets);
    expect(find.text('−Rp30.000'), findsNothing);

    await h.tap(find.byKey(moneyPreviousMonthKey));
    expect(balance(tester), 'Rp70.000');
    expect(find.text('Sisa uang akhir November'), findsOneWidget);
    expect(find.text('−Rp30.000'), findsWidgets);
    expect(find.text('+Rp50.000'), findsNothing);

    // Tidak ada catatan sebelum November, jadi berhenti di sini.
    expect(
      tester.widget<IconButton>(find.byKey(moneyPreviousMonthKey)).onPressed,
      isNull,
    );
    await h.tap(find.byKey(moneyNextMonthKey));
    expect(
      tester.widget<IconButton>(find.byKey(moneyNextMonthKey)).onPressed,
      isNull,
    );
    await h.dispose();
  });

  testWidgets('uang awal: diisi dari keadaan kosong, lalu terisi saat dibuka '
      'lagi', (tester) async {
    final h = await MoneyHarness.pump(tester);
    expect(find.text('Belum ada catatan di Desember'), findsOneWidget);

    await h.tap(find.text('Isi uang awal'));
    await tester.enterText(find.byKey(moneyStartingFieldKey), '350000');
    await h.tap(find.byKey(moneyStartingSaveKey));

    expect(find.byKey(moneyStartingFieldKey), findsNothing);
    expect(balance(tester), 'Rp350.000');
    expect(find.text('Isi uang awal'), findsNothing);

    await h.tap(find.byKey(moneyStartingButtonKey));
    expect(find.text('Rp350.000'), findsNWidgets(2));
    await h.dispose();
  });

  testWidgets('kategori terhapus tetap bernama, kunci asing jadi Lainnya',
      (tester) async {
    final h = await MoneyHarness.pump(tester, seed: (db) async {
      final id = await db.into(db.moneyCategories).insert(
            MoneyCategoriesCompanion.insert(
              kind: MoneyKind.expense,
              name: 'Servis motor',
              icon: 'servis',
              color: CategoryColor.sage,
              isArchived: const Value(true),
            ),
          );
      await seedEntry(db, moneyCustomKey(id), 80000, moneyTestNow);
      await seedEntry(db, 'dari-masa-depan', 5000, moneyTestNow);
    });
    expect(find.text('Servis motor'), findsOneWidget);
    // Satu di tab bar, satu di kartu.
    expect(find.text('Lainnya'), findsNWidgets(2));
    await h.dispose();
  });

  group('rekap', () {
    test('persentase tidak pernah membulat ke 0% atau 100% palsu', () {
      expect(moneyPercent(1, 1000), '<1%');
      expect(moneyPercent(999, 1000), '99%');
      expect(moneyPercent(1000, 1000), '100%');
      expect(moneyPercent(125, 1000), '13%');
    });

    testWidgets('kategori terurut, bisa pindah ke uang masuk, dan grafik '
        'menampilkan bulan yang diketuk', (tester) async {
      final h = await MoneyHarness.pump(
        tester,
        size: const Size(360, 1400),
        seed: (db) async {
          await seedEntry(db, 'makan', 25000, DateTime(2026, 12, 3));
          await seedEntry(db, 'kos', 75000, DateTime(2026, 12, 2));
          await seedEntry(db, 'gaji', 90000, DateTime(2026, 11, 2));
        },
      );
      await h.tap(find.text('Rekap'));

      expect(find.text('Uang habis ke mana'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(moneyRecapRowKey('kos'))).dy,
        lessThan(tester.getTopLeft(find.byKey(moneyRecapRowKey('makan'))).dy),
      );

      await h.tap(find.text('Masuk').first);
      expect(find.text('Belum ada uang masuk di Desember.'), findsOneWidget);

      expect(find.textContaining('Rp90.000'), findsNothing);
      await h.tap(find.byKey(moneyChartMonthKey(DateTime(2026, 11))));
      expect(find.textContaining('Rp90.000', findRichText: true),
          findsOneWidget);
      await h.dispose();
    });
  });

  for (final language in ['id', 'en']) {
    testWidgets('isi ekstrem tidak meluap di 320 dengan teks 200% ($language)',
        (tester) async {
      final h = await MoneyHarness.pump(
        tester,
        size: const Size(320, 640),
        textScale: 2,
        language: language,
        seed: (db) async {
          await seedEntry(db, 'gaji', kMoneyMaxAmount, moneyTestNow);
          for (final category in kBuiltInMoneyCategories) {
            await seedEntry(
              db,
              category.key,
              kMoneyMaxAmount,
              moneyTestNow,
              note: 'https://contoh.test/${'panjang' * 12}',
            );
          }
        },
      );
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byType(CustomScrollView).hitTestable(),
        const Offset(0, -4000),
      );
      await h.settle();
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byType(CustomScrollView).hitTestable(),
        const Offset(0, 6000),
      );
      await h.settle();
      await h.tap(find.text(language == 'id' ? 'Rekap' : 'Recap'));
      expect(tester.takeException(), isNull);
      await h.dispose();
    });
  }
}
