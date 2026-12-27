import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/models/money.dart';
import 'package:tazk/data/repositories/money_repository.dart';

void main() {
  late AppDatabase db;
  late MoneyRepository repo;
  final now = DateTime(2026, 12, 27, 13, 5);

  MoneyCategoryInfo builtIn(String key) =>
      kBuiltInMoneyCategories.firstWhere((c) => c.key == key);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = MoneyRepository(db, clock: () => now);
  });

  tearDown(() async => db.close());

  Future<MoneyEntry> add(String key, int amount, DateTime day, [String? note]) =>
      repo.addEntry(
        category: builtIn(key),
        amount: amount,
        day: day,
        note: note,
      );

  test('every built-in category and picker icon has an image file', () {
    final keys = {
      ...kMoneyIconKeys,
      for (final c in kBuiltInMoneyCategories) c.icon,
    };
    expect(kBuiltInMoneyCategories, hasLength(15));
    for (final key in keys) {
      expect(File(moneyIconAsset(key)).existsSync(), isTrue, reason: key);
    }
  });

  group('sisa uang', () {
    test('terbawa lintas bulan dan tahun, termasuk uang awal', () async {
      await repo.setStartingBalance(350000);
      await add('kiriman', 1200000, DateTime(2025, 12, 31));
      await add('makan', 200000, DateTime(2026, 11, 30));
      await add('kos', 650000, DateTime(2026, 12, 2));

      expect(await repo.watchBalance(DateTime(2025, 11)).first, 350000);
      expect(await repo.watchBalance(DateTime(2025, 12)).first, 1550000);
      expect(await repo.watchBalance(DateTime(2026, 11)).first, 1350000);
      expect(await repo.watchBalance(DateTime(2026, 12)).first, 700000);
    });

    test('boleh minus', () async {
      await add('makan', 15000, now);
      expect(await repo.watchBalance(DateTime(2026, 12)).first, -15000);
    });

    test('menampung nominal terbesar tanpa meluap', () async {
      for (var i = 0; i < 3; i++) {
        await add('gaji', kMoneyMaxAmount, now);
      }
      expect(
        await repo.watchBalance(DateTime(2026, 12)).first,
        3 * kMoneyMaxAmount,
      );
    });

    test('mengganti uang awal tidak membuat baris kedua', () async {
      await repo.setStartingBalance(1);
      await repo.setStartingBalance(2);
      expect(await db.select(db.moneySettings).get(), hasLength(1));
      expect(await repo.watchStartingBalance().first, 2);
    });
  });

  group('catatan', () {
    test('daftar bulan hanya memuat bulan itu, terbaru di atas', () async {
      await add('makan', 1, DateTime(2026, 11, 30));
      final a = await add('makan', 2, DateTime(2026, 12, 1));
      final b = await add('jajan', 3, now);
      final c = await add('kos', 4, now);

      final rows = await repo.watchMonth(DateTime(2026, 12)).first;
      expect(rows.map((e) => e.id), [c.id, b.id, a.id]);
    });

    test('jenis masuk atau keluar mengikuti kategorinya', () async {
      expect((await add('gaji', 1, now)).isIncome, isTrue);
      expect((await add('makan', 1, now)).isIncome, isFalse);
    });

    test('jam hanya tampil jika dicatat pada hari yang sama', () async {
      expect(moneyEntryHasTime(await add('makan', 1, now)), isTrue);
      expect(
        moneyEntryHasTime(await add('makan', 1, DateTime(2026, 12, 26))),
        isFalse,
      );
    });

    test('catatan kosong disimpan sebagai null dan spasi dibuang', () async {
      expect((await add('makan', 1, now, '   ')).note, isNull);
      expect((await add('makan', 1, now, ' Nasi telur ')).note, 'Nasi telur');
    });

    test('menolak nominal di luar batas dan hari yang belum lewat', () async {
      for (final amount in [0, -1, kMoneyMaxAmount + 1]) {
        await expectLater(add('makan', amount, now), throwsArgumentError);
      }
      await expectLater(
        add('makan', 1, DateTime(2026, 12, 28)),
        throwsArgumentError,
      );
      expect(await db.select(db.moneyEntries).get(), isEmpty);
    });

    test('ubah menjaga jam saat harinya tetap, lalu bisa diurungkan', () async {
      final before = await add('makan', 15000, now, 'Nasi');
      final after = await repo.updateEntry(
        before,
        category: builtIn('hadiah'),
        amount: 20000,
        day: now,
        note: null,
      );
      expect(after.id, before.id);
      expect(after.isIncome, isTrue);
      expect(after.note, isNull);
      expect(after.occurredAt, before.occurredAt);

      await repo.restoreEntry(before);
      expect(await db.select(db.moneyEntries).get(), [before]);
    });

    test('hapus hanya mengenai satu catatan dan bisa diurungkan', () async {
      final keep = await add('kos', 1, now);
      final gone = await add('makan', 2, now);
      await repo.deleteEntry(gone.id);
      expect(await db.select(db.moneyEntries).get(), [keep]);

      await repo.restoreEntry(gone);
      expect(await db.select(db.moneyEntries).get(), [keep, gone]);
    });

    test('mencatat uang tidak memberi XP', () async {
      await add('makan', 1, now);
      expect(await db.select(db.xpEvents).get(), isEmpty);
    });
  });

  test('total enam bulan berurutan dan bulan kosong bernilai nol', () async {
    await add('gaji', 500, DateTime(2026, 8, 1));
    await add('makan', 200, DateTime(2026, 8, 31));
    await add('makan', 70, DateTime(2026, 12, 27));
    await add('makan', 999, DateTime(2026, 6, 30));

    final totals = await repo.watchMonthTotals(DateTime(2026, 12)).first;
    expect(totals.map((t) => t.month.month), [7, 8, 9, 10, 11, 12]);
    expect(totals[1].income, 500);
    expect(totals[1].expense, 200);
    expect(totals[2].income + totals[2].expense, 0);
    expect(totals.last.expense, 70);
  });

  test('bulan pertama mengikuti catatan paling lama', () async {
    expect(await repo.watchFirstEntryAt().first, isNull);
    await add('makan', 1, now);
    await add('makan', 1, DateTime(2024, 2, 3));
    final first = await repo.watchFirstEntryAt().first;
    expect((first!.year, first.month), (2024, 2));
  });

  group('kategori sendiri', () {
    Future<MoneyCategoryInfo> create(String name,
            {MoneyKind kind = MoneyKind.expense}) =>
        repo.createCategory(
          kind: kind,
          name: name,
          icon: 'servis',
          color: CategoryColor.sage,
        );

    test('dibuat, dipakai, lalu dihapus tanpa merusak catatan lama', () async {
      final servis = await create(' Servis motor ');
      expect(servis.customName, 'Servis motor');
      final entry =
          await repo.addEntry(category: servis, amount: 80000, day: now);
      expect(entry.category, servis.key);

      await repo.deleteCategory(servis.customId!);

      final all = await repo.watchCustomCategories().first;
      expect(all.single.isArchived, isTrue);
      expect(all.single.customName, 'Servis motor');
      expect(await db.select(db.moneyEntries).get(), [entry]);
    });

    test('nama kembar ditolak per jenis, nama bekas boleh dipakai', () async {
      final first = await create('Servis');
      await expectLater(
        create('sERVIS'),
        throwsA(isA<MoneyCategoryNameTaken>()),
      );
      await create('Servis', kind: MoneyKind.income);

      await repo.deleteCategory(first.customId!);
      await create('Servis');
    });

    test('nama kosong atau terlalu panjang ditolak', () async {
      await expectLater(create('  '), throwsArgumentError);
      await expectLater(create('a' * 21), throwsArgumentError);
    });

    test('ubah nama, ikon, dan warna', () async {
      final a = await create('Servis');
      await repo.updateCategory(
        a.customId!,
        name: 'Bengkel',
        icon: 'pulsa',
        color: CategoryColor.sky,
      );
      final row = (await repo.watchCustomCategories().first).single;
      expect(
        (row.customName, row.icon, row.color, row.key),
        ('Bengkel', 'pulsa', CategoryColor.sky, a.key),
      );
    });
  });

  group('kategori untuk widget', () {
    test('memakai bawaan saat belum ada catatan', () async {
      final top = await repo.topExpenseCategories();
      expect(top.map((c) => c.key), ['makan', 'jajan', 'transport']);
    });

    test('urut paling sering dalam 30 hari, tanpa kategori terhapus', () async {
      final gone = await repo.createCategory(
        kind: MoneyKind.expense,
        name: 'Rusak',
        icon: 'servis',
        color: CategoryColor.sage,
      );
      for (var i = 0; i < 3; i++) {
        await repo.addEntry(category: gone, amount: 1, day: now);
        await add('gaji', 1, now);
        await add('tagihan', 1, DateTime(2026, 10, 1));
      }
      await repo.deleteCategory(gone.customId!);
      await add('kuliah', 1, now);
      await add('kuliah', 1, now);
      await add('jajan', 1, now);

      final top = await repo.topExpenseCategories();
      expect(top.map((c) => c.key), ['kuliah', 'jajan', 'makan']);
    });
  });
}
