import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/money_palette.dart';
import '../../core/utils/money_format.dart';
import '../../core/utils/money_labels.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/pill_segmented.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/database/database.dart';
import '../../data/models/money.dart';
import '../../data/repositories/money_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/money_providers.dart';
import 'money_entry_screen.dart';
import 'money_icon.dart';
import 'money_recap.dart';
import 'money_starting_sheet.dart';

const Key moneyAddButtonKey = ValueKey('money-add');
const Key moneyBalanceKey = ValueKey('money-balance');
const Key moneyStartingButtonKey = ValueKey('money-starting');
const Key moneyPreviousMonthKey = ValueKey('money-previous-month');
const Key moneyNextMonthKey = ValueKey('money-next-month');
Key moneyEntryKey(int id) => ValueKey('money-entry-$id');

enum _MoneyView { entries, recap }

/// Money tab: what is left, then either the entries of the month or a recap.
class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  _MoneyView _view = _MoneyView.entries;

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
    final entries = ref.watch(moneyEntriesProvider);
    final balance = ref.watch(moneyBalanceProvider);
    final custom = ref.watch(moneyCustomCategoriesProvider);
    // The starting sheet reads this one, so it has to be loaded before the
    // button that opens the sheet appears.
    final starting = ref.watch(moneyStartingBalanceProvider);
    final all = [entries, balance, custom, starting];
    final failed = all.any((value) => value.hasError);
    final ready = all.every((value) => value.hasValue);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The other tabs get this from their AppBar.
      value:
          (Theme.of(context).brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      child: SafeArea(
        bottom: false,
        child: _FadeAboveTabBar(
          child: CustomScrollView(
            key: const PageStorageKey('money-scroll'),
            slivers: [
              const SliverToBoxAdapter(child: _Header()),
              if (failed)
                SliverPadding(
                  padding: const EdgeInsets.all(AppScaffold.gutter),
                  sliver: SliverToBoxAdapter(
                    child: ErrorState(
                      title: l10n.stateErrorTitle,
                      message: l10n.stateErrorMessage,
                      retryLabel: l10n.stateRetryAction,
                      onRetry: _retry,
                    ),
                  ),
                )
              else if (!ready)
                const SliverPadding(
                  padding: EdgeInsets.all(AppScaffold.gutter),
                  sliver: SliverToBoxAdapter(child: SkeletonList()),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppScaffold.gutter,
                  ),
                  sliver: SliverList.list(
                    children: [
                      _Hero(balance: balance.value!, entries: entries.value!),
                      const SizedBox(height: 16),
                      PillSegmented<_MoneyView>(
                        segments: [
                          (_MoneyView.entries, l10n.moneyTabEntries),
                          (_MoneyView.recap, l10n.moneyTabRecap),
                        ],
                        value: _view,
                        onChanged: (view) => setState(() => _view = view),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  // Leaves room to scroll the last card clear of the button.
                  padding: const EdgeInsets.fromLTRB(
                    AppScaffold.gutter,
                    0,
                    AppScaffold.gutter,
                    104,
                  ),
                  sliver: switch (_view) {
                    _MoneyView.recap => SliverToBoxAdapter(
                      child: MoneyRecap(
                        entries: entries.value!,
                        custom: custom.value!,
                      ),
                    ),
                    _MoneyView.entries when entries.value!.isEmpty =>
                      const SliverToBoxAdapter(child: _Empty()),
                    _MoneyView.entries => _EntryList(
                      entries: entries.value!,
                      custom: custom.value!,
                    ),
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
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
    final colors = context.colors;
    return FloatingActionButton.extended(
      key: moneyAddButtonKey,
      heroTag: null,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18), // rounded.lg
        // Lifts the button off the cards scrolling under it, without a shadow.
        side: BorderSide(
          color: colors.canvas,
          width: 4,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      icon: const Icon(Icons.add_rounded, size: 24),
      label: Text(
        AppLocalizations.of(context)!.moneyAdd,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: colors.onPrimary, fontWeight: FontWeight.w600),
      ),
      onPressed: () => openMoneyEntry(context, ref),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final month = ref.watch(moneyMonthProvider);
    final thisMonth = ref.watch(moneyThisMonthProvider);
    final first = ref.watch(moneyFirstEntryProvider).valueOrNull;
    final canGoBack =
        first != null && month.isAfter(DateTime(first.year, first.month));
    final canGoForward = month.isBefore(thisMonth);

    void go(int months) => ref.read(moneyMonthProvider.notifier).state =
        DateTime(month.year, month.month + months);

    return Padding(
      // The chevron's own padding is pulled into the gutter, so its glyph
      // lines up with the cards below.
      padding: const EdgeInsets.only(left: AppScaffold.gutter, right: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kToolbarHeight),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.navMoney,
                style: textTheme.headlineLarge?.copyWith(
                  fontSize: AppScaffold.titleFontSize,
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: moneyPreviousMonthKey,
                  icon: const Icon(Icons.chevron_left_rounded),
                  color: colors.ink,
                  disabledColor: colors.inkMuted.withValues(alpha: .4),
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  tooltip: l10n.moneyPreviousMonth,
                  onPressed: canGoBack ? () => go(-1) : null,
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 72),
                    child: Text(
                      DateFormat('MMM yyyy', l10n.localeName).format(month),
                      textAlign: TextAlign.center,
                      style: textTheme.labelLarge,
                    ),
                  ),
                ),
                IconButton(
                  key: moneyNextMonthKey,
                  icon: const Icon(Icons.chevron_right_rounded),
                  color: colors.ink,
                  disabledColor: colors.inkMuted.withValues(alpha: .4),
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  tooltip: l10n.moneyNextMonth,
                  onPressed: canGoForward ? () => go(1) : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Balance card with the otter peeking over its top edge.
class _Hero extends ConsumerWidget {
  const _Hero({required this.balance, required this.entries});

  final int balance;
  final List<MoneyEntry> entries;

  static const double _otterWidth = 72;
  static const double _otterVisible = 57;
  static const double _top = 46;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final month = ref.watch(moneyMonthProvider);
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
                              child: Text(
                                label,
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      formatMoney(balance, l10n.localeName),
                      key: moneyBalanceKey,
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
                  child: Text(
                    amount,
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

class _Empty extends ConsumerWidget {
  const _Empty();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final month = ref.watch(moneyMonthProvider);
    final first = ref.watch(moneyFirstEntryProvider);
    final starting = ref.watch(moneyStartingBalanceProvider).valueOrNull;
    final isBrandNew = first.hasValue && first.value == null && starting == 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 28, 12, 0),
      child: Column(
        children: [
          Text(
            l10n.moneyEmptyTitle(
              moneyMonthName(l10n, month, ref.watch(currentDateProvider)),
            ),
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.moneyEmptyBody,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
          if (isBrandNew) ...[
            const SizedBox(height: 16),
            AppButton.secondary(
              label: l10n.moneyStartingAction,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              onPressed: () => showMoneyStartingSheet(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}

/// Entries grouped by day, newest first, along a thin timeline.
class _EntryList extends ConsumerWidget {
  const _EntryList({required this.entries, required this.custom});

  final List<MoneyEntry> entries;
  final List<MoneyCategoryInfo> custom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(currentDateProvider);
    final fresh = ref.watch(moneyFreshEntryProvider);

    final days = <List<MoneyEntry>>[];
    for (final entry in entries) {
      if (days.isEmpty ||
          !DateUtils.isSameDay(days.last.first.occurredAt, entry.occurredAt)) {
        days.add([]);
      }
      days.last.add(entry);
    }

    return SliverList.builder(
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DayHeader(entries: day, today: today),
            for (var i = 0; i < day.length; i++)
              _EntryRow(
                key: moneyEntryKey(day[i].id),
                entry: day[i],
                category: resolveMoneyCategory(
                  day[i].category,
                  isIncome: day[i].isIncome,
                  custom: custom,
                ),
                isFirst: i == 0,
                isLast: i == day.length - 1,
                isFresh: day[i].id == fresh,
              ),
          ],
        );
      },
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.entries, required this.today});

  final List<MoneyEntry> entries;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(color: context.colors.inkMuted);
    final day = entries.first.occurredAt;
    var income = 0;
    var expense = 0;
    for (final entry in entries) {
      entry.isIncome ? income += entry.amount : expense += entry.amount;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                text:
                    moneyRelativeDay(l10n, day, today) ??
                    DateFormat('EEEE', l10n.localeName).format(day),
                children: [
                  TextSpan(
                    text:
                        ' · '
                        '${DateFormat('d MMM', l10n.localeName).format(day)}',
                    style: muted,
                  ),
                ],
              ),
              style: textTheme.headlineSmall,
            ),
          ),
          Wrap(
            spacing: 10,
            children: [
              if (income > 0)
                Text(
                  '+${formatMoney(income, l10n.localeName)}',
                  style: muted?.money.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (expense > 0)
                Text(
                  formatMoney(-expense, l10n.localeName),
                  style: muted?.money.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({
    super.key,
    required this.entry,
    required this.category,
    required this.isFirst,
    required this.isLast,
    required this.isFresh,
  });

  final MoneyEntry entry;
  final MoneyCategoryInfo category;
  final bool isFirst;
  final bool isLast;
  final bool isFresh;

  static const double _gap = 8;
  static const double _rail = 18;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final palette = MoneyPalette.of(context);

    Widget card = _EntryCard(
      entry: entry,
      category: category,
      onTap: () => openMoneyEntry(context, ref, entry: entry),
    );
    if (isFresh) {
      card = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: context.motion(AppMotion.slow),
        curve: AppMotion.easeStandard,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(scale: .94 + .06 * t, child: child),
        ),
        child: card,
      );
    }

    return CustomPaint(
      painter: _RailPainter(
        line: colors.border,
        dot: palette.solid(category.color),
        isFirst: isFirst,
        isLast: isLast,
        gap: isLast ? 0 : _gap,
      ),
      child: Padding(
        padding: EdgeInsets.only(left: _rail, bottom: isLast ? 0 : _gap),
        child: card,
      ),
    );
  }
}

class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.line,
    required this.dot,
    required this.isFirst,
    required this.isLast,
    required this.gap,
  });

  final Color line;
  final Color dot;
  final bool isFirst;
  final bool isLast;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    const x = 5.0;
    final center = (size.height - gap) / 2;
    final paint = Paint()
      ..color = line
      ..strokeWidth = 2;
    // The line stops short of the dot, which then floats free of it.
    if (!isFirst) {
      canvas.drawLine(const Offset(x, 0), Offset(x, center - 8), paint);
    }
    if (!isLast) {
      canvas.drawLine(Offset(x, center + 8), Offset(x, size.height), paint);
    }
    canvas.drawCircle(Offset(x, center), 5, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.line != line ||
      old.dot != dot ||
      old.isFirst != isFirst ||
      old.isLast != isLast ||
      old.gap != gap;
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.category,
    required this.onTap,
  });

  final MoneyEntry entry;
  final MoneyCategoryInfo category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final palette = MoneyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(18); // rounded.lg

    final detail = [
      if (moneyEntryHasTime(entry))
        TimeOfDay.fromDateTime(entry.occurredAt).format(context),
      ?entry.note,
    ].join(' · ');
    final amountText = Text(
      entry.isIncome
          ? '+${formatMoney(entry.amount, l10n.localeName)}'
          : formatMoney(-entry.amount, l10n.localeName),
      maxLines: 1,
      softWrap: false,
      style: textTheme.bodyLarge?.money.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: entry.isIncome ? colors.primary : colors.ink,
      ),
    );
    final name = Text(
      moneyCategoryName(l10n, category),
      style: textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        name,
        if (detail.isNotEmpty)
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: palette.onTint),
          ),
      ],
    );

    return Material(
      color: palette.tint(category.color),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
            child: Row(
              children: [
                MoneyIcon(category.icon, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: _TextsAndAmount(
                    name: name,
                    texts: texts,
                    amount: amountText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Puts the amount beside the texts, or below them when a word of the name
/// would break in the space that is left: large text, narrow screens, or
/// billions of rupiah.
class _TextsAndAmount extends StatelessWidget {
  const _TextsAndAmount({
    required this.name,
    required this.texts,
    required this.amount,
  });

  final Text name;
  final Widget texts;
  final Text amount;

  static const double _gap = 12;

  static double _width(BuildContext context, Text text, {bool word = false}) {
    final painter = TextPainter(
      text: TextSpan(text: text.data, style: text.style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = word ? painter.minIntrinsicWidth : painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final amountWidth = _width(context, amount);
    final wordWidth = _width(context, name, word: true);
    return LayoutBuilder(
      builder: (context, box) {
        final left = box.maxWidth - amountWidth - _gap;
        if (left >= wordWidth && left >= box.maxWidth * .3) {
          return Row(
            children: [
              Expanded(child: texts),
              const SizedBox(width: _gap),
              amount,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            texts,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: amount,
            ),
          ],
        );
      },
    );
  }
}
