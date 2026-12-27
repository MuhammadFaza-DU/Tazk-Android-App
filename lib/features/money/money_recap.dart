import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/money_palette.dart';
import '../../core/utils/money_format.dart';
import '../../core/utils/money_labels.dart';
import '../../core/widgets/pill_segmented.dart';
import '../../data/database/database.dart';
import '../../data/models/money.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/money_providers.dart';
import 'money_icon.dart';

Key moneyRecapRowKey(String category) => ValueKey('money-recap-$category');
Key moneyChartMonthKey(DateTime month) =>
    ValueKey('money-chart-${month.year}-${month.month}');

/// Largest share first. Entries whose category is unknown here fold into
/// "Lainnya", the same way the entry list shows them.
List<(MoneyCategoryInfo, int)> moneyShares(
  List<MoneyEntry> entries,
  List<MoneyCategoryInfo> custom,
  MoneyKind kind,
) {
  final totals = <String, (MoneyCategoryInfo, int)>{};
  for (final entry in entries) {
    if (entry.isIncome != (kind == MoneyKind.income)) continue;
    final category = resolveMoneyCategory(
      entry.category,
      isIncome: entry.isIncome,
      custom: custom,
    );
    final before = totals[category.key]?.$2 ?? 0;
    totals[category.key] = (category, before + entry.amount);
  }
  return totals.values.toList()..sort((a, b) => b.$2.compareTo(a.$2));
}

String moneyPercent(int part, int total) {
  final percent = part / total * 100;
  if (percent < 1) return '<1%';
  // Only a whole share may claim 100%.
  return '${part == total ? 100 : math.min(percent.round(), 99)}%';
}

/// Where the money goes (or comes from) this month, then six months of totals.
class MoneyRecap extends ConsumerStatefulWidget {
  const MoneyRecap({super.key, required this.entries, required this.custom});

  final List<MoneyEntry> entries;
  final List<MoneyCategoryInfo> custom;

  @override
  ConsumerState<MoneyRecap> createState() => _MoneyRecapState();
}

class _MoneyRecapState extends ConsumerState<MoneyRecap> {
  MoneyKind _kind = MoneyKind.expense;
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final month = ref.watch(moneyMonthProvider);
    final today = ref.watch(currentDateProvider);
    final totals = ref.watch(moneyTotalsProvider).valueOrNull;
    // Moving to another month points the chart at it.
    ref.listen(moneyMonthProvider, (_, _) => setState(() => _picked = null));

    final shares = moneyShares(widget.entries, widget.custom, _kind);
    final total = shares.fold(0, (sum, share) => sum + share.$2);
    final isExpense = _kind == MoneyKind.expense;
    final monthName = moneyMonthName(l10n, month, today);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  isExpense ? l10n.moneyRecapOutTitle : l10n.moneyRecapInTitle,
                  style: textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              PillSegmented<MoneyKind>(
                segments: [
                  (MoneyKind.expense, l10n.moneyKindOut),
                  (MoneyKind.income, l10n.moneyKindIn),
                ],
                value: _kind,
                onChanged: (kind) => setState(() => _kind = kind),
              ),
              const SizedBox(height: 16),
              if (total == 0)
                _RecapEmpty(
                  message: isExpense
                      ? l10n.moneyRecapEmptyOut(monthName)
                      : l10n.moneyRecapEmptyIn(monthName),
                )
              else ...[
                Center(
                  child: _Donut(
                    shares: shares,
                    total: total,
                    label: l10n.moneyRecapTotal(
                      DateFormat('MMM', l10n.localeName).format(month),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (final (i, (category, amount)) in shares.indexed) ...[
                  if (i > 0) const SizedBox(height: 14),
                  _ShareRow(
                    key: moneyRecapRowKey(category.key),
                    category: category,
                    amount: amount,
                    total: total,
                    largest: shares.first.$2,
                  ),
                ],
              ],
            ],
          ),
        ),
        if (totals != null) ...[
          const SizedBox(height: 16),
          _SixMonths(
            totals: totals,
            selected: totals.lastWhere(
              (t) => t.month == (_picked ?? month),
              orElse: () => totals.last,
            ),
            onSelect: (month) => setState(() => _picked = month),
          ),
        ],
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18), // rounded.lg
        border: Border.all(color: colors.border),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _RecapEmpty extends StatelessWidget {
  const _RecapEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Container(
            width: 132,
            height: 132,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceAlt,
            ),
            child: Image.asset(
              'assets/mascot/otter-peek.webp',
              width: 96,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _Donut extends StatelessWidget {
  const _Donut({
    required this.shares,
    required this.total,
    required this.label,
  });

  final List<(MoneyCategoryInfo, int)> shares;
  final int total;
  final String label;

  static const double _size = 188;
  static const int _named = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final palette = MoneyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    // Six colors serve more than six categories, so a repeat gets a lighter
    // shade of its color.
    const shades = [1.0, .52, .28];
    final seen = <Color, int>{};
    final slices = <(Color, double)>[];
    for (final (category, amount) in shares.take(_named)) {
      final solid = palette.solid(category.color);
      final times = seen.update(solid, (n) => n + 1, ifAbsent: () => 0);
      slices.add((
        Color.lerp(colors.surface, solid, shades[times % shades.length])!,
        amount / total,
      ));
    }
    final rest = shares.skip(_named).fold(0, (sum, share) => sum + share.$2);
    if (rest > 0) slices.add((colors.border, rest / total));

    return MergeSemantics(
      child: SizedBox.square(
        dimension: _size,
        child: CustomPaint(
          painter: _DonutPainter(slices),
          child: Center(
            child: SizedBox(
              // Narrower than the hole, so large text stays off the ring.
              width: 92,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatMoneyShort(total, l10n.localeName),
                      semanticsLabel: formatMoney(total, l10n.localeName),
                      style: textTheme.bodyLarge?.money.copyWith(
                        fontSize: 18,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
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

class _DonutPainter extends CustomPainter {
  const _DonutPainter(this.slices);

  final List<(Color, double)> slices;

  static const double _radius = 70;
  static const double _gap = 4 / _radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: _radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28;
    var start = -math.pi / 2;
    for (final (color, share) in slices) {
      final sweep = share * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        slices.length == 1 ? sweep : math.max(sweep - _gap, 1.5 / _radius),
        false,
        paint..color = color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => !listEquals(old.slices, slices);
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    super.key,
    required this.category,
    required this.amount,
    required this.total,
    required this.largest,
  });

  final MoneyCategoryInfo category;
  final int amount;
  final int total;
  final int largest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final palette = MoneyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.tint(category.color),
              borderRadius: BorderRadius.circular(12),
            ),
            child: MoneyIcon(category.icon, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      moneyCategoryName(l10n, category),
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Shrinks rather than breaking inside the number.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatMoney(amount, l10n.localeName),
                            style: textTheme.bodyLarge?.money.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          moneyPercent(amount, total),
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: ColoredBox(
                    color: colors.surfaceAlt,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: math.max(amount / largest, .02),
                      ),
                      duration: context.motion(AppMotion.slow),
                      curve: AppMotion.easeStandard,
                      builder: (context, width, child) => FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: width,
                        child: child,
                      ),
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: palette.solid(category.color),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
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

class _SixMonths extends StatelessWidget {
  const _SixMonths({
    required this.totals,
    required this.selected,
    required this.onSelect,
  });

  final List<MoneyMonthTotal> totals;
  final MoneyMonthTotal selected;
  final ValueChanged<DateTime> onSelect;

  static const double _plot = 104;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = MoneyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final peak = totals.fold(
      1,
      (peak, t) => math.max(peak, math.max(t.income, t.expense)),
    );

    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.moneySixMonths, style: textTheme.headlineSmall),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final total in totals)
                Expanded(child: _month(context, l10n, total, peak)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _legend(
                context,
                palette.barIn,
                l10n.moneyKindIn,
                formatMoney(selected.income, l10n.localeName),
              ),
              _legend(
                context,
                palette.barOut,
                l10n.moneyKindOut,
                formatMoney(selected.expense, l10n.localeName),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _month(
    BuildContext context,
    AppLocalizations l10n,
    MoneyMonthTotal total,
    int peak,
  ) {
    final colors = context.colors;
    final palette = MoneyPalette.of(context);
    final isSelected = identical(total, selected);
    final radius = BorderRadius.circular(14); // rounded.md

    Widget bar(int amount, Color color) => Container(
      width: 12,
      height: math.max(amount / peak * _plot, 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(5),
          bottom: Radius.circular(2),
        ),
      ),
    );

    return Semantics(
      key: moneyChartMonthKey(total.month),
      button: true,
      selected: isSelected,
      label: l10n.moneyMonthSummary(
        DateFormat('MMMM', l10n.localeName).format(total.month),
        formatMoney(total.income, l10n.localeName),
        formatMoney(total.expense, l10n.localeName),
      ),
      excludeSemantics: true,
      onTap: () => onSelect(total.month),
      child: InkWell(
        onTap: () => onSelect(total.month),
        borderRadius: radius,
        child: AnimatedContainer(
          duration: context.motion(AppMotion.fast),
          curve: AppMotion.easeStandard,
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 6),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.surfaceAlt
                : colors.surfaceAlt.withValues(alpha: 0),
            borderRadius: radius,
          ),
          child: Column(
            children: [
              SizedBox(
                height: _plot,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    bar(total.income, palette.barIn),
                    const SizedBox(width: 4),
                    bar(total.expense, palette.barOut),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  DateFormat('MMM', l10n.localeName).format(total.month),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected ? colors.ink : colors.inkMuted,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    Color color,
    String label,
    String amount,
  ) {
    final style = Theme.of(context).textTheme.labelLarge;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: '$label ',
              style: style?.copyWith(fontWeight: FontWeight.w400),
              children: [
                TextSpan(
                  text: amount,
                  style: style?.money.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
