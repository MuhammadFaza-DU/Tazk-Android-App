import 'package:flutter/services.dart';

import '../../data/models/money.dart';

/// Rupiah as shown everywhere: `Rp1.704.000` in Indonesian, `Rp1,704,000` in
/// English, with a real minus sign in front when negative.
String formatMoney(int amount, String languageCode) =>
    '${amount < 0 ? '−' : ''}Rp${groupDigits(amount.abs(), languageCode)}';

/// Compact form for tight spots such as the donut: `Rp1,7 jt`, `Rp2,4 M`
/// (Indonesian) or `Rp1.7M`, `Rp2.4B` (English). Below a million it is exact.
String formatMoneyShort(int amount, String languageCode) {
  final english = languageCode == 'en';
  final abs = amount.abs();
  // Round to one decimal first, so 999.960.000 becomes 1 M, not 1.000 jt.
  final millionTenths = (abs / 100000).round();
  if (abs < 1000000) return formatMoney(amount, languageCode);

  final (tenths, unit) = millionTenths >= 10000
      ? ((abs / 100000000).round(), english ? 'B' : ' M')
      : (millionTenths, english ? 'M' : ' jt');
  final whole = groupDigits(tenths ~/ 10, languageCode);
  final decimal = tenths % 10 == 0 ? '' : '${english ? '.' : ','}${tenths % 10}';
  return '${amount < 0 ? '−' : ''}Rp$whole$decimal$unit';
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
