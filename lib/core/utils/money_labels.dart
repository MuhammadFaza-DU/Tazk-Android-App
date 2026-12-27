import 'package:intl/intl.dart';

import '../../data/models/money.dart';
import '../../l10n/app_localizations.dart';

/// Display name of a category: the user's own text, or the localized built-in.
String moneyCategoryName(AppLocalizations l10n, MoneyCategoryInfo category) {
  return category.customName ??
      switch (category.key) {
        'makan' => l10n.moneyCatMakan,
        'jajan' => l10n.moneyCatJajan,
        'transport' => l10n.moneyCatTransport,
        'kos' => l10n.moneyCatKos,
        'belanja' => l10n.moneyCatBelanja,
        'kuliah' => l10n.moneyCatKuliah,
        'hiburan' => l10n.moneyCatHiburan,
        'sehat' => l10n.moneyCatSehat,
        'tagihan' => l10n.moneyCatTagihan,
        'kiriman' => l10n.moneyCatKiriman,
        'gaji' => l10n.moneyCatGaji,
        'sampingan' => l10n.moneyCatSampingan,
        'hadiah' => l10n.moneyCatHadiah,
        _ => l10n.moneyCatLain,
      };
}

/// What a screen reader says for an icon in the category form.
String moneyIconName(AppLocalizations l10n, String icon) => switch (icon) {
      'servis' => l10n.moneyIconServis,
      'pulsa' => l10n.moneyIconPulsa,
      'baju' => l10n.moneyIconBaju,
      'olahraga' => l10n.moneyIconOlahraga,
      'hewan' => l10n.moneyIconHewan,
      'tabungan' => l10n.moneyIconTabungan,
      'perjalanan' => l10n.moneyIconPerjalanan,
      'cantik' => l10n.moneyIconCantik,
      'donasi' => l10n.moneyIconDonasi,
      'masuklain' => l10n.moneyKindIn,
      _ => moneyCategoryName(
          l10n,
          kBuiltInMoneyCategories.firstWhere(
            (c) => c.icon == icon,
            orElse: () => kBuiltInMoneyCategories.first,
          ),
        ),
    };

/// Full month name, with the year only when it is not [today]'s.
String moneyMonthName(AppLocalizations l10n, DateTime month, DateTime today) =>
    DateFormat(
      month.year == today.year ? 'MMMM' : 'MMMM yyyy',
      l10n.localeName,
    ).format(month);

/// "Hari ini", "Kemarin", or null for any older day.
String? moneyRelativeDay(AppLocalizations l10n, DateTime day, DateTime today) {
  final days = DateTime.utc(today.year, today.month, today.day)
      .difference(DateTime.utc(day.year, day.month, day.day))
      .inDays;
  return switch (days) {
    0 => l10n.moneyToday,
    1 => l10n.moneyYesterday,
    _ => null,
  };
}
