import 'enums.dart';

/// Direction of a money category. Stored by index in `money_categories.kind`,
/// so the order is part of the schema.
enum MoneyKind { expense, income }

/// Largest single amount, in whole rupiah.
const int kMoneyMaxAmount = 9999999999;

const int kMoneyNoteMaxLength = 100;
const int kMoneyCategoryNameMaxLength = 20;

/// Days of history that decide which categories the quick-add widget shows.
const int kMoneyWidgetWindowDays = 30;

const String _customKeyPrefix = 'custom:';

String moneyCustomKey(int id) => '$_customKeyPrefix$id';

/// A category the user can pick: one of the built-ins, or a row of
/// `money_categories` when [customId] is set.
///
/// [key] is what `money_entries.category` stores. Built-in names are localized
/// in the UI (`moneyCategoryName`), so only custom ones carry [customName].
class MoneyCategoryInfo {
  const MoneyCategoryInfo({
    required this.key,
    required this.kind,
    required this.icon,
    required this.color,
    this.customId,
    this.customName,
    this.isArchived = false,
  });

  final String key;
  final MoneyKind kind;
  final String icon;
  final CategoryColor color;
  final int? customId;
  final String? customName;

  /// Deleted by the user: gone from the picker, still named in old entries.
  final bool isArchived;

  bool get isIncome => kind == MoneyKind.income;
}

String moneyIconAsset(String icon) => 'assets/money/$icon.webp';

MoneyCategoryInfo _builtIn(
  String key,
  CategoryColor color, [
  MoneyKind kind = MoneyKind.expense,
]) =>
    MoneyCategoryInfo(key: key, kind: kind, icon: key, color: color);

/// Built-ins in picker order. The keys are stored in user data and backups:
/// never rename one, only add.
final List<MoneyCategoryInfo> kBuiltInMoneyCategories = List.unmodifiable([
  _builtIn('makan', CategoryColor.honey),
  _builtIn('jajan', CategoryColor.rose),
  _builtIn('transport', CategoryColor.sky),
  _builtIn('kos', CategoryColor.sage),
  _builtIn('belanja', CategoryColor.plum),
  _builtIn('kuliah', CategoryColor.sand),
  _builtIn('hiburan', CategoryColor.sky),
  _builtIn('sehat', CategoryColor.rose),
  _builtIn('tagihan', CategoryColor.honey),
  _builtIn('lain', CategoryColor.sand),
  _builtIn('kiriman', CategoryColor.honey, MoneyKind.income),
  _builtIn('gaji', CategoryColor.sage, MoneyKind.income),
  _builtIn('sampingan', CategoryColor.sky, MoneyKind.income),
  _builtIn('hadiah', CategoryColor.rose, MoneyKind.income),
  _builtIn('masuklain', CategoryColor.sand, MoneyKind.income),
]);

/// Icons offered for a custom category: the ones no built-in uses come first.
const List<String> kMoneyIconKeys = [
  'servis',
  'pulsa',
  'baju',
  'olahraga',
  'hewan',
  'tabungan',
  'perjalanan',
  'cantik',
  'donasi',
  'makan',
  'jajan',
  'transport',
  'kos',
  'belanja',
  'kuliah',
  'hiburan',
  'sehat',
  'tagihan',
  'lain',
  'kiriman',
  'gaji',
  'sampingan',
  'hadiah',
  'masuklain',
];

/// Categories the widget falls back to before there is any history.
const List<String> kMoneyWidgetDefaults = ['makan', 'jajan', 'transport'];

/// Finds the category behind an entry. A key this version does not know (for
/// example from a newer backup) still shows up, under "Lainnya".
MoneyCategoryInfo resolveMoneyCategory(
  String key, {
  required bool isIncome,
  required Iterable<MoneyCategoryInfo> custom,
}) {
  for (final category in kBuiltInMoneyCategories) {
    if (category.key == key) return category;
  }
  for (final category in custom) {
    if (category.key == key) return category;
  }
  final fallback = isIncome ? 'masuklain' : 'lain';
  return kBuiltInMoneyCategories.firstWhere((c) => c.key == fallback);
}

/// Income and expense of one calendar month.
class MoneyMonthTotal {
  const MoneyMonthTotal({
    required this.month,
    required this.income,
    required this.expense,
  });

  final DateTime month;
  final int income;
  final int expense;
}

/// A custom category of the same kind already uses this name.
class MoneyCategoryNameTaken implements Exception {
  const MoneyCategoryNameTaken(this.name);

  final String name;

  @override
  String toString() => 'MoneyCategoryNameTaken: $name';
}
