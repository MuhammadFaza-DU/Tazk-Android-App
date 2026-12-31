import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/glide_color.dart';
import '../../core/motion/glide_items.dart';
import '../../core/motion/slide_switcher.dart';
import '../../core/motion/sliding_pill.dart';
import '../../core/motion/swap_text.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/day_label.dart';
import '../../core/utils/habit_due.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/day_picker_sheet.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/group_heading.dart';
import '../../core/widgets/pill_segmented.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_providers.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/habit_providers.dart';
import 'habit_card.dart';
import 'habit_form_screen.dart';

export 'habit_card.dart' show habitCardKey;

/// Key of the add button in the header.
const Key habitsAddButtonKey = ValueKey('habits-add');

/// Key of the ring with how much of the day is done.
const Key habitsSummaryKey = ValueKey('habits-summary');

/// Key of the dates that open the month.
const Key habitsWeekLabelKey = ValueKey('habits-week-label');

/// Key of a day in the week strip.
Key habitsDayKey(DateTime day) =>
    ValueKey('habits-day-${day.year}-${day.month}-${day.day}');

/// The habits tab: the week with the habits of one day, or every habit sorted
/// by how often it comes back. Design in `docs/superpowers/mockups/revisi`.
class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  static const _gutter = 20.0;

  late DateTime _day = ref.read(currentDateProvider);
  bool _all = false;
  String _query = '';

  void _openForm() =>
      Navigator.of(context)
          .push(AppPageRoute<void>(builder: (_) => const HabitFormScreen()));

  void _show(DateTime day) => setState(() => _day = day);

  Future<void> _pickDay(List<Habit> habits) async {
    final others = [
      for (final habit in habits)
        if (habitRhythm(habit) != HabitRhythm.daily) habit,
    ];
    final picked = await showDayPicker(
      context,
      selected: _day,
      today: ref.read(currentDateProvider),
      marked: (day) => others.any((habit) => isHabitDueOnDate(habit, day)),
      note: AppLocalizations.of(context)!.habitsMonthNote,
    );
    if (picked != null && mounted) _show(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    // Someone looking at today keeps looking at today after midnight.
    ref.listen(currentDateProvider, (before, today) {
      if (_day == before) _show(today);
    });

    // The ticks load a moment after the habits. Waiting for both keeps done
    // habits from showing up empty and then ticking themselves.
    final habits = ref.watch(activeHabitsProvider);
    final loaded = ref.watch(habitRecordsProvider);

    return AppScaffold(
      title: l10n.habitsScreenTitle,
      searchHint: l10n.habitsSearchHint,
      onSearch: (query) => setState(() => _query = query),
      actions: [
        AppIconButton(
          key: habitsAddButtonKey,
          icon: const Icon(Icons.add_rounded),
          tooltip: l10n.addHabitTitle,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          style: IconButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.primary,
          ),
          onPressed: _openForm,
        ),
      ],
      body: switch ((habits, loaded)) {
        (AsyncError(), _) || (_, AsyncError()) => Center(
          child: Padding(
            padding: const EdgeInsets.all(_gutter),
            child: ErrorState(
              title: l10n.stateErrorTitle,
              message: l10n.stateErrorMessage,
              retryLabel: l10n.stateRetryAction,
              onRetry: () {
                ref.invalidate(activeHabitsProvider);
                ref.invalidate(habitRecordsProvider);
              },
            ),
          ),
        ),
        (AsyncData(value: final habits), AsyncData()) =>
          habits.isEmpty ? _empty(l10n) : _list(habits, l10n),
        _ => const Padding(
          padding: EdgeInsets.all(_gutter),
          child: SkeletonList(rows: 4),
        ),
      },
    );
  }

  Widget _empty(AppLocalizations l10n) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(_gutter),
      child: EmptyState(
        mascot: 'otter-water',
        title: l10n.homeNoActiveHabits,
        message: l10n.habitsEmptyBody,
        action: AppButton.primary(
          label: l10n.addHabitTitle,
          onPressed: _openForm,
        ),
      ),
    ),
  );

  Widget _list(List<Habit> habits, AppLocalizations l10n) => ListView(
    padding: const EdgeInsets.fromLTRB(_gutter, 4, _gutter, 24),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    children: [
      SlideSwitcher(
        order: _query.isEmpty ? 0 : 1,
        child: _query.isNotEmpty
            ? _SearchResults(habits: habits, query: _query)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PillSegmented<bool>(
                    segments: [
                      (false, l10n.habitsByDay),
                      (true, l10n.habitsAll),
                    ],
                    value: _all,
                    onChanged: (all) => setState(() => _all = all),
                  ),
                  const SizedBox(height: 6),
                  SlideSwitcher(
                    order: _all ? 1 : 0,
                    child: _all
                        ? _AllHabits(habits: habits)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _WeekHeader(
                                day: _day,
                                onStep: (days) => _show(
                                  DateTime(
                                    _day.year,
                                    _day.month,
                                    _day.day + days,
                                  ),
                                ),
                                onPick: () => _pickDay(habits),
                              ),
                              SlideSwitcher(
                                order:
                                    daysBetween(DateTime(2000, 1, 3), _day) ~/
                                    7,
                                child: _WeekStrip(
                                  monday: mondayOf(_day),
                                  selected: _day,
                                  habits: habits,
                                  onSelect: _show,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SlideSwitcher(
                                order: daysBetween(DateTime(2000), _day),
                                child: _DayView(day: _day),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
      ),
    ],
  );
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({
    required this.day,
    required this.onStep,
    required this.onPick,
  });

  final DateTime day;
  final ValueChanged<int> onStep;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final monday = mondayOf(day);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    return Row(
      children: [
        AppIconButton(
          icon: const Icon(Icons.chevron_left_rounded),
          tooltip: l10n.weekPrevious,
          onPressed: () => onStep(-7),
        ),
        Expanded(
          child: TouchSurface(
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                button: true,
                hint: l10n.pickDate,
                child: InkWell(
                  key: habitsWeekLabelKey,
                  onTap: onPick,
                  borderRadius: BorderRadius.circular(10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(
                      heightFactor: 1,
                      child: SwapText(
                        l10n.weekRange(
                          l10n.dayAndMonth(monday),
                          l10n.dayAndMonth(sunday),
                        ),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: colors.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        AppIconButton(
          icon: const Icon(Icons.chevron_right_rounded),
          tooltip: l10n.weekNext,
          onPressed: () => onStep(7),
        ),
      ],
    );
  }
}

/// Monday to Sunday. A dot means something is left to do that day.
class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({
    required this.monday,
    required this.selected,
    required this.habits,
    required this.onSelect,
  });

  final DateTime monday;
  final DateTime selected;
  final List<Habit> habits;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final theme = Theme.of(context);
    final today = ref.watch(currentDateProvider);
    final records = ref.watch(habitRecordsProvider).valueOrNull ?? const {};

    return SizedBox(
      height:
          66 * MediaQuery.textScalerOf(context).scale(10).clamp(10, 15) / 10,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(MediaQuery.sizeOf(context).width - 40, 48 * 7),
          child: Stack(
            children: [
              SlidingPill(
                index: daysBetween(monday, selected).clamp(0, 6),
                count: 7,
                color: colors.primary,
                radius: 16,
              ),
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    SizedBox(
                      width: math.max(
                        48,
                        (MediaQuery.sizeOf(context).width - 40) / 7,
                      ),
                      child: Builder(
                        builder: (context) {
                          final day = DateTime(
                            monday.year,
                            monday.month,
                            monday.day + i,
                          );
                          final chosen = day == selected;
                          final left = habits.any(
                            (habit) =>
                                isHabitDueOnDate(habit, day) &&
                                !(records[habit.id]?[day]?.done ?? false),
                          );
                          return Semantics(
                            button: true,
                            selected: chosen,
                            label: left
                                ? l10n.habitsLeftOn(l10n.longDay(day))
                                : l10n.longDay(day),
                            excludeSemantics: true,
                            onTap: () => onSelect(day),
                            child: TouchSurface(
                              radius: 16,
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  key: habitsDayKey(day),
                                  onTap: () => onSelect(day),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                      vertical: 3,
                                    ),
                                    decoration: day == today
                                        ? BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: colors.primary,
                                              width: 1.5,
                                            ),
                                          )
                                        : null,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Column(
                                        children: [
                                          GlideColor(
                                            chosen
                                                ? colors.onPrimary
                                                : colors.inkMuted,
                                            builder: (context, color) => Text(
                                              l10n.weekdayShort(i + 1),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(color: color),
                                            ),
                                          ),
                                          GlideColor(
                                            chosen
                                                ? colors.onPrimary
                                                : colors.ink,
                                            builder: (context, color) => Text(
                                              '${day.day}',
                                              style: theme
                                                  .textTheme
                                                  .headlineSmall
                                                  ?.copyWith(
                                                    fontSize: 17,
                                                    height: 1.2,
                                                    color: color,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          AnimatedScale(
                                            scale: left ? 1 : 0,
                                            duration: context.motion(
                                              AppMotion.quick,
                                            ),
                                            curve: AppMotion.easeStandard,
                                            child: GlideColor(
                                              chosen
                                                  ? colors.onPrimary
                                                  : colors.clay,
                                              builder: (context, color) =>
                                                  Container(
                                                    width: 6,
                                                    height: 6,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: color,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

GlideItem _heading(String text, {String? trailing}) => GlideItem(
  ValueKey('heading-$text'),
  GroupHeading(text, trailing: trailing),
);

Widget _column(BuildContext context, List<Widget> children) =>
    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);

GlideItem _card(Habit habit, Widget card) => GlideItem(
  ValueKey('habit-${habit.id}-${card.runtimeType}'),
  Padding(padding: const EdgeInsets.only(bottom: 10), child: card),
);

/// The habits of [day] by time of day, then the ones that come later.
class _DayView extends ConsumerWidget {
  const _DayView({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(currentDateProvider);
    final habits = ref.watch(activeHabitsProvider).valueOrNull ?? const [];
    final records = ref.watch(habitRecordsProvider).valueOrNull ?? const {};

    int minutes(Habit habit) {
      final time = habit.scheduledTime;
      return time == null ? 24 * 60 : time.hour * 60 + time.minute;
    }

    final due =
        [
          for (final habit in habits)
            if (isHabitDueOnDate(habit, day)) habit,
        ]..sort((a, b) {
          final byTime = minutes(a).compareTo(minutes(b));
          return byTime == 0 ? a.id.compareTo(b.id) : byTime;
        });
    final done = due
        .where((habit) => records[habit.id]?[day]?.done ?? false)
        .length;

    // Always counted from today or later: a past day has nothing "coming up".
    final after = day.isBefore(today)
        ? today
        : DateTime(day.year, day.month, day.day + 1);
    final later = <(Habit, DateTime)>[
      for (final habit in habits)
        if (!isHabitDueOnDate(habit, day))
          if (nextHabitDate(habit, after) case final next?) (habit, next),
    ]..sort((a, b) => a.$2.compareTo(b.$2));

    return GlideItems(
      builder: _column,
      items: [
        if (due.isEmpty)
          GlideItem(
            const ValueKey('empty'),
            EmptyState(
              mascot: 'otter-water',
              title: l10n.habitsNoneTitle,
              message: l10n.habitsNoneOn(l10n.longDay(day)),
            ),
          )
        else if (day.isAfter(today))
          GlideItem(
            const ValueKey('info'),
            _InfoCard(l10n.habitsNotYet(l10n.longDay(day))),
          )
        else
          GlideItem(
            const ValueKey('summary'),
            _Summary(
              title: l10n.longDay(day),
              done: done,
              total: due.length,
              isToday: day == today,
            ),
          ),
        for (final (title, from, to) in [
          (l10n.partMorning, 0, 11 * 60),
          (l10n.partAfternoon, 11 * 60, 18 * 60),
          (l10n.partEvening, 18 * 60, 24 * 60),
          (l10n.partAnytime, 24 * 60, 24 * 60 + 1),
        ])
          if (due.where((h) => minutes(h) >= from && minutes(h) < to).toList()
              case final part when part.isNotEmpty) ...[
            _heading(title),
            for (final habit in part)
              _card(
                habit,
                HabitCard(key: habitCardKey(habit.id), habit: habit, date: day),
              ),
          ],
        if (later.isNotEmpty) _heading(l10n.habitsNext),
        for (final (habit, next) in later)
          _card(
            habit,
            HabitNextCard(
              key: habitCardKey(habit.id),
              habit: habit,
              next: next,
            ),
          ),
      ],
    );
  }
}

/// Every habit that still has a day to come, by how often it comes back.
class _AllHabits extends ConsumerWidget {
  const _AllHabits({required this.habits});

  final List<Habit> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(currentDateProvider);
    final current = habits.where((h) => nextHabitDate(h, today) != null);
    return GlideItems(
      builder: _column,
      items: [
        for (final (rhythm, title) in [
          (HabitRhythm.daily, l10n.habitGroupDaily),
          (HabitRhythm.weekdays, l10n.habitGroupWeekdays),
          (HabitRhythm.interval, l10n.habitGroupInterval),
          (HabitRhythm.monthly, l10n.habitGroupMonthly),
        ])
          if (current.where((h) => habitRhythm(h) == rhythm).toList()
              case final group when group.isNotEmpty) ...[
            _heading(title, trailing: l10n.habitsCount(group.length)),
            for (final habit in group)
              _card(
                habit,
                HabitPlanCard(key: habitCardKey(habit.id), habit: habit),
              ),
          ],
      ],
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.habits, required this.query});

  final List<Habit> habits;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final wanted = query.toLowerCase();
    final categories = {
      for (final category
          in ref.watch(categoriesProvider).valueOrNull ?? const <Category>[])
        category.id: category.name.toLowerCase(),
    };
    final found = [
      for (final habit in habits)
        if (habit.name.toLowerCase().contains(wanted) ||
            (categories[habit.categoryId]?.contains(wanted) ?? false))
          habit,
    ];
    return GlideItems(
      builder: _column,
      items: [
        if (found.isEmpty)
          GlideItem(
            const ValueKey('empty'),
            EmptyState(
              mascot: 'otter-peek',
              title: l10n.searchNoResultsTitle,
              message: l10n.searchNoMatch(query),
            ),
          )
        else
          GlideItem(
            const ValueKey('found'),
            GroupHeading(l10n.searchFound(found.length)),
          ),
        for (final habit in found)
          _card(
            habit,
            HabitPlanCard(key: habitCardKey(habit.id), habit: habit),
          ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: context.colors.primaryContainer,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: context.colors.primary),
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.title,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final String title;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final support = switch ((isToday, done)) {
      (true, final n) when n >= total => l10n.habitsAllDone,
      (true, 0) => l10n.habitsNoneDone,
      (true, _) => l10n.habitsSomeDone,
      (false, final n) when n >= total => l10n.habitsPastDone,
      (false, _) => l10n.habitsPastLeft,
    };
    return Container(
      key: habitsSummaryKey,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _Ring(done: done, total: total),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SwapText(
                  support,
                  maxLines: null,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.primary,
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

class _Ring extends StatelessWidget {
  const _Ring({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: AppLocalizations.of(context)!.homeHabitsProgress(done, total),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: total == 0 ? 0 : done / total),
        duration: context.motion(AppMotion.fill),
        curve: AppMotion.easeStandard,
        builder: (context, share, child) => CustomPaint(
          painter: _RingPainter(share, colors.surface, colors.primary),
          child: child,
        ),
        child: SizedBox.square(
          dimension: 58,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SwapText(
                  '$done/$total',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: 15,
                    color: colors.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.share, this.track, this.fill);

  final double share;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(center, 25, paint);
    if (share <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 25),
      -math.pi / 2,
      2 * math.pi * share.clamp(0, 1),
      false,
      paint..color = fill,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.share != share || old.track != track || old.fill != fill;
}
