import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/database.dart';
import '../data/models/money.dart';
import 'current_date_provider.dart';
import 'repository_providers.dart';

/// First day of the current month. Rolls over with the calendar.
final moneyThisMonthProvider = Provider<DateTime>((ref) {
  final today = ref.watch(currentDateProvider);
  return DateTime(today.year, today.month);
});

/// Month the money tab shows. Falls back to the current one when it changes.
final moneyMonthProvider =
    StateProvider<DateTime>((ref) => ref.watch(moneyThisMonthProvider));

/// Entry saved a moment ago, so the recap can turn to its kind.
final moneyFreshEntryProvider = StateProvider<int?>((ref) => null);

/// The entries of the chosen month, together with that month: while the next
/// one loads, this still holds the one before it.
final moneyEntriesProvider =
    StreamProvider<({DateTime month, List<MoneyEntry> entries})>((ref) {
  final month = ref.watch(moneyMonthProvider);
  return ref
      .watch(moneyRepositoryProvider)
      .watchMonth(month)
      .map((entries) => (month: month, entries: entries));
});

/// Every entry there is, for the search.
final moneyAllEntriesProvider =
    StreamProvider.autoDispose<List<MoneyEntry>>((ref) {
  return ref.watch(moneyRepositoryProvider).watchAll();
});

final moneyBalanceProvider = StreamProvider<int>((ref) {
  return ref
      .watch(moneyRepositoryProvider)
      .watchBalance(ref.watch(moneyMonthProvider));
});

final moneyStartingBalanceProvider = StreamProvider<int>((ref) {
  return ref.watch(moneyRepositoryProvider).watchStartingBalance();
});

final moneyFirstEntryProvider = StreamProvider<DateTime?>((ref) {
  return ref.watch(moneyRepositoryProvider).watchFirstEntryAt();
});

/// Last month of the six-month chart: the current one, or the month on screen
/// once that is too old to fit.
final moneyTotalsEndProvider = Provider<DateTime>((ref) {
  final month = ref.watch(moneyMonthProvider);
  final thisMonth = ref.watch(moneyThisMonthProvider);
  final oldest = DateTime(thisMonth.year, thisMonth.month - 5);
  return month.isBefore(oldest) ? month : thisMonth;
});

/// Totals of the six months ending at [moneyTotalsEndProvider].
final moneyTotalsProvider = StreamProvider<List<MoneyMonthTotal>>((ref) {
  return ref
      .watch(moneyRepositoryProvider)
      .watchMonthTotals(ref.watch(moneyTotalsEndProvider));
});

/// The user's own categories, including the ones already deleted.
final moneyCustomCategoriesProvider =
    StreamProvider<List<MoneyCategoryInfo>>((ref) {
  return ref.watch(moneyRepositoryProvider).watchCustomCategories();
});
