import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/day_label.dart';
import '../../core/utils/habit_due.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/fit_line.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/habit_providers.dart';
import '../../providers/repository_providers.dart';
import '../pomodoro/pomodoro_screen.dart';
import 'habit_delete_sheet.dart';
import 'habit_form_screen.dart';
import 'habit_labels.dart';

/// Key tombol edit di header.
const Key habitDetailEditKey = ValueKey('habit-detail-edit');

/// Key tombol hapus di header.
const Key habitDetailDeleteKey = ValueKey('habit-detail-delete');

/// Key kartu ringkasan (frekuensi / pengingat / target).
const Key habitDetailSummaryKey = ValueKey('habit-detail-summary');

/// Key of the card with the next days.
const Key habitDetailUpcomingKey = ValueKey('habit-detail-upcoming');

/// Key baris judul histori + hitungan "18 dari 28".
const Key habitDetailHistoryHeaderKey = ValueKey('habit-detail-history-header');

/// Key baris legenda grid histori.
const Key habitDetailLegendKey = ValueKey('habit-detail-legend');

/// Key CTA "Mulai sesi fokus".
const Key habitDetailStartFocusKey = ValueKey('habit-detail-start-focus');

/// Key kartu statistik streak.
const Key habitDetailStreakTileKey = ValueKey('habit-detail-tile-streak');

/// Key kartu statistik total selesai.
const Key habitDetailTotalTileKey = ValueKey('habit-detail-tile-total');

/// Key kartu statistik konsistensi.
const Key habitDetailConsistencyTileKey = ValueKey(
  'habit-detail-tile-consistency',
);

/// Key sel grid histori ke-[index] (0 = paling lama, 27 = hari ini).
Key habitHistoryCellKey(int index) => ValueKey('habit-history-cell-$index');

/// Everything about one habit: numbers, how it is set up, the days ahead, and
/// the last four weeks.
class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.habit, this.date});

  /// The habit as it was when the screen opened. The screen follows the
  /// stored one from there.
  final Habit habit;

  /// The day it was opened from, which is the one "Hapus" starts at.
  final DateTime? date;

  /// `spacing.lg` — gutter body, sama dengan [AppScaffold.gutter] supaya kartu
  /// sejajar dengan lingkaran back di header. (Board mengukur 20dp; header
  /// `AppScaffold` dipatok 16dp, jadi gutter body ikut 16 agar tidak meleset
  /// 4dp terhadap header — lihat laporan deviasi.)
  static const double gutter = 20;

  /// Jarak header → kartu statistik pertama (board: 13dp).
  static const double topGap = 12;

  /// Jarak kartu statistik → kartu ringkasan (board: 16dp).
  static const double cardGap = 16;

  /// Jarak kartu ringkasan → judul histori (board: 20dp).
  static const double sectionGap = 20;

  /// Jarak judul histori → grid (board: 10dp).
  static const double gridTopGap = 10;

  /// Jarak antar sel, horizontal & vertikal (board: 8px = 4dp).
  static const double cellGap = 4;

  /// Tinggi sel (board: 52px = 26dp).
  static const double cellHeight = 26;

  /// Radius sel (board ≈ 6.8dp → 8, dibulatkan ke grid 4dp).
  static const double cellRadius = 8;

  /// Jendela histori: 4 minggu (board: "Histori 4 minggu", "18 dari 28").
  static const int historyWindowDays = 28;

  /// Kolom grid histori (board: 7 sel per baris).
  static const int historyColumns = 7;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(currentDateProvider);
    final historyAsync = ref.watch(habitHistoryProvider(this.habit.id));
    final habit =
        ref
            .watch(activeHabitsProvider)
            .valueOrNull
            ?.where((habit) => habit.id == this.habit.id)
            .firstOrNull ??
        this.habit;

    return AppScaffold(
      title: habit.name,
      actions: [
        _HeaderCircleAction(
          actionKey: habitDetailEditKey,
          icon: Icons.edit_rounded,
          tooltip: l10n.editHabitTitle,
          onTap: () => Navigator.of(
            context,
          ).push(AppPageRoute(builder: (_) => HabitFormScreen(habit: habit))),
        ),
        _HeaderCircleAction(
          actionKey: habitDetailDeleteKey,
          icon: Icons.delete_outline_rounded,
          tooltip: l10n.deleteButton,
          onTap: () => _delete(context, ref, habit),
        ),
      ],
      body: Column(
        children: [
          Expanded(
            child: historyAsync.when(
              data: (logs) =>
                  _HabitDetailBody(habit: habit, logs: logs, today: today),
              // Board `11 States`: skeleton, bukan spinner.
              loading: () => const Padding(
                padding: EdgeInsets.all(gutter),
                child: SkeletonList(rows: 3),
              ),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(gutter),
                  child: ErrorState(
                    title: l10n.stateErrorTitle,
                    message: l10n.stateErrorMessage,
                    retryLabel: l10n.stateRetryAction,
                    onRetry: () =>
                        ref.invalidate(habitHistoryProvider(habit.id)),
                  ),
                ),
              ),
            ),
          ),
          _StartFocusBar(habit: habit),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Habit habit) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(habitRepositoryProvider);
    final day = date ?? nextHabitDate(habit, ref.read(currentDateProvider));
    final choice = await askHabitDeletion(context, habit: habit, day: day);
    final String message;
    switch ((choice, day)) {
      case (null, _):
        return;
      case (HabitDeletion.onlyThisDay, final day?):
        await repo.skipHabitOn(habit.id, day);
        message = l10n.habitSkipped(habit.name, l10n.longDay(day));
      case (_, final day?) when habitFirstDay(habit).isBefore(day):
        await repo.endHabitFrom(habit.id, day);
        message = l10n.habitEnded(habit.name, l10n.longDay(day));
      case _:
        await repo.deactivateHabit(habit.id);
        message = l10n.habitDeleted(habit.name);
    }
    if (!context.mounted) return;
    Navigator.of(context).pop();
    showAppSnackbar(
      context,
      message,
      actionLabel: l10n.moneyUndo,
      onAction: () => repo.restoreHabit(habit),
    );
  }
}

class _HabitDetailBody extends StatelessWidget {
  const _HabitDetailBody({
    required this.habit,
    required this.logs,
    required this.today,
  });

  final Habit habit;
  final List<HabitLog> logs;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final stats = habitDetailStats(habit: habit, logs: logs, today: today);
    final days = buildHabitHistory(habit: habit, logs: logs, today: today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HabitDetailScreen.gutter,
        HabitDetailScreen.topGap,
        HabitDetailScreen.gutter,
        16, // spacing.lg
      ),
      children: [
        _StatTiles(stats: stats),
        const SizedBox(height: HabitDetailScreen.cardGap),
        _SummaryCard(habit: habit),
        const SizedBox(height: HabitDetailScreen.sectionGap),
        _Upcoming(habit: habit, today: today),
        const SizedBox(height: HabitDetailScreen.sectionGap),
        _HistoryHeader(stats: stats),
        const SizedBox(height: HabitDetailScreen.gridTopGap),
        _HistoryGrid(days: days),
        const SizedBox(height: HabitDetailScreen.gridTopGap),
        const _HistoryLegend(),
        AppButton.ghost(
          label: AppLocalizations.of(context)!.habitHistoryDates,
          onPressed: () => showAppSheet<void>(
            context,
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: [
                for (final day in days.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_datedStatus(context, day)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Tiga kartu statistik board: streak, total selesai, konsistensi.
class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.stats});

  final HabitDetailStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              tileKey: habitDetailStreakTileKey,
              icon: Icons.local_fire_department_rounded,
              container: colors.honeyContainer,
              value: '${stats.streakDays}',
              label: l10n.widgetStreakActiveLabel,
            ),
          ),
          const SizedBox(width: 8), // spacing.sm
          Expanded(
            child: _StatTile(
              tileKey: habitDetailTotalTileKey,
              icon: Icons.check_rounded,
              container: colors.primaryContainer,
              value: '${stats.completedDays}',
              label: l10n.habitTotalDoneLabel,
            ),
          ),
          const SizedBox(width: 8), // spacing.sm
          Expanded(
            child: _StatTile(
              tileKey: habitDetailConsistencyTileKey,
              icon: Icons.trending_up_rounded,
              container: colors.clayContainer,
              value: '${stats.consistencyPercent}%',
              label: l10n.habitConsistencyLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.tileKey,
    required this.icon,
    required this.container,
    required this.value,
    required this.label,
  });

  final Key tileKey;
  final IconData icon;
  final Color container;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    // DESIGN: angka memakai Plus Jakarta Sans, bukan Fredoka.
    final valueStyle = theme.textTheme.bodyLarge?.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: colors.ink,
    );
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      height: 1.25,
      color: colors.inkMuted,
    );

    return AppCard(
      key: tileKey,
      // Board: padding 12dp, ikon 26dp, angka 20dp, label 12dp.
      padding: const EdgeInsets.all(12), // spacing.md
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(10), // rounded.sm
            ),
            // Board: glyph `ink` di atas kontainer bertinta (bukan warna aksen),
            // sehingga kontras ikon aman di kedua tema.
            child: Icon(icon, size: 16, color: colors.ink),
          ),
          const SizedBox(height: 8), // spacing.sm
          FitLine(
            style: valueStyle,
            child: Text(value, style: valueStyle),
          ),
          const SizedBox(height: 2),
          FitLine(
            style: labelStyle,
            child: Text(label, style: labelStyle),
          ),
        ],
      ),
    );
  }
}

/// Kartu ringkasan board: tiga baris label kiri / nilai kanan.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final target = habit.targetMinutes;
    final time = habit.scheduledTime;

    return AppCard(
      key: habitDetailSummaryKey,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          _SummaryRow(
            label: l10n.fieldFrequencyLabel,
            value: l10n.habitSchedule(habit),
          ),
          const SizedBox(height: 2),
          _SummaryRow(
            label: l10n.habitReminderLabel,
            value: time == null ? '-' : clockLabel(context, time),
          ),
          const SizedBox(height: 2),
          _SummaryRow(
            label: l10n.habitTargetLabel,
            value: target == null ? '-' : l10n.habitMinutesPerDay(target),
          ),
        ],
      ),
    );
  }
}

/// The next three days of the habit.
class _Upcoming extends StatelessWidget {
  const _Upcoming({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = <DateTime>[];
    var from = today;
    while (days.length < 3) {
      final next = nextHabitDate(habit, from);
      if (next == null) break;
      days.add(next);
      from = DateTime(next.year, next.month, next.day + 1);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.habitUpcoming,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: HabitDetailScreen.gridTopGap),
        AppCard(
          key: habitDetailUpcomingKey,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              if (days.isEmpty)
                Text(
                  l10n.habitNoUpcoming,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              for (final day in days)
                _SummaryRow(
                  label: l10n.daysAway(daysBetween(today, day)),
                  value: l10n.longDay(day),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow =
            constraints.maxWidth <
            22 * MediaQuery.textScalerOf(context).scale(14);
        return Flex(
          direction: narrow ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: narrow
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          mainAxisAlignment: narrow
              ? MainAxisAlignment.start
              : MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              softWrap: true,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.inkMuted,
              ),
            ),
            SizedBox(width: narrow ? 0 : 12, height: narrow ? 2 : 0),
            if (narrow)
              Text(
                value,
                textAlign: TextAlign.start,
                softWrap: true,
                style: theme.textTheme.labelLarge?.copyWith(color: colors.ink),
              )
            else
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  softWrap: true,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.ink,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Judul "Histori 4 minggu" + hitungan selesai dalam jendela 4 minggu.
class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({required this.stats});

  final HabitDetailStats stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Row(
      key: habitDetailHistoryHeaderKey,
      children: [
        Expanded(
          child: Text(
            l10n.habitHistoryWindowTitle,
            // Board mengukur ~16dp; dipakai token `headline` 18 (Fredoka)
            // supaya sama dengan judul section lain di aplikasi.
            style: theme.textTheme.headlineSmall?.copyWith(color: colors.ink),
          ),
        ),
        const SizedBox(width: 12), // spacing.md
        Text(
          l10n.homeHabitsProgress(stats.completedInWindow, stats.dueInWindow),
          style: theme.textTheme.labelSmall?.copyWith(color: colors.inkMuted),
        ),
      ],
    );
  }
}

/// Grid histori 7×4 sel, urut lama → hari ini (baris demi baris).
class _HistoryGrid extends StatelessWidget {
  const _HistoryGrid({required this.days});

  final List<HabitHistoryDay> days;

  @override
  Widget build(BuildContext context) {
    const columns = HabitDetailScreen.historyColumns;
    final rows = <Widget>[];

    for (var start = 0; start < days.length; start += columns) {
      final end = (start + columns).clamp(0, days.length);
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: HabitDetailScreen.cellGap));
      }
      rows.add(
        Row(
          children: [
            for (var column = 0; column < columns; column++) ...[
              if (column > 0) const SizedBox(width: HabitDetailScreen.cellGap),
              Expanded(
                child: column < end - start
                    ? _HistoryCell(
                        day: days[start + column],
                        index: start + column,
                      )
                    // Baris terakhir yang tidak penuh: jaga lebar kolom tetap.
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}

String _datedStatus(BuildContext context, HabitHistoryDay day) {
  final l = AppLocalizations.of(context)!;
  final status = switch (day.state) {
    HabitDayState.completed => l.habitDayDoneSemantics,
    HabitDayState.partial => l.habitDayPartialSemantics,
    HabitDayState.notYet => l.habitDayNotDoneSemantics,
    HabitDayState.missed => l.habitDayMissedSemantics,
    HabitDayState.notDue => l.habitDayNotDueSemantics,
  };
  return '${MaterialLocalizations.of(context).formatFullDate(day.date)}: $status';
}

class _HistoryCell extends StatelessWidget {
  const _HistoryCell({required this.day, required this.index});

  final HabitHistoryDay day;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    // Warna mengikuti empat langkah board; bentuk/ikon membawa informasi
    // "selesai" (DESIGN: status selesai tidak boleh dibedakan warna saja).
    final (Color? fill, Color? border, IconData? glyph) = switch (day.state) {
      HabitDayState.completed => (colors.primary, null, Icons.check_rounded),
      HabitDayState.partial => (
        colors.primarySoft,
        null,
        Icons.timelapse_rounded,
      ),
      HabitDayState.notYet => (
        colors.primaryContainer,
        null,
        Icons.radio_button_unchecked_rounded,
      ),
      HabitDayState.missed => (colors.surfaceAlt, null, Icons.remove_rounded),
      HabitDayState.notDue => (null, colors.border, null),
    };

    return Semantics(
      container: true,
      label: _datedStatus(context, day),
      child: Container(
        key: habitHistoryCellKey(index),
        height: HabitDetailScreen.cellHeight,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(HabitDetailScreen.cellRadius),
          border: border == null ? null : Border.all(color: border),
        ),
        child: glyph == null
            ? null
            : Icon(
                glyph,
                size: 16,
                color: day.state == HabitDayState.completed
                    ? colors.onPrimary
                    : colors.ink,
              ),
      ),
    );
  }
}

/// Legenda empat langkah board, rata kanan di bawah grid.
class _HistoryLegend extends StatelessWidget {
  const _HistoryLegend();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(color: colors.inkMuted);
    final l10n = AppLocalizations.of(context)!;

    Widget entry(IconData icon, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: colors.ink),
        const SizedBox(width: 4),
        Flexible(child: Text(label, style: style)),
      ],
    );
    return Wrap(
      key: habitDetailLegendKey,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        entry(Icons.remove_rounded, l10n.habitDayMissedSemantics),
        entry(
          Icons.radio_button_unchecked_rounded,
          l10n.habitDayNotDoneSemantics,
        ),
        entry(Icons.timelapse_rounded, l10n.habitDayPartialSemantics),
        entry(Icons.check_rounded, l10n.habitDayDoneSemantics),
        entry(Icons.crop_square_rounded, l10n.habitDayNotDueSemantics),
      ],
    );
  }
}

/// CTA board "Mulai sesi fokus" — tetap terlihat di bawah, isi layar scroll.
class _StartFocusBar extends StatelessWidget {
  const _StartFocusBar({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HabitDetailScreen.gutter,
          8,
          HabitDetailScreen.gutter,
          12,
        ),
        child: AppButton.primary(
          key: habitDetailStartFocusKey,
          label: l10n.homeStartPomodoroButton,
          icon: Icons.play_arrow_outlined,
          expanded: true,
          onPressed: () => Navigator.of(context)
              .push(AppPageRoute(builder: (_) => PomodoroScreen(habit: habit))),
        ),
      ),
    );
  }
}

/// Lingkaran aksi header (board `25`: dua lingkaran 35dp berikon `ink-muted`,
/// garis 1px `border`, isian `canvas`). Tap target tetap 48dp.
class _HeaderCircleAction extends StatelessWidget {
  const _HeaderCircleAction({
    required this.actionKey,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final Key actionKey;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppIconButton(
      key: actionKey,
      tooltip: tooltip,
      onPressed: onTap,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      padding: EdgeInsets.zero,
      icon: Container(
        width: AppScaffold.backDiameter,
        height: AppScaffold.backDiameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.canvas,
          border: Border.all(color: colors.border),
        ),
        child: Icon(icon, size: 18, color: colors.inkMuted),
      ),
    );
  }
}

/// Keadaan satu sel grid histori.
enum HabitDayState {
  /// Selesai pada hari itu.
  completed,

  /// Ada progres menit, target belum tercapai.
  partial,

  /// Hari ini (belum ditutup) atau hari yang belum terjadi.
  notYet,

  /// Hari yang sudah lewat, dijadwalkan, dan tidak diselesaikan.
  missed,

  /// Tidak dijadwalkan, atau sebelum habit ini dibuat.
  notDue,
}

/// Satu sel grid histori.
@immutable
class HabitHistoryDay {
  const HabitHistoryDay({required this.date, required this.state});

  final DateTime date;
  final HabitDayState state;

  @override
  bool operator ==(Object other) =>
      other is HabitHistoryDay && other.date == date && other.state == state;

  @override
  int get hashCode => Object.hash(date, state);

  @override
  String toString() => 'HabitHistoryDay(${date.toIso8601String()}, $state)';
}

/// Angka di tiga kartu statistik.
@immutable
class HabitDetailStats {
  const HabitDetailStats({
    required this.streakDays,
    required this.completedDays,
    required this.completedInWindow,
    required this.dueInWindow,
    required this.consistencyPercent,
  });

  /// Streak berjalan habit ini (hari berurutan yang dijadwalkan & selesai).
  final int streakDays;

  /// Total hari selesai sepanjang riwayat habit.
  final int completedDays;

  /// Done in the last four weeks, out of the days it was scheduled.
  final int completedInWindow;
  final int dueInWindow;

  /// Persentase hari yang sudah dinilai dan selesai.
  final int consistencyPercent;
}

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// Klasifikasi satu hari di grid histori.
///
/// Aturan yang mengikat: hari yang **belum terjadi** tidak pernah dinilai
/// gagal, dan hari ini yang belum ditutup juga tidak. Hanya hari yang sudah
/// lewat, dijadwalkan, dan tidak diselesaikan yang berstatus
/// [HabitDayState.missed].
@visibleForTesting
HabitDayState habitDayStateFor({
  required DateTime date,
  required DateTime today,
  required bool isDue,
  HabitLog? log,
}) {
  final day = _dateOnly(date);
  final base = _dateOnly(today);

  if (log?.isCompleted ?? false) return HabitDayState.completed;
  // Masa depan: belum bisa dinilai, jangan pernah ditandai gagal.
  if (day.isAfter(base)) return HabitDayState.notYet;
  // Hari yang tidak dijadwalkan bukan kegagalan.
  if (!isDue) return HabitDayState.notDue;
  if ((log?.progressMinutes ?? 0) > 0) return HabitDayState.partial;
  // Hari ini belum tutup buku: belum selesai bukan berarti terlewat.
  if (day == base) return HabitDayState.notYet;
  return HabitDayState.missed;
}

/// Jendela histori [windowDays] hari yang berakhir hari ini, urut lama →
/// baru (indeks terakhir = hari ini).
@visibleForTesting
List<HabitHistoryDay> buildHabitHistory({
  required Habit habit,
  required List<HabitLog> logs,
  required DateTime today,
  int windowDays = HabitDetailScreen.historyWindowDays,
}) {
  final base = _dateOnly(today);
  final byDate = <DateTime, HabitLog>{
    for (final log in logs) _dateOnly(log.date): log,
  };

  final days = <HabitHistoryDay>[];
  for (var back = windowDays - 1; back >= 0; back--) {
    final date = DateTime(base.year, base.month, base.day - back);
    days.add(
      HabitHistoryDay(
        date: date,
        state: habitDayStateFor(
          date: date,
          today: base,
          isDue: isHabitDueOnDate(habit, date),
          log: byDate[date],
        ),
      ),
    );
  }
  return days;
}

/// Tiga angka kartu statistik board, dihitung dari log habit.
@visibleForTesting
HabitDetailStats habitDetailStats({
  required Habit habit,
  required List<HabitLog> logs,
  required DateTime today,
  int windowDays = HabitDetailScreen.historyWindowDays,
}) {
  final completed = <DateTime>{
    for (final log in logs)
      if (log.isCompleted) _dateOnly(log.date),
  };
  final window = buildHabitHistory(
    habit: habit,
    logs: logs,
    today: today,
    windowDays: windowDays,
  );
  final completedInWindow = window
      .where((day) => day.state == HabitDayState.completed)
      .length;
  // Penyebut hanya hari yang benar-benar sudah dinilai: selesai, terlewat,
  // atau sebagian. Hari ini yang belum ditutup & hari yang tidak dijadwalkan
  // tidak menurunkan konsistensi.
  final judged = window
      .where(
        (day) =>
            day.state == HabitDayState.completed ||
            day.state == HabitDayState.missed ||
            day.state == HabitDayState.partial,
      )
      .length;

  return HabitDetailStats(
    streakDays: habitStreak(
      habit: habit,
      completedDates: completed,
      today: today,
    ),
    completedDays: completed.length,
    completedInWindow: completedInWindow,
    dueInWindow: window
        .where((day) => day.state != HabitDayState.notDue)
        .length,
    consistencyPercent: judged == 0
        ? 0
        : ((completedInWindow / judged) * 100).round(),
  );
}
