import 'package:drift/drift.dart';

import '../database/database.dart';
import '../models/enums.dart';
import '../models/money.dart';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Whether the entry's clock time is real. An entry written for an earlier day
/// carries the time it was typed, which says nothing about the purchase.
bool moneyEntryHasTime(MoneyEntry entry) =>
    _sameDay(entry.occurredAt, entry.createdAt);

/// Data layer for money tracking: entries, the starting balance, and the
/// user's own categories.
class MoneyRepository {
  MoneyRepository(this._db, {DateTime Function()? clock, this.onChanged})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Runs after a write that can change what the quick-add widget shows.
  final void Function()? onChanged;

  // ---------------------------------------------------------------- balance

  /// Starting balance plus everything recorded up to the end of [month].
  Stream<int> watchBalance(DateTime month) {
    return _db
        .customSelect(
          'SELECT '
          'COALESCE((SELECT starting_balance FROM money_settings LIMIT 1), 0) + '
          'COALESCE((SELECT SUM(CASE WHEN is_income THEN amount ELSE -amount END) '
          'FROM money_entries WHERE occurred_at < ?), 0) AS balance',
          variables: [
            Variable<DateTime>(DateTime(month.year, month.month + 1)),
          ],
          readsFrom: {_db.moneyEntries, _db.moneySettings},
        )
        .watchSingle()
        .map((row) => row.read<int>('balance'));
  }

  Stream<int> watchStartingBalance() {
    return _db
        .select(_db.moneySettings)
        .watchSingleOrNull()
        .map((row) => row?.startingBalance ?? 0);
  }

  Future<void> setStartingBalance(int amount) async {
    if (amount < 0 || amount > kMoneyMaxAmount) {
      throw ArgumentError.value(amount, 'amount', 'Out of range');
    }
    await _db.transaction(() async {
      final row = MoneySettingsCompanion(startingBalance: Value(amount));
      final updated = await _db.update(_db.moneySettings).write(row);
      if (updated == 0) await _db.into(_db.moneySettings).insert(row);
    });
  }

  // ---------------------------------------------------------------- entries

  /// Entries of [month], newest first.
  Stream<List<MoneyEntry>> watchMonth(DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return (_db.select(_db.moneyEntries)
          ..where((e) =>
              e.occurredAt.isBiggerOrEqualValue(start) &
              e.occurredAt.isSmallerThanValue(end))
          ..orderBy([
            (e) => OrderingTerm.desc(e.occurredAt),
            (e) => OrderingTerm.desc(e.id),
          ]))
        .watch();
  }

  /// Every entry, newest first.
  Stream<List<MoneyEntry>> watchAll() {
    return (_db.select(_db.moneyEntries)
          ..orderBy([
            (e) => OrderingTerm.desc(e.occurredAt),
            (e) => OrderingTerm.desc(e.id),
          ]))
        .watch();
  }

  /// Totals of the [count] months ending at [month], oldest first.
  Stream<List<MoneyMonthTotal>> watchMonthTotals(
    DateTime month, {
    int count = 6,
  }) {
    final start = DateTime(month.year, month.month - count + 1);
    final end = DateTime(month.year, month.month + 1);
    return (_db.select(_db.moneyEntries)
          ..where((e) =>
              e.occurredAt.isBiggerOrEqualValue(start) &
              e.occurredAt.isSmallerThanValue(end)))
        .watch()
        .map((entries) {
      final income = List.filled(count, 0);
      final expense = List.filled(count, 0);
      for (final entry in entries) {
        final at = entry.occurredAt;
        final slot = (at.year - start.year) * 12 + at.month - start.month;
        (entry.isIncome ? income : expense)[slot] += entry.amount;
      }
      return [
        for (var i = 0; i < count; i++)
          MoneyMonthTotal(
            month: DateTime(start.year, start.month + i),
            income: income[i],
            expense: expense[i],
          ),
      ];
    });
  }

  /// Oldest entry, which bounds how far back the month picker goes.
  Stream<DateTime?> watchFirstEntryAt() {
    final first = _db.moneyEntries.occurredAt.min();
    return (_db.selectOnly(_db.moneyEntries)..addColumns([first]))
        .watchSingle()
        .map((row) => row.read(first));
  }

  Future<MoneyEntry> addEntry({
    required MoneyCategoryInfo category,
    required int amount,
    required DateTime day,
    String? note,
  }) async {
    final now = _clock();
    _validate(amount, day, now);
    final entry = await _db.into(_db.moneyEntries).insertReturning(
          MoneyEntriesCompanion.insert(
            category: category.key,
            isIncome: category.isIncome,
            amount: amount,
            occurredAt: _at(day, now),
            note: Value(_cleanNote(note)),
            createdAt: Value(now),
          ),
        );
    onChanged?.call();
    return entry;
  }

  Future<MoneyEntry> updateEntry(
    MoneyEntry entry, {
    required MoneyCategoryInfo category,
    required int amount,
    required DateTime day,
    String? note,
  }) async {
    _validate(amount, day, _clock());
    final updated = entry.copyWith(
      category: category.key,
      isIncome: category.isIncome,
      amount: amount,
      occurredAt: _at(day, entry.occurredAt),
      note: Value(_cleanNote(note)),
    );
    await _db.update(_db.moneyEntries).replace(updated);
    onChanged?.call();
    return updated;
  }

  Future<void> deleteEntry(int id) async {
    await (_db.delete(_db.moneyEntries)..where((e) => e.id.equals(id))).go();
    onChanged?.call();
  }

  /// Puts [entry] back exactly as it was. Backs "Urungkan" for both a delete
  /// and an edit, and running it twice changes nothing.
  Future<void> restoreEntry(MoneyEntry entry) async {
    await _db.into(_db.moneyEntries).insertOnConflictUpdate(entry);
    onChanged?.call();
  }

  static DateTime _at(DateTime day, DateTime time) => DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
        time.second,
      );

  static void _validate(int amount, DateTime day, DateTime now) {
    if (amount < 1 || amount > kMoneyMaxAmount) {
      throw ArgumentError.value(amount, 'amount', 'Out of range');
    }
    if (DateTime(day.year, day.month, day.day).isAfter(now)) {
      throw ArgumentError.value(day, 'day', 'Must not be in the future');
    }
  }

  static String? _cleanNote(String? note) {
    final trimmed = note?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.length > kMoneyNoteMaxLength
        ? trimmed.substring(0, kMoneyNoteMaxLength)
        : trimmed;
  }

  // ------------------------------------------------------------- categories

  /// Every custom category, archived ones included, oldest first.
  Stream<List<MoneyCategoryInfo>> watchCustomCategories() {
    return (_db.select(_db.moneyCategories)
          ..orderBy([(c) => OrderingTerm.asc(c.id)]))
        .watch()
        .map((rows) => [for (final row in rows) _info(row)]);
  }

  Future<MoneyCategoryInfo> createCategory({
    required MoneyKind kind,
    required String name,
    required String icon,
    required CategoryColor color,
  }) async {
    final trimmed = _validName(name);
    return _db.transaction(() async {
      await _requireFreeName(trimmed, kind);
      return _info(
        await _db.into(_db.moneyCategories).insertReturning(
              MoneyCategoriesCompanion.insert(
                kind: kind,
                name: trimmed,
                icon: icon,
                color: color,
              ),
            ),
      );
    });
  }

  /// The kind stays fixed: changing it would silently turn old expenses into
  /// income.
  Future<void> updateCategory(
    int id, {
    required String name,
    required String icon,
    required CategoryColor color,
  }) async {
    final trimmed = _validName(name);
    await _db.transaction(() async {
      final row = await (_db.select(_db.moneyCategories)
            ..where((c) => c.id.equals(id)))
          .getSingle();
      await _requireFreeName(trimmed, row.kind, excludingId: id);
      await _db.update(_db.moneyCategories).replace(
            row.copyWith(name: trimmed, icon: icon, color: color),
          );
    });
    onChanged?.call();
  }

  /// Hides the category from the picker. The row stays so that old entries
  /// keep their name and icon.
  Future<void> deleteCategory(int id) async {
    await (_db.update(_db.moneyCategories)..where((c) => c.id.equals(id)))
        .write(const MoneyCategoriesCompanion(isArchived: Value(true)));
    onChanged?.call();
  }

  /// The [limit] expense categories used most in the last
  /// [kMoneyWidgetWindowDays] days, padded with the defaults.
  Future<List<MoneyCategoryInfo>> topExpenseCategories({int limit = 3}) async {
    final now = _clock();
    final since =
        DateTime(now.year, now.month, now.day - kMoneyWidgetWindowDays);
    final rows = await _db.customSelect(
      'SELECT category FROM money_entries '
      'WHERE is_income = 0 AND occurred_at >= ? '
      'GROUP BY category ORDER BY COUNT(*) DESC, MAX(occurred_at) DESC',
      variables: [Variable<DateTime>(since)],
      readsFrom: {_db.moneyEntries},
    ).get();
    final available = {
      for (final c in kBuiltInMoneyCategories) c.key: c,
      for (final row in await (_db.select(_db.moneyCategories)
            ..where((c) => c.isArchived.equals(false)))
          .get())
        moneyCustomKey(row.id): _info(row),
    };
    final keys = {
      for (final row in rows) row.read<String>('category'),
      ...kMoneyWidgetDefaults,
    };
    return [
      for (final key in keys) ?available[key],
    ].take(limit).toList();
  }

  static MoneyCategoryInfo _info(MoneyCategory row) => MoneyCategoryInfo(
        key: moneyCustomKey(row.id),
        kind: row.kind,
        icon: row.icon,
        color: row.color,
        customId: row.id,
        customName: row.name,
        isArchived: row.isArchived,
      );

  static String _validName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > kMoneyCategoryNameMaxLength) {
      throw ArgumentError.value(name, 'name', 'Empty or too long');
    }
    return trimmed;
  }

  Future<void> _requireFreeName(
    String name,
    MoneyKind kind, {
    int? excludingId,
  }) async {
    // Compared in Dart: SQLite's lower() folds ASCII only.
    final needle = name.toLowerCase();
    final rows = await (_db.select(_db.moneyCategories)
          ..where((c) => c.isArchived.equals(false) & c.kind.equalsValue(kind)))
        .get();
    if (rows.any((c) => c.id != excludingId && c.name.toLowerCase() == needle)) {
      throw MoneyCategoryNameTaken(name);
    }
  }
}
