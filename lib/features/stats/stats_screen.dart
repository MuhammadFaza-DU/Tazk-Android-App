import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/motion/slide_switcher.dart';
import '../../core/motion/swap_text.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/day_label.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/bar_chart.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/fit_line.dart';
import '../../core/widgets/heatmap.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/repositories/stats_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/stats_providers.dart';
import '../../providers/current_date_provider.dart';
import 'stats_segmented.dart';

export 'stats_segmented.dart';

const Key statsStatRowKey = ValueKey('stats-stat-row');
const Key statsCompletionCardKey = ValueKey('stats-completion-card');
const Key statsFocusCardKey = ValueKey('stats-focus-card');
const Key statsXpCardKey = ValueKey('stats-xp-card');
const Key statsHeatmapCardKey = ValueKey('stats-heatmap-card');
const Key statsInsightCardKey = ValueKey('stats-insight-card');
const Key statsBarChartKey = ValueKey('stats-bar-chart');
const Key statsHeatmapKey = ValueKey('stats-heatmap');
const Key statsEmptyKey = ValueKey('stats-empty');

/// Durasi dalam format ringkas "4j 20m" / "35m" (board `07 Statistik`).
String formatDuration(int minutes, AppLocalizations l10n) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h > 0) return l10n.statsDurationHoursMinutes(h, m);
  return l10n.statsDurationMinutes(m);
}

String formatStatsNumber(int value, AppLocalizations l10n) =>
    NumberFormat.decimalPattern(l10n.localeName).format(value);

String _range(DateTime start, DateTime exclusiveEnd, AppLocalizations l10n) {
  final end = DateTime(
    exclusiveEnd.year,
    exclusiveEnd.month,
    exclusiveEnd.day - 1,
  );
  final fmt = DateFormat.yMMMd(l10n.localeName);
  return start == end
      ? fmt.format(start)
      : '${fmt.format(start)} – ${fmt.format(end)}';
}

String _spokenDuration(int minutes, AppLocalizations l10n) => [
  if (minutes >= 60) l10n.statsHoursLong(minutes ~/ 60),
  if (minutes < 60 || minutes % 60 != 0) l10n.statsMinutesLong(minutes % 60),
].join(' ');

String _xpTitle(StatsPeriod period, AppLocalizations l10n) => switch (period) {
  StatsPeriod.week => l10n.statsXpWeek,
  StatsPeriod.month => l10n.statsXpMonth,
  StatsPeriod.year => l10n.statsXpYear,
};

String _vsLabel(StatsPeriod period, AppLocalizations l10n) => switch (period) {
  StatsPeriod.week => l10n.statsVsLastWeek,
  StatsPeriod.month => l10n.statsVsLastMonth,
  StatsPeriod.year => l10n.statsVsLastYear,
};

String _emptyTitle(StatsPeriod period, AppLocalizations l10n) =>
    switch (period) {
      StatsPeriod.week => l10n.statsEmptyWeek,
      StatsPeriod.month => l10n.statsEmptyMonth,
      StatsPeriod.year => l10n.statsEmptyYear,
    };

String _dayName(int weekday, AppLocalizations l10n) => switch (weekday) {
  1 => l10n.dayMonday,
  2 => l10n.dayTuesday,
  3 => l10n.dayWednesday,
  4 => l10n.dayThursday,
  5 => l10n.dayFriday,
  6 => l10n.daySaturday,
  7 => l10n.daySunday,
  _ => '',
};

/// Layar Statistik (board `07 Statistik`): periode, kartu task selesai,
/// kartu waktu fokus, XP per periode, heatmap habit, dan kartu insight.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  /// Jarak antar blok layar — `spacing.lg`.
  static const double _blockGap = 16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final period = ref.watch(statsPeriodProvider);
    final range = StatsRange.of(period, ref.watch(currentDateProvider));

    final summaryAsync = ref.watch(statsSummaryProvider);
    final xpAsync = ref.watch(xpPerDayProvider);
    final heatmapAsync = ref.watch(habitHeatmapProvider);
    final insightAsync = ref.watch(insightProvider);

    return AppScaffold(
      title: l10n.navStats,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppScaffold.gutter,
          AppScaffold.gutter,
          AppScaffold.gutter,
          24, // spacing.xl
        ),
        children: [
          StatsSegmented(
            period: period,
            onChanged: (p) => ref.read(statsPeriodProvider.notifier).state = p,
          ),
          const SizedBox(height: 8),
          Text(
            _range(range.start, range.end, l10n),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Text(
            l10n.statsCompared(
              _range(range.previousStart, range.previousEnd, l10n),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: _blockGap),
          _buildDataBlocks(
            context,
            l10n,
            period,
            summaryAsync,
            xpAsync,
            heatmapAsync,
            ref,
          ),
          const SizedBox(height: _blockGap),
          _InsightCard(insight: insightAsync, l10n: l10n),
        ],
      ),
    );
  }

  Widget _buildDataBlocks(
    BuildContext context,
    AppLocalizations l10n,
    StatsPeriod period,
    AsyncValue<StatsSummary> summaryAsync,
    AsyncValue<List<XpBucket>> xpAsync,
    AsyncValue<List<List<int>>> heatmapAsync,
    WidgetRef ref,
  ) {
    if (summaryAsync.hasError || xpAsync.hasError || heatmapAsync.hasError) {
      return ErrorState(
        retryLabel: l10n.stateRetryAction,
        title: l10n.stateErrorTitle,
        message: l10n.stateErrorMessage,
        onRetry: () {
          ref.invalidate(statsSummaryProvider);
          ref.invalidate(xpPerDayProvider);
          ref.invalidate(habitHeatmapProvider);
          ref.invalidate(insightProvider);
        },
      );
    }

    final summary = summaryAsync.valueOrNull;
    final xp = xpAsync.valueOrNull;
    final heatmap = heatmapAsync.valueOrNull;

    // Loading pertama: jangan tampilkan isi data sebelum stream punya nilai.
    if (summary == null || xp == null || heatmap == null) {
      return const SkeletonList(key: ValueKey('stats-loading'), rows: 3);
    }

    // Tidak ada data sama sekali: satu EmptyState menggantikan blok 2-4.
    // Data habit & XP ikut dihitung — pengguna yang hanya memakai habit tetap
    // harus melihat heatmap-nya walau belum ada task/sesi fokus pekan ini.
    final hasXp = xp.any((bucket) => bucket.value != 0);
    final hasHeatmap = heatmap.any(
      (column) => column.any((level) => level != 0),
    );
    final isEmpty =
        !summary.completion.hasData &&
        !summary.focus.hasData &&
        !hasXp &&
        !hasHeatmap;

    return SlideSwitcher(
      order: isEmpty ? 0 : 1,
      child: isEmpty
          ? EmptyState(
              key: statsEmptyKey,
              title: _emptyTitle(period, l10n),
              message: l10n.statsEmptyHint,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (context.reduceMotion)
                  _StatRow(l10n: l10n, period: period, summary: summary)
                else
                  AnimatedSize(
                    duration: context.motion(AppMotion.base),
                    curve: AppMotion.easeStandard,
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.none,
                    child: _StatRow(
                      l10n: l10n,
                      period: period,
                      summary: summary,
                    ),
                  ),
                const SizedBox(height: _blockGap),
                _XpCard(xp: xp, xpTitle: _xpTitle(period, l10n), l10n: l10n),
                const SizedBox(height: _blockGap),
                _HeatmapCard(
                  heatmap: heatmap,
                  l10n: l10n,
                  today: ref.watch(currentDateProvider),
                ),
              ],
            ),
    );
  }
}

/// Dua kartu statistik sejajar (task selesai `67%` + waktu fokus `4j 20m`).
class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.l10n,
    required this.period,
    required this.summary,
  });

  final AppLocalizations l10n;
  final StatsPeriod period;
  final StatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final vsLabel = _vsLabel(period, l10n);
    final completion = summary.completion;
    final focus = summary.focus;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stack =
            constraints.maxWidth < 320 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.3;
        final cards = [
          _StatCard(
            key: statsCompletionCardKey,
            label: l10n.statsTasksDone,
            value: completion.hasData
                ? '${(completion.rate * 100).round()}%'
                : l10n.statsValueDash,
            delta: completion.hasData
                ? _completionDelta(completion.deltaPoints, vsLabel, l10n)
                : l10n.statsNoComparison,
            change: completion.deltaPoints,
          ),
          _StatCard(
            key: statsFocusCardKey,
            label: l10n.statsFocusTime,
            spokenValue: focus.hasData
                ? _spokenDuration(focus.minutes, l10n)
                : null,
            spokenDelta: focus.hasData
                ? '${focus.deltaMinutes > 0
                      ? '+'
                      : focus.deltaMinutes < 0
                      ? '-'
                      : ''}${_spokenDuration(focus.deltaMinutes.abs(), l10n)} $vsLabel'
                : null,
            value: focus.hasData
                ? formatDuration(focus.minutes, l10n)
                : l10n.statsValueDash,
            delta: focus.hasData
                ? _focusDelta(focus.deltaMinutes, vsLabel, l10n)
                : l10n.statsNoComparison,
            change: focus.hasData ? focus.deltaMinutes : null,
          ),
        ];
        if (stack) {
          return Column(
            key: statsStatRowKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [cards[0], const SizedBox(height: 8), cards[1]],
          );
        }
        return IntrinsicHeight(
          child: Row(
            key: statsStatRowKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 8),
              Expanded(child: cards[1]),
            ],
          ),
        );
      },
    );
  }

  String _completionDelta(
    int? deltaPoints,
    String vsLabel,
    AppLocalizations l10n,
  ) {
    if (deltaPoints == null) return l10n.statsNoComparison;
    final sign = deltaPoints > 0
        ? '+'
        : deltaPoints < 0
        ? '-'
        : '';
    return '$sign${l10n.statsPoints(deltaPoints.abs())} $vsLabel';
  }

  String _focusDelta(int delta, String vsLabel, AppLocalizations l10n) {
    final sign = delta > 0 ? '+' : (delta < 0 ? '-' : '');
    return '$sign${formatDuration(delta.abs(), l10n)} $vsLabel';
  }
}

/// Satu kartu statistik: label, nilai besar Fredoka, delta + ikon panah.
class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.delta,
    required this.change,
    this.spokenValue,
    this.spokenDelta,
  });

  final String label;
  final String value;
  final String delta;
  final String? spokenValue;
  final String? spokenDelta;

  /// Naik, turun, atau tetap. Null kalau tidak ada pembandingnya.
  final int? change;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.displayLarge?.copyWith(
      color: colors.ink,
      height: 1.05,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FitLine(
            style: theme.textTheme.bodySmall,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: 4), // spacing.xs
          FitLine(
            style: valueStyle,
            child: SwapText(
              value,
              semanticsLabel: spokenValue,
              softWrap: false,
              style: valueStyle,
            ),
          ),
          const SizedBox(height: 4), // spacing.xs
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (change case final change?) ...[
                AnimatedRotation(
                  // Miring ke atas, mendatar, atau miring ke bawah.
                  turns: change.sign * -.125,
                  duration: context.motion(AppMotion.fill),
                  curve: AppMotion.easeStandard,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(width: 2),
              ],
              Expanded(
                child: SwapText(
                  delta,
                  maxLines: null,
                  semanticsLabel: spokenDelta,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kartu XP per periode: judul + total XP + BarChart (atau pesan kosong).
class _XpCard extends StatelessWidget {
  const _XpCard({required this.xp, required this.xpTitle, required this.l10n});

  final List<XpBucket> xp;
  final String xpTitle;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final totalXp = xp.fold<int>(0, (sum, b) => sum + b.value);
    final allZero = xp.every((b) => b.value == 0);

    return AppCard(
      key: statsXpCardKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              SwapText(
                xpTitle,
                maxLines: null,
                style: theme.textTheme.labelLarge?.copyWith(color: colors.ink),
              ),
              // Tanpa XP, angka "0 XP" di samping "Belum ada XP" saling
              // bertentangan: sembunyikan total, biarkan baris kosongnya bicara.
              if (!allZero)
                SwapText(
                  '${formatStatsNumber(totalXp, l10n)} XP',
                  maxLines: null,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12), // spacing.md
          ClipRect(
            clipper: const _InsideCard(),
            child: SlideSwitcher(
              // Dari datanya, yang datang sedikit sesudah periodenya dipilih.
              order: const {7: 0, 30: 1, 12: 2}[xp.length] ?? 0,
              child: allZero
                  ? Text(
                      l10n.statsXpEmpty,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    )
                  : BarChart(
                      key: statsBarChartKey,
                      data: [
                        for (final b in xp)
                          BarDatum(
                            label: b.label(l10n.localeName),
                            semanticLabel:
                                '${(xp.length == 12 ? DateFormat.yMMMM(l10n.localeName) : DateFormat.yMMMMEEEEd(l10n.localeName)).format(b.start)}: ${formatStatsNumber(b.value, l10n)} XP',
                            value: b.value,
                            highlight: b.isToday,
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Memotong grafik yang bergeser di tepi kartu. Label ujungnya boleh sedikit
/// melewati batang, jadi batasnya masuk ke bantalan kartu.
class _InsideCard extends CustomClipper<Rect> {
  const _InsideCard();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-14, 0, size.width + 14, size.height);

  @override
  bool shouldReclip(_InsideCard old) => false;
}

/// Kartu konsistensi habit: judul + hitungan hari + heatmap + legenda.
class _HeatmapCard extends StatelessWidget {
  const _HeatmapCard({
    required this.heatmap,
    required this.l10n,
    required this.today,
  });
  final DateTime today;

  final List<List<int>> heatmap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final allZero = heatmap.every((col) => col.every((level) => level == 0));
    final monday = mondayOf(today);
    DateTime at(int index) => DateTime(
      monday.year,
      monday.month,
      monday.day - (heatmap.length - 1) * 7 + index,
    );
    final levels = [
      l10n.statsNone,
      l10n.statsFew,
      l10n.statsMost,
      l10n.statsAll,
    ];
    final dates = DateFormat.yMMMMEEEEd(l10n.localeName);

    return AppCard(
      key: statsHeatmapCardKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.statsHabitConsistency, style: theme.textTheme.labelLarge),
          Text(
            l10n.statsHeatmapSemantics(
              _range(at(0), at(heatmap.length * 7), l10n),
            ),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12), // spacing.md
          if (allZero)
            Text(
              l10n.statsHeatmapEmpty,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.inkMuted,
              ),
            )
          else
            HabitHeatmap(key: statsHeatmapKey, weeks: heatmap),
          const SizedBox(height: 12), // spacing.md
          HeatmapLegend(
            rareLabel: l10n.statsLegendRare,
            frequentLabel: l10n.statsLegendFrequent,
          ),
          if (!allZero)
            Material(
              color: Colors.transparent,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                minTileHeight: 48,
                expansionAnimationStyle: context.reduceMotion
                    ? AnimationStyle.noAnimation
                    : null,
                title: Text(l10n.statsDetails),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, level)
                      in heatmap
                          .expand((week) => week)
                          .indexed
                          .toList()
                          .reversed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        '${dates.format(at(index))}: ${at(index).isAfter(today) ? l10n.statsFuture : levels[level]}',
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

/// Kartu insight (board: `primaryContainer` tanpa border, radius 14).
class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight, required this.l10n});

  final AsyncValue<StatsInsight?> insight;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    // Saat masih loading kita jangan mengklaim "belum ada insight": tampilkan
    // placeholder kosong setinggi satu baris.
    final Widget textChild;
    final value = insight.valueOrNull;
    final style = theme.textTheme.bodySmall?.copyWith(color: colors.ink);
    if (insight.isLoading && !insight.hasValue) {
      textChild = Text(
        '',
        key: const ValueKey('stats-insight-loading'),
        style: theme.textTheme.bodySmall?.copyWith(color: colors.ink),
      );
    } else if (insight.hasError) {
      textChild = Text(l10n.stateErrorMessage, style: style);
    } else if (value == null || value.isEmpty) {
      textChild = Text(l10n.statsInsightEmpty, style: style);
    } else {
      textChild = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (value.productiveWeekday case final int day)
            Text(
              l10n.statsInsightProductive(_dayName(day, l10n)),
              style: style,
            ),
          if (value.consistentHabitName case final String name) ...[
            if (value.productiveWeekday != null) const SizedBox(height: 8),
            Text(l10n.statsHabitTitle, style: theme.textTheme.labelLarge),
            Text(name, style: style),
          ],
        ],
      );
    }

    return Container(
      key: statsInsightCardKey,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(14), // rounded.md
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, size: 20, color: colors.ink),
          const SizedBox(width: 8),
          Expanded(child: textChild),
        ],
      ),
    );
  }
}
