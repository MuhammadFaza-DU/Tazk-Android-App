import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_scaffold.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/money.dart';
import 'package:tazk/data/repositories/money_repository.dart';
import 'package:tazk/features/money/money_category_grid.dart';
import 'package:tazk/features/money/money_category_sheets.dart';
import 'package:tazk/features/money/money_entry_screen.dart';
import 'package:tazk/features/money/money_keypad.dart';
import 'package:tazk/features/money/money_screen.dart';

import 'money_harness.dart';

/// Holds or fails writes on demand.
class _StubbornRepository extends MoneyRepository {
  _StubbornRepository(super.db) : super(clock: () => moneyTestNow);

  Completer<void>? hold;
  bool fail = false;

  @override
  Future<MoneyEntry> addEntry({
    required MoneyCategoryInfo category,
    required int amount,
    required DateTime day,
    String? note,
  }) async {
    await hold?.future;
    if (fail) throw StateError('disk full');
    return super.addEntry(
      category: category,
      amount: amount,
      day: day,
      note: note,
    );
  }
}

void main() {
  String amount(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(moneyAmountKey)).data!;

  Future<void> press(MoneyHarness h, List<MoneyPadKey> keys) async {
    for (final key in keys) {
      await h.tester.tap(find.byKey(moneyPadKeyKey(key)));
      await h.tester.pump();
    }
  }

  Future<void> fill(MoneyHarness h) async {
    await h.tap(find.byKey(moneyAddButtonKey));
    await h.tap(find.byKey(moneyCategoryTileKey('jajan')));
    await press(h, const [
      MoneyPadKey.one,
      MoneyPadKey.eight,
      MoneyPadKey.tripleZero,
    ]);
  }

  testWidgets('papan angka tidak meloncat saat jenis diganti di layar pendek', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester, size: const Size(844, 360));
    await h.tap(find.byKey(moneyAddButtonKey));
    double top() => tester.getTopLeft(find.byKey(moneyAmountKey)).dy;
    final before = top();
    await tester.tap(find.text('Uang Masuk').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 8));
    expect(top(), moreOrLessEquals(before, epsilon: 6));
    await h.settle();
    expect(top(), lessThan(before - 40));
    await h.dispose();
  });

  testWidgets('tombol simpan menyebut apa yang kurang, lalu mencatat dan bisa '
      'diurungkan', (tester) async {
    final h = await MoneyHarness.pump(tester);
    await h.tap(find.byKey(moneyAddButtonKey));
    expect(find.text('Pilih Kategori'), findsOneWidget);
    await h.tap(find.byKey(moneySaveKey));
    expect(find.byType(MoneyEntryScreen), findsOneWidget);

    await h.tap(find.byKey(moneyCategoryTileKey('jajan')));
    expect(find.text('Isi Nominal'), findsOneWidget);
    await press(h, const [
      MoneyPadKey.one,
      MoneyPadKey.eight,
      MoneyPadKey.tripleZero,
    ]);
    expect(amount(tester), 'Rp18.000');
    await tester.enterText(find.byKey(moneyNoteFieldKey), 'Es kopi');
    await h.tap(find.byKey(moneySaveKey));

    expect(find.byType(MoneyEntryScreen), findsNothing);
    expect(find.text('Jajan Rp18.000 tercatat'), findsOneWidget);
    final saved = (await h.entries()).single;
    expect(
      (saved.category, saved.amount, saved.isIncome, saved.note),
      ('jajan', 18000, false, 'Es kopi'),
    );

    // Tombol Catat naik, tidak tertutup pesannya.
    expect(find.byKey(moneyAddButtonKey).hitTestable(), findsOneWidget);
    await h.tap(find.text('Urungkan'));
    expect(await h.entries(), isEmpty);
    await h.dispose();
  });

  testWidgets('pesan tersimpan hilang sendiri walau punya tombol', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester);
    await fill(h);
    await h.tap(find.byKey(moneySaveKey));
    expect(find.text('Urungkan'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await h.settle();
    expect(find.text('Urungkan'), findsNothing);
    await h.dispose();
  });

  testWidgets('tombol angka: nol di depan, hapus, dan batas nominal', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester);
    await h.tap(find.byKey(moneyAddButtonKey));
    await press(h, const [MoneyPadKey.tripleZero, MoneyPadKey.zero]);
    expect(amount(tester), 'Rp0');
    await press(h, const [
      MoneyPadKey.seven,
      MoneyPadKey.doubleZero,
      MoneyPadKey.backspace,
    ]);
    expect(amount(tester), 'Rp70');
    await press(h, [
      MoneyPadKey.backspace,
      MoneyPadKey.backspace,
      MoneyPadKey.backspace,
      for (var i = 0; i < 12; i++) MoneyPadKey.nine,
    ]);
    expect(amount(tester), 'Rp9.999.999.999');
    await h.dispose();
  });

  testWidgets('dua ketukan cepat pada Simpan membuat satu catatan', (
    tester,
  ) async {
    late _StubbornRepository repo;
    final h = await MoneyHarness.pump(
      tester,
      repository: (db) => repo = _StubbornRepository(db),
    );
    await fill(h);
    repo.hold = Completer<void>();
    await tester.tap(find.byKey(moneySaveKey));
    await tester.tap(find.byKey(moneySaveKey));
    await tester.pump();
    await tester.tap(find.byKey(moneySaveKey), warnIfMissed: false);
    repo.hold!.complete();
    await tester.pump();
    // Layar sedang menutup; ketukan ketiga tidak boleh menutup layar utama.
    await tester.tap(find.byKey(moneySaveKey), warnIfMissed: false);
    await h.settle();

    expect(await h.entries(), hasLength(1));
    expect(find.byType(MoneyScreen), findsOneWidget);
    await h.dispose();
  });

  testWidgets('kembali saat penyimpanan berjalan tidak menutup layar utama', (
    tester,
  ) async {
    late _StubbornRepository repo;
    final h = await MoneyHarness.pump(
      tester,
      repository: (db) => repo = _StubbornRepository(db),
    );
    await fill(h);
    repo.hold = Completer<void>();
    await tester.tap(find.byKey(moneySaveKey));
    await tester.tap(find.byKey(appScaffoldBackKey));
    await tester.pump(const Duration(milliseconds: 50));
    repo.hold!.complete();
    await h.settle();
    expect(find.byType(MoneyScreen), findsOneWidget);
    expect(await h.entries(), hasLength(1));
    await h.dispose();
  });

  testWidgets('gagal menyimpan: isian tetap ada dan bisa dicoba lagi', (
    tester,
  ) async {
    late _StubbornRepository repo;
    final h = await MoneyHarness.pump(
      tester,
      repository: (db) => repo = _StubbornRepository(db),
    );
    await fill(h);
    repo.fail = true;
    await h.tap(find.byKey(moneySaveKey));
    expect(find.text('Belum tersimpan. Coba lagi.'), findsOneWidget);
    expect(amount(tester), 'Rp18.000');
    expect(await h.entries(), isEmpty);

    repo.fail = false;
    await tester.pump(const Duration(seconds: 5));
    await h.settle();
    await h.tap(find.byKey(moneySaveKey));
    expect(await h.entries(), hasLength(1));
    await h.dispose();
  });

  testWidgets('ubah dan hapus, keduanya bisa diurungkan', (tester) async {
    late int id;
    final h = await MoneyHarness.pump(
      tester,
      seed: (db) async {
        id = await seedEntry(
          db,
          'makan',
          15000,
          DateTime(2026, 12, 27, 7, 40),
          note: 'Nasi telur',
        );
      },
    );
    final before = (await h.entries()).single;

    await h.tap(find.byKey(moneyEntryKey(id)));
    expect(amount(tester), 'Rp15.000');
    expect(find.text('Nasi telur'), findsWidgets);
    await h.tap(find.byKey(moneyDateButtonKey));
    await h.tap(find.text('Kemarin'));
    await press(h, const [MoneyPadKey.zero]);
    await h.tap(find.byKey(moneySaveKey));
    expect(find.text('Perubahan tersimpan'), findsOneWidget);
    final after = (await h.entries()).single;
    expect((after.amount, after.occurredAt.day), (150000, 26));
    await h.tap(find.text('Urungkan'));
    expect(await h.entries(), [before]);

    await h.tap(find.byKey(moneyEntryKey(id)));
    await h.tap(find.byKey(moneyDeleteButtonKey));
    expect(await h.entries(), isEmpty);
    await h.tap(find.text('Urungkan'));
    expect(await h.entries(), [before]);
    await h.dispose();
  });

  testWidgets('ganti jenis mengosongkan kategori dan mengganti pilihannya', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester);
    await fill(h);
    await h.tap(find.text('Uang Masuk').last);
    expect(find.byKey(moneyCategoryTileKey('jajan')), findsNothing);
    expect(find.text('Pilih Kategori'), findsOneWidget);
    await h.tap(find.byKey(moneyCategoryTileKey('kiriman')));
    await h.tap(find.byKey(moneySaveKey));
    expect((await h.entries()).single.isIncome, isTrue);
    await h.dispose();
  });

  testWidgets('kategori sendiri: buat, langsung terpilih, ubah, lalu hapus', (
    tester,
  ) async {
    final h = await MoneyHarness.pump(tester);
    await h.tap(find.byKey(moneyAddButtonKey));
    await h.tap(find.byKey(moneyCategoryAddTileKey));
    // Belum ada kategori sendiri, jadi langsung ke form.
    await tester.enterText(find.byKey(moneyCategoryNameKey), 'Servis motor');
    await tester.pump();
    await h.tap(find.byKey(moneyCategoryIconKey('hewan')));
    await h.tap(find.byKey(moneyCategorySaveKey));

    final row = (await h.db.select(h.db.moneyCategories).get()).single;
    expect((row.name, row.icon), ('Servis motor', 'hewan'));
    expect(find.text('Isi Nominal'), findsOneWidget);

    // Nama kembar: pesan muncul, lembar tetap terbuka.
    await h.tap(find.byKey(moneyCategoryAddTileKey));
    await h.tap(find.byKey(moneyCategoryNewKey));
    await tester.enterText(find.byKey(moneyCategoryNameKey), 'servis MOTOR');
    await tester.pump();
    await h.tap(find.byKey(moneyCategorySaveKey));
    expect(find.text('Nama kategori itu sudah dipakai'), findsOneWidget);
    await tester.enterText(find.byKey(moneyCategoryNameKey), 'Bensin');
    await tester.pump();
    await h.tap(find.byKey(moneyCategorySaveKey));
    expect(find.byKey(moneyCategoryNameKey), findsNothing);

    // Hapus yang sedang terpilih: pilihannya ikut lepas.
    final bensin = (await h.db.select(h.db.moneyCategories).get()).last;
    await h.tap(find.byKey(moneyCategoryAddTileKey));
    await h.tap(find.byKey(moneyCategoryOwnKey(bensin.id)));
    await h.tap(find.byKey(moneyCategoryDeleteKey));
    await h.tap(find.text('Hapus').last);
    expect(find.text('Bensin'), findsNothing);
    expect(find.text('Servis motor'), findsOneWidget);
    expect(find.text('Pilih Kategori'), findsOneWidget);
    await h.dispose();
  });

  testWidgets('kategori terhapus tetap bisa dipertahankan saat mengubah '
      'catatan lama', (tester) async {
    late int id;
    final h = await MoneyHarness.pump(tester);
    final category = await h.repo.createCategory(
      kind: MoneyKind.expense,
      name: 'Rusak',
      icon: 'servis',
      color: kBuiltInMoneyCategories.first.color,
    );
    id = (await h.repo.addEntry(
      category: category,
      amount: 5,
      day: moneyTestNow,
    )).id;
    await h.repo.deleteCategory(category.customId!);
    await h.settle();

    await h.tap(find.byKey(moneyEntryKey(id)));
    expect(find.byKey(moneyCategoryTileKey(category.key)), findsOneWidget);
    await press(h, const [MoneyPadKey.zero]);
    await h.tap(find.byKey(moneySaveKey));
    expect((await h.entries()).single.category, category.key);

    await h.tap(find.byKey(moneyAddButtonKey));
    expect(find.byKey(moneyCategoryTileKey(category.key)), findsNothing);
    await h.dispose();
  });

  testWidgets(
    'keyboard di HP pendek: catatan tetap fokus dan Simpan terjangkau',
    (tester) async {
      final h = await MoneyHarness.pump(tester, size: const Size(320, 640));
      await fill(h);
      await h.tap(find.byKey(moneyNoteFieldKey));
      // Papan ketik naik bertahap seperti di HP.
      for (final inset in [60.0, 180.0, 300.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: inset);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await h.settle();
      expect(tester.takeException(), isNull);
      expect(find.byType(MoneyKeypad), findsNothing);
      final field = tester.state<EditableTextState>(
        find.descendant(
          of: find.byKey(moneyNoteFieldKey),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.widget.focusNode.hasFocus, isTrue);
      tester.testTextInput.enterText('Es kopi');
      await tester.pump();
      await h.tap(find.byKey(moneySaveKey));
      expect((await h.entries()).single.note, 'Es kopi');
      await h.dispose();
    },
  );

  for (final (name, size, scale) in [
    ('320 dengan teks 200%', const Size(320, 640), 2.0),
    ('mendatar', const Size(800, 360), 1.0),
    ('mendatar dengan teks 200%', const Size(640, 320), 2.0),
  ]) {
    testWidgets('semua kontrol terjangkau: $name', (tester) async {
      final h = await MoneyHarness.pump(tester, size: size, textScale: scale);
      await h.tap(find.byKey(moneyAddButtonKey));
      expect(tester.takeException(), isNull);
      await h.tap(find.byKey(moneyCategoryTileKey('lain')));
      for (final key in [MoneyPadKey.five, MoneyPadKey.tripleZero]) {
        await h.tap(find.byKey(moneyPadKeyKey(key)));
      }
      await h.tap(find.byKey(moneySaveKey));
      expect(tester.takeException(), isNull);
      expect((await h.entries()).single.amount, 5000);
      await h.dispose();
    });
  }

  testWidgets('target sentuh minimal 48', (tester) async {
    final h = await MoneyHarness.pump(tester, size: const Size(320, 640));
    await h.tap(find.byKey(moneyAddButtonKey));
    for (final key in [
      moneySaveKey,
      moneyDateButtonKey,
      moneyCategoryTileKey('makan'),
      for (final key in MoneyPadKey.values) moneyPadKeyKey(key),
    ]) {
      final size = tester.getSize(find.byKey(key));
      expect(size.shortestSide, greaterThanOrEqualTo(48), reason: '$key');
    }
    await h.dispose();
  });
}
