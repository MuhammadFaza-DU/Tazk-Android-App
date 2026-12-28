import 'package:flutter/services.dart';

import '../../data/models/money.dart';

/// Rupiah as shown everywhere: `Rp1.704.000` in Indonesian, `Rp1,704,000` in
/// English, with a real minus sign in front when negative.
String formatMoney(int amount, String languageCode) =>
    '${amount < 0 ? '−' : ''}Rp${groupDigits(amount.abs(), languageCode)}';

/// Compact form for tight spots such as the donut: `Rp1,05 jt`, `Rp2,4 M`
/// (Indonesian) or `Rp1.05M`, `Rp2.4B` (English). Below a million it is exact.
/// Never rounded: digits past the second decimal are left out.
String formatMoneyShort(int amount, String languageCode) {
  final english = languageCode == 'en';
  final abs = amount.abs();
  if (abs < 1000000) return formatMoney(amount, languageCode);

  final (hundredths, unit) = abs < 1000000000
      ? (abs ~/ 10000, english ? 'M' : ' jt')
      : (abs ~/ 10000000, english ? 'B' : ' M');
  final whole = groupDigits(hundredths ~/ 100, languageCode);
  final decimals = (hundredths % 100)
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  final point = decimals.isEmpty ? '' : (english ? '.' : ',');
  return '${amount < 0 ? '−' : ''}Rp$whole$point$decimals$unit';
}

String groupDigits(int value, String languageCode) {
  final digits = value.toString();
  final separator = languageCode == 'en' ? ',' : '.';
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(separator);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Reads the digits back out of a formatted amount. Empty means zero.
int parseMoney(String text) =>
    int.tryParse(text.replaceAll(RegExp(r'\D'), '')) ?? 0;

/// Keeps a text field formatted as rupiah while the user types, with the
/// cursor staying next to the same digit.
class MoneyInputFormatter extends TextInputFormatter {
  const MoneyInputFormatter(this.languageCode);

  final String languageCode;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final hasDigit = newValue.text.contains(RegExp(r'\d'));
    if (!hasDigit) return TextEditingValue.empty;
    final amount = parseMoney(newValue.text);
    if (amount > kMoneyMaxAmount) return oldValue;

    final text = formatMoney(amount, languageCode);
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    final digitsAfter =
        newValue.text.substring(cursor).replaceAll(RegExp(r'\D'), '').length;
    var offset = text.length;
    for (var left = digitsAfter; left > 0 && offset > 2; offset--) {
      if (RegExp(r'\d').hasMatch(text[offset - 1])) left--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
