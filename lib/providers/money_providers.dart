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

/// Entry saved a moment ago, so its card can pop in once.
final moneyFreshEntryProvider = StateProvider<int?>((ref) => null);

final moneyEntriesProvider = StreamProvider<List<MoneyEntry>>((ref) {
  return ref
      .watch(moneyRepositoryProvider)
      .watchMonth(ref.watch(moneyMonthProvider));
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

/// The last six months, ending with the current one.
final moneyTotalsProvider = StreamProvider<List<MoneyMonthTotal>>((ref) {
  return ref
      .watch(moneyRepositoryProvider)
      .watchMonthTotals(ref.watch(moneyThisMonthProvider));
});

/// The user's own categories, including the ones already deleted.
final moneyCustomCategoriesProvider =
    StreamProvider<List<MoneyCategoryInfo>>((ref) {
  return ref.watch(moneyRepositoryProvider).watchCustomCategories();
});
