import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/slide_switcher.dart';
import '../../core/motion/swap_text.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/day_label.dart';
import '../../core/utils/money_format.dart';
import '../../core/utils/money_labels.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/month_picker_sheet.dart';
import '../../core/widgets/pill_segmented.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/database/database.dart';
import '../../data/models/money.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/money_providers.dart';
import 'money_entries.dart';
import 'money_entry_screen.dart';
import 'money_icon.dart';
import 'money_recap.dart';
import 'money_starting_sheet.dart';

export 'money_entries.dart' show moneyEntryKey;

const Key moneyAddButtonKey = ValueKey('money-add');
const Key moneyBalanceKey = ValueKey('money-balance');
const Key moneyStartingButtonKey = ValueKey('money-starting');
const Key moneyPreviousMonthKey = ValueKey('money-previous-month');
const Key moneyNextMonthKey = ValueKey('money-next-month');
const Key moneyMonthLabelKey = ValueKey('money-month');

enum _MoneyView { entries, recap }

/// Money tab: what is left, then either the entries of the month or a recap.
/// The search looks through every month.
class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  // Leaves room to scroll the last card clear of the button.
  static const _padding = EdgeInsets.fromLTRB(
    AppScaffold.gutter,
    0,
    AppScaffold.gutter,
    104,
  );

  _MoneyView _view = _MoneyView.entries;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MoneyIcon.precacheAll(context);
  }

  void _retry() {
    ref.invalidate(moneyEntriesProvider);
    ref.invalidate(moneyBalanceProvider);
    ref.invalidate(moneyStartingBalanceProvider);
    ref.invalidate(moneyCustomCategoriesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = ref.watch(moneyEntriesProvider);
    final balance = ref.watch(moneyBalanceProvider);
    final custom = ref.watch(moneyCustomCategoriesProvider);
    // The starting sheet reads this one, so it has to be loaded before the
    // button that opens the sheet appears.
    final starting = ref.watch(moneyStartingBalanceProvider);
    final all = [shown, balance, custom, starting];
    final failed = all.any((value) => value.hasError);
    final ready = all.every((value) => value.hasValue);
    final searching = _query.isNotEmpty && ready && !failed;

    return AppScaffold(
      title: l10n.navMoney,
      searchHint: l10n.moneySearchHint,
      onSearch: (query) => setState(() => _query = query),
      body: _FadeAboveTabBar(
        child: SlideSwitcher(
          expand: true,
          order: searching ? 1 : 0,
          child: searching
              ? MoneySearchResults(
                  query: _query,
                  custom: custom.value!,
                  padding: _padding,
                )
              : ListView(
                  key: const PageStorageKey('money-scroll'),
                  padding: _padding,
                  children: [
                    const _MonthRow(),
                    if (failed)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: ErrorState(
                          title: l10n.stateErrorTitle,
                          message: l10n.stateErrorMessage,
                          retryLabel: l10n.stateRetryAction,
                          onRetry: _retry,
                        ),
                      )
                    else if (!ready)
                      const Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: SkeletonList(),
                      )
                    else
                      ..._content(
                        l10n,
                        shown.value!,
                        balance.value!,
                        custom.value!,
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  List<Widget> _content(
    AppLocalizations l10n,
    ({DateTime month, List<MoneyEntry> entries}) shown,
    int balance,
    List<MoneyCategoryInfo> custom,
  ) => [
    _Hero(balance: balance, month: shown.month, entries: shown.entries),
    const SizedBox(height: 16),
    PillSegmented<_MoneyView>(
      segments: [
        (_MoneyView.entries, l10n.moneyTabEntries),
        (_MoneyView.recap, l10n.moneyTabRecap),
      ],
      value: _view,
      onChanged: (view) => setState(() => _view = view),
    ),
    SlideSwitcher(
      order: _view.index,
      child: switch (_view) {
        _MoneyView.recap => MoneyRecap(
          month: shown.month,
          entries: shown.entries,
          custom: custom,
        ),
        _MoneyView.entries => SlideSwitcher(
          order: shown.month.year * 12 + shown.month.month,
          child: MoneyEntries(
            month: shown.month,
            entries: shown.entries,
            custom: custom,
          ),
        ),
      },
    ),
  ];
}

class _FadeAboveTabBar extends StatelessWidget {
  const _FadeAboveTabBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final canvas = context.colors.canvas;
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 40,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [canvas.withValues(alpha: 0), canvas],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The "Catat" button. Lives on the shell's scaffold, so the undo message
/// pushes it up instead of covering it.
class MoneyAddButton extends ConsumerWidget {
  const MoneyAddButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DecoratedBox(
      // Lifts the button off the cards scrolling under it, without a shadow.
      decoration: BoxDecoration(
        color: context.colors.canvas,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AppButton.primary(
          key: moneyAddButtonKey,
          label: AppLocalizations.of(context)!.moneyAdd,
          icon: Icons.add_rounded,
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          onPressed: () => openMoneyEntry(context, ref),
        ),
      ),
    );
  }
}

/// The month on screen. Tapping its name opens a year of months.
class _MonthRow extends ConsumerWidget {
  const _MonthRow();

  /// The same range the entry screen's date picker offers.
  static final _first = DateTime(2000);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final month = ref.watch(moneyMonthProvider);
    final thisMonth = ref.watch(moneyThisMonthProvider);
    final isLast = !month.isBefore(thisMonth);

    void show(DateTime month) =>
        ref.read(moneyMonthProvider.notifier).state = month;

    Future<void> pick() async {
      final picked = await showMonthPicker(
        context,
        selected: month,
        first: _first,
        last: thisMonth,
      );
      if (picked != null && context.mounted) show(picked);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppIconButton(
          key: moneyPreviousMonthKey,
          icon: const Icon(Icons.chevron_left_rounded),
          color: colors.ink,
          tooltip: l10n.moneyPreviousMonth,
          onPressed: month.isAfter(_first)
              ? () => show(DateTime(month.year, month.month - 1))
              : null,
        ),
        Flexible(
          child: TouchSurface(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: moneyMonthLabelKey,
                onTap: pick,
                borderRadius: BorderRadius.circular(10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: SwapText(
                            l10n.monthAndYear(month),
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: colors.ink),
                          ),
                        ),
                        Icon(
                          Icons.expand_more_rounded,
                          size: 20,
                          color: colors.ink,
                          semanticLabel: l10n.moneyPickMonth,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // There is nothing after this month. The empty space keeps the label
        // from shifting.
        IgnorePointer(
          ignoring: isLast,
          child: ExcludeFocus(
            excluding: isLast,
            child: ExcludeSemantics(
              excluding: isLast,
              child: AnimatedOpacity(
                opacity: isLast ? 0 : 1,
                duration: context.motion(AppMotion.quick),
                curve: AppMotion.easeStandard,
                child: AppIconButton(
                  key: moneyNextMonthKey,
                  icon: const Icon(Icons.chevron_right_rounded),
                  color: colors.ink,
                  tooltip: l10n.moneyNextMonth,
                  onPressed: () => show(DateTime(month.year, month.month + 1)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Balance card with the otter peeking over its top edge.
class _Hero extends ConsumerWidget {
  const _Hero({
    required this.balance,
    required this.month,
    required this.entries,
  });

  final int balance;
  final DateTime month;
  final List<MoneyEntry> entries;

  static const double _otterWidth = 72;
  static const double _otterVisible = 57;
  static const double _top = 46;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final label = month == ref.watch(moneyThisMonthProvider)
        ? l10n.moneyBalanceNow
        : l10n.moneyBalanceEndOf(
            moneyMonthName(l10n, month, ref.watch(currentDateProvider)),
          );

    var income = 0;
    var expense = 0;
    for (final entry in entries) {
      entry.isIncome ? income += entry.amount : expense += entry.amount;
    }

    return Padding(
      padding: const EdgeInsets.only(top: _top),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 18,
            top: 1 - _otterVisible,
            width: _otterWidth,
            height: _otterVisible,
            child: IgnorePointer(
              child: ClipRect(
                child: Image.asset(
                  'assets/mascot/otter-peek.webp',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          Material(
            color: colors.primary,
            borderRadius: BorderRadius.circular(24), // rounded.xl
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  button: true,
                  label: '$label. ${l10n.moneyStartingAction}',
                  excludeSemantics: true,
                  onTap: () => showMoneyStartingSheet(context, ref),
                  child: TouchSurface(
                    radius: 24,
                    child: InkWell(
                      key: moneyStartingButtonKey,
                      onTap: () => showMoneyStartingSheet(context, ref),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            children: [
                              Expanded(
                                child: SwapText(
                                  label,
                                  maxLines: null,
                                  style: textTheme.labelLarge?.money.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: colors.onPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: colors.onPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: SwapText(
                      formatMoney(balance, l10n.localeName),
                      key: moneyBalanceKey,
                      softWrap: false,
                      style: textTheme.bodyLarge?.money.copyWith(
                        fontSize: 34,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Divider(
                    height: 1,
                    color: colors.onPrimary.withValues(alpha: .24),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: LayoutBuilder(
                    builder: (context, box) => Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (final (icon, name, amount) in [
                          (
                            Icons.arrow_downward_rounded,
                            l10n.moneyIncome,
                            income,
                          ),
                          (
                            Icons.arrow_upward_rounded,
                            l10n.moneyExpense,
                            expense,
                          ),
                        ])
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: (box.maxWidth - 12) / 2,
                            ),
                            child: _Flow(
                              icon: icon,
                              label: name,
                              amount: formatMoney(amount, l10n.localeName),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow({required this.icon, required this.label, required this.amount});

  final IconData icon;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onPrimary;
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: .16),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.bodySmall?.money.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SwapText(
                    amount,
                    softWrap: false,
                    style: textTheme.labelLarge?.money.copyWith(
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
