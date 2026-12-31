import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/app_motion.dart';
import 'package:tazk/core/motion/swap_text.dart';
import 'package:tazk/core/widgets/month_picker_sheet.dart';
import 'package:tazk/core/widgets/search_header.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/models/money.dart';
import 'package:tazk/features/money/money_category_grid.dart';
import 'package:tazk/features/money/money_keypad.dart';
import 'package:tazk/features/money/money_recap.dart';
import 'package:tazk/features/money/money_screen.dart';

import 'money_harness.dart';

void main() {
  String balance(WidgetTester tester) =>
      tester.widget<SwapText>(find.byKey(moneyBalanceKey)).text;

  testWidgets('sisa uang dan daftar mengikuti bulan yang dipilih', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) async {
        await seedEntry(db, 'gaji', 100000, DateTime(2026, 11, 1, 8));
        await seedEntry(db, 'makan', 30000, DateTime(2026, 11, 30, 8));
        await seedEntry(db, 'gaji', 50000, DateTime(2026, 12, 27, 9, 15));
        await seedEntry(db, 'jajan', 20000, DateTime(2026, 12, 26, 9));
      },
    );

    expect(balance(tester), 'Rp100.000');
    expect(find.text('Sisa Uang'), findsOneWidget);
    expect(find.textContaining('Hari Ini'), findsOneWidget);
    expect(find.textContaining('Kemarin'), findsOneWidget);
    expect(find.text('+Rp50.000'), findsWidgets);
    expect(find.text('−Rp20.000'), findsWidgets);
    expect(find.text('−Rp30.000'), findsNothing);

    await h.tap(find.byKey(moneyPreviousMonthKey));
    expect(balance(tester), 'Rp70.000');
    expect(find.text('Sisa Uang Akhir November'), findsOneWidget);
    expect(find.text('−Rp30.000'), findsWidgets);
    expect(find.text('+Rp50.000'), findsNothing);

    // Bulan tanpa catatan tetap bisa dibuka.
    await h.tap(find.byKey(moneyPreviousMonthKey));
    expect(find.text('Belum ada catatan di Oktober'), findsOneWidget);
    await h.tap(find.byKey(moneyNextMonthKey));
    await h.tap(find.byKey(moneyNextMonthKey));
    expect(find.text('Sisa Uang'), findsOneWidget);
    await h.dispose();
  });

  testWidgets('pengguna baru bisa pindah bulan, dan tidak ada panah mati', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester);
    expect(find.byKey(moneyNextMonthKey).hitTestable(), findsNothing);

    await h.tap(find.byKey(moneyPreviousMonthKey));
    expect(find.text('Belum ada catatan di November'), findsOneWidget);

    await h.tap(find.byKey(moneyNextMonthKey));
    expect(find.text('Belum ada catatan di Desember'), findsOneWidget);
    expect(find.byKey(moneyNextMonthKey).hitTestable(), findsNothing);
    await h.dispose();
  });

  testWidgets('nama bulan membuka pilihan bulan dan tahun', (tester) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) => seedEntry(db, 'makan', 30000, DateTime(2024, 3, 5)),
    );
    await h.tap(find.byKey(moneyMonthLabelKey));
    // Tahun depan belum ada, jadi tidak bisa dibuka.
    expect(
      tester.widget<IconButton>(find.byKey(monthPickerNextYearKey)).onPressed,
      isNull,
    );
    await h.tap(find.byKey(monthPickerPreviousYearKey));
    await h.tap(find.byKey(monthPickerPreviousYearKey));
    await h.tap(find.byKey(monthPickerMonthKey(3)));

    expect(find.text('Maret 2024'), findsOneWidget);
    expect(find.text('−Rp30.000'), findsWidgets);
    expect(find.byKey(moneyNextMonthKey).hitTestable(), findsOneWidget);
    await h.dispose();
  });

  testWidgets('nama bulan tanpa panah tetap dibacakan sebagai tombol', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final h = await MoneyHarness.pump(tester);
    expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
    expect(
      tester.getSemantics(find.byKey(moneyMonthLabelKey)),
      isSemantics(
        label: 'Desember 2026',
        hint: 'Pilih bulan',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
    await h.dispose();
  });

  testWidgets('isi bulan lama keluar sambil bulan baru masuk', (tester) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) async {
        await seedEntry(db, 'makan', 30000, DateTime(2026, 11, 30, 8));
        await seedEntry(db, 'jajan', 20000, DateTime(2026, 12, 26, 9));
      },
    );
    await tester.tap(find.byKey(moneyPreviousMonthKey));
    for (var i = 0; i < 10; i++) {
      await tester.pump(AppMotion.base ~/ 15);
    }
    final old = tester.getTopLeft(find.text('Jajan')).dx;
    final fresh = tester.getTopLeft(find.text('Makan')).dx;
    expect(fresh, lessThan(old));
    await h.settle();
    expect(find.text('Jajan'), findsNothing);
    await h.dispose();
  });

  testWidgets('pencarian menemukan catatan dari bulan mana pun', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) async {
        await seedEntry(
          db,
          'makan',
          18000,
          DateTime(2026, 12, 27, 9),
          note: 'Nasi ayam',
        );
        await seedEntry(db, 'gaji', 50000, DateTime(2026, 12, 2));
        await seedEntry(
          db,
          'jajan',
          15000,
          DateTime(2025, 3, 4),
          note: 'Es krim AYAM jago',
        );
      },
    );
    Future<void> search(String text) async {
      await tester.enterText(find.byKey(searchFieldKey).hitTestable(), text);
      await h.settle();
    }

    await h.tap(find.byKey(searchOpenKey).hitTestable());
    await search('ayam');
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text('Maret 2025'), findsOneWidget);
    expect(find.text('Min, 27 Des · Nasi ayam'), findsOneWidget);
    expect(find.text('Gaji'), findsNothing);

    await search('gaji');
    // Jumlah bulan itu, lalu kartunya.
    expect(find.text('+Rp50.000'), findsNWidgets(2));
    for (final amount in ['18.000', 'Rp18', '18000']) {
      await search(amount);
      expect(find.text('Makan'), findsOneWidget, reason: amount);
      expect(find.text('Jajan'), findsNothing, reason: amount);
    }
    await search('zzz');
    expect(find.text('Tidak ada yang cocok dengan "zzz".'), findsOneWidget);

    await h.tap(find.byKey(searchCloseKey).hitTestable());
    expect(find.byKey(moneyBalanceKey), findsOneWidget);
    await h.dispose();
  });

  testWidgets('sisa uang hanya mengikuti catatan', (tester) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) => seedEntry(db, 'gaji', 1050000, DateTime(2026, 12, 27, 9)),
    );
    expect(balance(tester), 'Rp1.050.000');
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    await h.tap(find.byKey(moneyPreviousMonthKey));
    expect(balance(tester), 'Rp0');
    await h.dispose();
  });

  testWidgets('keterangan grafik tidak bergeser saat bulan diganti', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) => seedEntry(db, 'gaji', 1050000, DateTime(2026, 12, 27, 9)),
      size: const Size(700, 1600),
    );
    await h.tap(find.text('Rekap'));
    double left() => tester.getTopLeft(find.text('Keluar').last).dx;
    final before = left();
    await h.tap(find.byKey(moneyChartMonthKey(DateTime(2026, 11))));
    expect(left(), before);
    await h.dispose();
  });

  testWidgets('mencatat dua kali berturut-turut tidak menghapus yang pertama', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester);
    for (final category in ['makan', 'jajan']) {
      await h.tap(find.byKey(moneyAddButtonKey));
      // Tombol Urungkan milik catatan sebelumnya tidak boleh ikut ke sini,
      // karena letaknya menutupi tombol 000.
      expect(find.text('Urungkan'), findsNothing);
      await h.tap(find.byKey(moneyCategoryTileKey(category)));
      await h.tap(find.byKey(moneyPadKeyKey(MoneyPadKey.five)));
      await h.tap(find.byKey(moneyPadKeyKey(MoneyPadKey.tripleZero)));
      await h.tap(find.byKey(moneySaveKey));
      expect(find.text('Urungkan'), findsOneWidget);
    }
    expect(
      [for (final e in await h.entries()) (e.category, e.amount)],
      [('makan', 5000), ('jajan', 5000)],
    );
    await h.dispose();
  });

  testWidgets('kategori terhapus tetap bernama, kunci asing jadi Lainnya', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) async {
        final id = await db
            .into(db.moneyCategories)
            .insert(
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
      },
    );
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

      expect(find.text('Uang Habis ke Mana'), findsOneWidget);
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
      expect(
        find.textContaining('Rp90.000', findRichText: true),
        findsOneWidget,
      );
      await h.dispose();
    });

    testWidgets('mengikuti catatan baru, masuk maupun keluar', (tester) async {
      final h = await MoneyHarness.pump(tester, size: const Size(390, 2000));
      await h.tap(find.text('Rekap'));

      Future<void> record(String category) async {
        await h.tap(find.byKey(moneyAddButtonKey));
        if (category == 'gaji') await h.tap(find.text('Uang Masuk').last);
        await h.tap(find.byKey(moneyCategoryTileKey(category)));
        await h.tap(find.byKey(moneyPadKeyKey(MoneyPadKey.nine)));
        await h.tap(find.byKey(moneyPadKeyKey(MoneyPadKey.tripleZero)));
        await h.tap(find.byKey(moneySaveKey));
      }

      await record('gaji');
      expect(find.byKey(moneyRecapRowKey('gaji')), findsOneWidget);
      expect(find.text('Uang Datang dari Mana'), findsOneWidget);

      await record('jajan');
      expect(find.byKey(moneyRecapRowKey('jajan')), findsOneWidget);

      // Pilihan pengguna tetap dihormati sampai ada catatan berikutnya.
      await h.tap(find.text('Masuk').first);
      expect(find.byKey(moneyRecapRowKey('gaji')), findsOneWidget);
      await h.dispose();
    });

    testWidgets('grafik enam bulan memuat bulan lama yang sedang dibuka', (
      tester,
    ) async {
      final h = await MoneyHarness.pump(
        tester,
        size: const Size(390, 2000),
        seed: (db) => seedEntry(db, 'makan', 25000, DateTime(2026, 5, 3)),
      );
      await h.tap(find.text('Rekap'));
      expect(find.text('Enam Bulan Terakhir'), findsOneWidget);
      for (var i = 0; i < 7; i++) {
        await h.tap(find.byKey(moneyPreviousMonthKey));
      }
      expect(find.byKey(moneyChartMonthKey(DateTime(2026, 5))), findsOneWidget);
      expect(find.byKey(moneyChartMonthKey(DateTime(2026, 12))), findsNothing);
      expect(find.text('Enam Bulan sampai Mei 2026'), findsOneWidget);
      await h.dispose();
    });
  });

  for (final language in ['id', 'en']) {
    testWidgets(
      'isi ekstrem tidak meluap di 320 dengan teks 200% ($language)',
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
          find.byType(Scrollable).hitTestable().first,
          const Offset(0, -4000),
        );
        await h.settle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(Scrollable).hitTestable().first,
          const Offset(0, 6000),
        );
        await h.settle();
        await h.tap(find.text(language == 'id' ? 'Rekap' : 'Recap'));
        expect(tester.takeException(), isNull);
        await h.dispose();
      },
    );
  }

  testWidgets('a new user can move to an earlier month', (tester) async {
    final h = await MoneyHarness.pump(tester);
    final button = tester.widget<IconButton>(find.byKey(moneyPreviousMonthKey));
    expect(button.onPressed, isNotNull);
    await h.dispose();
  });

  testWidgets('the recap follows a new expense', (tester) async {
    final h = await MoneyHarness.pump(tester, size: const Size(390, 2000));
    await h.tap(find.text('Rekap'));
    await seedEntry(h.db, 'jajan', 18000, moneyTestNow);
    await h.settle();
    expect(find.byKey(moneyRecapRowKey('jajan')), findsOneWidget);
    await h.dispose();
  });

  testWidgets('the recap shows a new income without switching by hand', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester, size: const Size(390, 2000));
    await h.tap(find.text('Rekap'));
    await seedEntry(h.db, 'gaji', 500000, moneyTestNow);
    await h.settle();
    expect(find.byKey(moneyRecapRowKey('gaji')), findsOneWidget);
    await h.dispose();
  });
}
