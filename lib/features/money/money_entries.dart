import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/glide_items.dart';
import '../../core/motion/gradual_column.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/money_palette.dart';
import '../../core/utils/day_label.dart';
import '../../core/utils/money_format.dart';
import '../../core/utils/money_labels.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/group_heading.dart';
import '../../data/database/database.dart';
import '../../data/models/money.dart';
import '../../data/repositories/money_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/money_providers.dart';
import 'money_entry_screen.dart';
import 'money_icon.dart';
import 'money_starting_sheet.dart';

Key moneyEntryKey(int id) => ValueKey('money-entry-$id');

/// Entries of one month by day, newest first, along a thin timeline.
class MoneyEntries extends ConsumerWidget {
  const MoneyEntries({
    super.key,
    required this.month,
    required this.entries,
    required this.custom,
  });

  final DateTime month;
  final List<MoneyEntry> entries;
  final List<MoneyCategoryInfo> custom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(currentDateProvider);
    final days = <DateTime, List<MoneyEntry>>{};
    for (final entry in entries) {
      (days[dateOnly(entry.occurredAt)] ??= []).add(entry);
    }
    return GlideItems(
      builder: (context, children) => GradualColumn(children: children),
      items: [
        if (entries.isEmpty) GlideItem(const ValueKey('empty'), _Empty(month)),
        for (final MapEntry(key: day, value: rows) in days.entries) ...[
          GlideItem(ValueKey(day), _DayHeader(entries: rows, today: today)),
          for (final entry in rows)
            GlideItem(
              moneyEntryKey(entry.id) as LocalKey,
              _EntryRow(
                key: moneyEntryKey(entry.id),
                entry: entry,
                category: resolveMoneyCategory(
                  entry.category,
                  isIncome: entry.isIncome,
                  custom: custom,
                ),
                isFirst: entry == rows.first,
                isLast: entry == rows.last,
              ),
            ),
        ],
      ],
    );
  }
}

/// Entries of any month whose category, note, or amount matches [query].
class MoneySearchResults extends ConsumerWidget {
  const MoneySearchResults({
    super.key,
    required this.query,
    required this.custom,
    required this.padding,
  });

  final String query;
  final List<MoneyCategoryInfo> custom;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final entries = ref.watch(moneyAllEntriesProvider);
    if (entries.hasError) {
      return SingleChildScrollView(
        padding: padding,
        child: ErrorState(
          title: l10n.stateErrorTitle,
          message: l10n.stateErrorMessage,
          retryLabel: l10n.stateRetryAction,
          onRetry: () => ref.invalidate(moneyAllEntriesProvider),
        ),
      );
    }
    final all = entries.valueOrNull;
    if (all == null) return const SizedBox.expand();

    final wanted = query.toLowerCase();
    // "18.000", "Rp18000", and "18" all find Rp18.000.
    final digits = wanted.replaceAll(RegExp(r'rp|[\s.,+−-]'), '');
    final amount = RegExp(r'^\d+$').hasMatch(digits) ? digits : null;
    final months = <DateTime, List<(MoneyEntry, MoneyCategoryInfo)>>{};
    for (final entry in all) {
      final category = resolveMoneyCategory(
        entry.category,
        isIncome: entry.isIncome,
        custom: custom,
      );
      if (moneyCategoryName(l10n, category).toLowerCase().contains(wanted) ||
          (entry.note?.toLowerCase().contains(wanted) ?? false) ||
          (amount != null && '${entry.amount}'.startsWith(amount))) {
        final at = entry.occurredAt;
        (months[DateTime(at.year, at.month)] ??= []).add((entry, category));
      }
    }

    return GlideItems(
      builder: (context, children) => ListView(
        padding: padding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: children,
      ),
      items: [
        if (months.isEmpty)
          GlideItem(
            const ValueKey('not-found'),
            EmptyState(
              mascot: 'otter-peek',
              title: l10n.searchNoResultsTitle,
              message: l10n.searchNoMatch(query),
            ),
          ),
        for (final MapEntry(key: month, value: rows) in months.entries) ...[
          GlideItem(
            ValueKey(month),
            GroupHeading(
              l10n.monthAndYear(month),
              trailing: _signed(
                rows.fold(
                  0,
                  (sum, row) =>
                      sum + (row.$1.isIncome ? row.$1.amount : -row.$1.amount),
                ),
                l10n,
              ),
            ),
          ),
          for (final (entry, category) in rows)
            GlideItem(
              moneyEntryKey(entry.id) as LocalKey,
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _EntryCard(
                  key: moneyEntryKey(entry.id),
                  entry: entry,
                  category: category,
                  showDate: true,
                  onTap: () => openMoneyEntry(context, ref, entry: entry),
                ),
              ),
            ),
        ],
      ],
    );
  }

  static String _signed(int amount, AppLocalizations l10n) =>
      '${amount > 0 ? '+' : ''}${formatMoney(amount, l10n.localeName)}';
}

class _Empty extends ConsumerWidget {
  const _Empty(this.month);

  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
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
  });

  final MoneyEntry entry;
  final MoneyCategoryInfo category;
  final bool isFirst;
  final bool isLast;

  static const double _gap = 8;
  static const double _rail = 18;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CustomPaint(
    painter: _RailPainter(
      line: context.colors.border,
      dot: MoneyPalette.of(context).solid(category.color),
      isFirst: isFirst,
      isLast: isLast,
      gap: isLast ? 0 : _gap,
    ),
    child: Padding(
      padding: EdgeInsets.only(left: _rail, bottom: isLast ? 0 : _gap),
      child: _EntryCard(
        entry: entry,
        category: category,
        onTap: () => openMoneyEntry(context, ref, entry: entry),
      ),
    ),
  );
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
    super.key,
    required this.entry,
    required this.category,
    required this.onTap,
    this.showDate = false,
  });

  final MoneyEntry entry;
  final MoneyCategoryInfo category;
  final VoidCallback onTap;

  /// Names the day as well, where no heading above does.
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final palette = MoneyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(18); // rounded.lg

    final detail = [
      if (showDate)
        l10n.shortDay(entry.occurredAt)
      else if (moneyEntryHasTime(entry))
        clockLabel(context, entry.occurredAt),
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

    return TouchSurface(
      radius: 18,
      child: Material(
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
