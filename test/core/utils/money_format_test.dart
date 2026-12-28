import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/core/utils/money_format.dart';
import 'package:tazk/data/models/money.dart';

void main() {
  test('rupiah penuh dalam dua bahasa, termasuk minus dan nol', () {
    expect(formatMoney(0, 'id'), 'Rp0');
    expect(formatMoney(999, 'id'), 'Rp999');
    expect(formatMoney(1704000, 'id'), 'Rp1.704.000');
    expect(formatMoney(1704000, 'en'), 'Rp1,704,000');
    expect(formatMoney(-15000, 'id'), '−Rp15.000');
    expect(formatMoney(kMoneyMaxAmount, 'id'), 'Rp9.999.999.999');
  });

  test('rupiah ringkas memuat dua desimal tanpa dibulatkan', () {
    expect(formatMoneyShort(999999, 'id'), 'Rp999.999');
    expect(formatMoneyShort(1000000, 'id'), 'Rp1 jt');
    expect(formatMoneyShort(1050000, 'id'), 'Rp1,05 jt');
    expect(formatMoneyShort(1050000, 'en'), 'Rp1.05M');
    expect(formatMoneyShort(1099999, 'id'), 'Rp1,09 jt');
    expect(formatMoneyShort(999999999, 'id'), 'Rp999,99 jt');
    expect(formatMoneyShort(1000000000, 'id'), 'Rp1 M');
    expect(formatMoneyShort(7847067891, 'id'), 'Rp7,84 M');
    expect(formatMoneyShort(7847067891, 'en'), 'Rp7.84B');
    expect(formatMoneyShort(1234500000000, 'id'), 'Rp1.234,5 M');
    expect(formatMoneyShort(-2500000, 'id'), '−Rp2,5 jt');
  });

  group('MoneyInputFormatter', () {
    const formatter = MoneyInputFormatter('id');

    TextEditingValue type(String old, String text, [int? cursor]) =>
        formatter.formatEditUpdate(
          TextEditingValue(text: old),
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: cursor ?? text.length),
          ),
        );

    test('memberi titik sambil diketik dan kosong saat angkanya habis', () {
      expect(type('', '5').text, 'Rp5');
      expect(type('Rp500', 'Rp5000').text, 'Rp5.000');
      expect(type('Rp5', 'Rp').text, '');
      expect(type('', '007').text, 'Rp7');
    });

    test('kursor tetap di samping angka yang sama', () {
      // "Rp1.2|34" + 9 di tengah.
      final value = type('Rp1.234', 'Rp1.2934', 6);
      expect(value.text, 'Rp12.934');
      expect(value.selection.end, 'Rp12.9'.length);
    });

    test('menolak lebih dari nominal terbesar', () {
      expect(type('Rp9.999.999.999', 'Rp9.999.999.9999').text,
          'Rp9.999.999.999');
    });

    test('nilai yang ditampilkan terbaca kembali sebagai angka yang sama', () {
      for (final amount in [0, 7, 1000, 350000, kMoneyMaxAmount]) {
        expect(parseMoney(formatMoney(amount, 'id')), amount);
        expect(parseMoney(formatMoney(amount, 'en')), amount);
      }
    });
  });
}
