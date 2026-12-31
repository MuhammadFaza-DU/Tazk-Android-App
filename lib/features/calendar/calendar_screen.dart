import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/motion/glide_color.dart';
import '../../core/motion/glide_items.dart';
import '../../core/motion/slide_switcher.dart';
import '../../core/motion/swap_text.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/day_label.dart';
import '../../core/utils/habit_due.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/group_heading.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/habit_providers.dart';
import '../../providers/repository_providers.dart';
import '../../providers/task_providers.dart';
import '../habits/habit_card.dart';
import '../tasks/swipeable_task.dart';
import '../tasks/task_card.dart';

const Key calendarMonthLabelKey = Key('calendar_month_label');
const Key calendarPrevMonthKey = Key('calendar_prev_month');
const Key calendarNextMonthKey = Key('calendar_next_month');
const Key calendarGridCardKey = Key('calendar_grid_card');
const Key calendarDayPanelKey = Key('calendar_day_panel');
const Key calendarAddButtonKey = Key('calendar_add');

/// Key of a date in the grid.
Key calendarDayKey(DateTime date) =>
    Key('calendar_day_${date.year}-${date.month}-${date.day}');

/// Key of the dot of a date. Only there while something is left to do.
Key calendarMarkerKey(DateTime date) =>
    Key('calendar_marker_${date.year}-${date.month}-${date.day}');

const double _gutter = 20;

/// A month with a dot on every day that has something left to do, and the
/// tasks and habits of the chosen day below it.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  static final _first = DateTime(2000);
  static final _last = DateTime(2100, 12, 31);

  /// Below this the grid leaves no room for the day, so both scroll together.
  static const _roomy = 600.0;

  late DateTime _day = ref.read(currentDateProvider);
  late DateTime _month = DateTime(_day.year, _day.month);

  void _showMonth(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  void _select(DateTime day) => setState(() {
    _day = dateOnly(day);
    _month = DateTime(day.year, day.month);
  });

  Future<void> _move(Task task, DateTime day) async {
    final date = dateOnly(day);
    if (date == dateOnly(task.date)) return;
    final l10n = AppLocalizations.of(context)!;
    final overlay = Navigator.of(context).context;
    final repo = ref.read(taskRepositoryProvider);
    final time = task.time;
    try {
      await repo.updateTask(
        task.copyWith(
          date: date,
          time: Value(
            time == null
                ? null
                : DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  ),
          ),
        ),
      );
    } catch (error) {
      debugPrint('CalendarScreen: move failed: $error');
      if (overlay.mounted) showAppSnackbar(overlay, l10n.saveFailed);
      return;
    }
    if (!overlay.mounted) return;
    showAppSnackbar(
      overlay,
      l10n.taskMovedMessage(task.title, l10n.longDay(date)),
      actionLabel: l10n.moneyUndo,
      onAction: () async {
        try {
          await repo.updateTask(task);
        } catch (error) {
          debugPrint('CalendarScreen: undo move failed: $error');
          if (overlay.mounted) showAppSnackbar(overlay, l10n.saveFailed);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    // Someone looking at today keeps looking at today after midnight.
    ref.listen(currentDateProvider, (before, today) {
      if (_day == before) _select(today);
    });

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter - 12, 0),
      child: Row(
        children: [
          Expanded(
            child: SwapText(
              l10n.monthAndYear(_month),
              key: calendarMonthLabelKey,
              maxLines: null,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: colors.ink),
            ),
          ),
          AppIconButton(
            key: calendarPrevMonthKey,
            icon: const Icon(Icons.chevron_left_rounded),
            color: colors.ink,
            tooltip: l10n.moneyPreviousMonth,
            onPressed: _month.isAfter(_first) ? () => _showMonth(-1) : null,
          ),
          AppIconButton(
            key: calendarNextMonthKey,
            icon: const Icon(Icons.chevron_right_rounded),
            color: colors.ink,
            tooltip: l10n.moneyNextMonth,
            onPressed: _month.isBefore(DateTime(_last.year, _last.month))
                ? () => _showMonth(1)
                : null,
          ),
        ],
      ),
    );
    final grid = Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 4, _gutter, 0),
      child: _Grid(
        first: _first,
        last: _last,
        month: _month,
        selected: _day,
        onSelect: _select,
        onMonth: (month) => setState(() => _month = month),
        onDrop: _move,
      ),
    );
    Widget day({required bool scrolls}) => SlideSwitcher(
      expand: scrolls,
      order: daysBetween(_first, _day),
      child: _DayPanel(
        day: _day,
        scrolls: scrolls,
        onMove: (task) async {
          final picked = await pickAppDate(
            context,
            initialDate: task.date,
            firstDate: _first,
            lastDate: _last,
          );
          if (mounted && picked != null) await _move(task, picked);
        },
      ),
    );

    return AppScaffold(
      title: l10n.navCalendar,
      actions: [
        AppIconButton(
          icon: const Icon(Icons.view_list_rounded),
          tooltip: l10n.calendarList,
          onPressed: () async {
            final month = _month;
            final picked = await showAppSheet<DateTime>(
              context,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: DateTime(month.year, month.month + 1, 0).day,
                itemBuilder: (context, index) {
                  final day = DateTime(month.year, month.month, index + 1);
                  return ListTile(
                    minTileHeight: 48,
                    selected: day == _day,
                    title: Text(
                      DateFormat.yMMMMEEEEd(l10n.localeName).format(day),
                    ),
                    onTap: () => Navigator.pop(context, day),
                  );
                },
              ),
            );
            if (mounted && picked != null) _select(picked);
          },
        ),
        AppIconButton(
          key: calendarAddButtonKey,
          icon: const Icon(Icons.add_rounded),
          tooltip: l10n.addTaskTitle,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          style: IconButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.primary,
          ),
          onPressed: () => openTaskForm(context, date: _day),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, box) =>
            box.maxHeight < _roomy ||
                MediaQuery.textScalerOf(context).scale(1) > 1.5
            ? ListView(children: [header, grid, day(scrolls: false)])
            : Column(
                children: [
                  header,
                  grid,
                  Expanded(child: ClipRect(child: day(scrolls: true))),
                ],
              ),
      ),
    );
  }
}

class _Grid extends ConsumerWidget {
  const _Grid({
    required this.first,
    required this.last,
    required this.month,
    required this.selected,
    required this.onSelect,
    required this.onMonth,
    required this.onDrop,
  });

  final DateTime first;
  final DateTime last;
  final DateTime month;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<DateTime> onMonth;
  final void Function(Task task, DateTime day) onDrop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final weekday = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: colors.inkMuted);
    final today = ref.watch(currentDateProvider);
    final tasks = [
      for (var offset = -1; offset <= 1; offset++)
        ...?ref
            .watch(
              tasksInMonthProvider(DateTime(month.year, month.month + offset)),
            )
            .valueOrNull,
    ];
    final habits =
        ref.watch(activeHabitsProvider).valueOrNull ?? const <Habit>[];
    final records = ref.watch(habitRecordsProvider).valueOrNull;

    // Only what is still open: the dot leaves once the whole day is done.
    final openDays = {
      for (final task in tasks)
        if (!task.isCompleted) dateOnly(task.date),
      if (records != null)
        for (
          var d = -5;
          d <= DateTime(month.year, month.month + 1, 0).day + 6;
          d++
        )
          if (DateTime(month.year, month.month, d) case final day
              when habits.any(
                (habit) =>
                    isHabitDueOnDate(habit, day) &&
                    !(records[habit.id]?[day]?.done ?? false),
              ))
            day,
    };

    Widget cell(DateTime moment, {bool outside = false}) {
      final day = dateOnly(moment);
      final chosen = day == selected;
      return DragTarget<Task>(
        onAcceptWithDetails: (details) => onDrop(details.data, day),
        builder: (context, dragged, _) => Center(
          child: SizedBox(
            width: 48,
            height: 48,
            child: TouchSurface(
              radius: 10,
              child: Center(
                child: SizedBox(
                  width: 44,
                  height: 40,
                  child: AnimatedContainer(
                    key: calendarDayKey(day),
                    duration: context.motion(AppMotion.quick),
                    curve: AppMotion.easeStandard,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: chosen
                          ? colors.primary
                          : dragged.isNotEmpty
                          ? colors.primaryContainer
                          : colors.primary.withValues(alpha: 0),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: colors.honey.withValues(
                          alpha: day == today ? 1 : 0,
                        ),
                        width: 2,
                      ),
                    ),
                    child: GlideColor(
                      chosen
                          ? colors.onPrimary
                          : outside
                          ? colors.inkMuted
                          : colors.ink,
                      builder: (context, color) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${day.day}',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: color),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      key: calendarGridCardKey,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border),
      ),
      child: TableCalendar<Object>(
        locale: l10n.localeName,
        firstDay: first,
        lastDay: last,
        focusedDay: month,
        currentDay: today,
        headerVisible: false,
        startingDayOfWeek: StartingDayOfWeek.monday,
        availableGestures: AvailableGestures.horizontalSwipe,
        rowHeight: 48,
        daysOfWeekHeight: 22,
        pageAnimationEnabled: !context.reduceMotion,
        pageAnimationDuration: AppMotion.base,
        pageAnimationCurve: AppMotion.easeStandard,
        formatAnimationDuration: context.motion(AppMotion.base),
        formatAnimationCurve: AppMotion.easeStandard,
        calendarStyle: const CalendarStyle(cellMargin: EdgeInsets.zero),
        selectedDayPredicate: (day) => dateOnly(day) == selected,
        onDaySelected: (day, _) => onSelect(day),
        onPageChanged: (day) => onMonth(DateTime(day.year, day.month)),
        calendarBuilders: CalendarBuilders<Object>(
          markerBuilder: (context, moment, _) {
            final day = dateOnly(moment);
            final open = openDays.contains(day);
            // CellContent excludes its descendants. Merge status from its
            // sibling into the same date node, keeping the native tap action.
            return Positioned.fill(
              child: Semantics(
                button: true,
                selected: day == selected,
                label: [
                  if (day == today) l10n.dayTodayLower,
                  if (day.month != month.month) l10n.calendarOutside,
                  if (open) l10n.calendarOpen,
                ].join(', '),
                child: IgnorePointer(
                  child: Align(
                    alignment: const Alignment(0, .68),
                    child: AnimatedScale(
                      scale: open ? 1 : 0,
                      duration: context.motion(AppMotion.quick),
                      curve: AppMotion.easeStandard,
                      child: AnimatedContainer(
                        key: open ? calendarMarkerKey(day) : null,
                        duration: context.motion(AppMotion.quick),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: day == selected
                                ? colors.onPrimary
                                : colors.warningStrong,
                            width: 1.5,
                          ),
                          color: day == selected
                              ? colors.onPrimary
                              : colors.honey,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
          dowBuilder: (context, day) => ExcludeSemantics(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.weekdayShort(day.weekday), style: weekday),
              ),
            ),
          ),
          defaultBuilder: (_, day, _) => cell(day),
          outsideBuilder: (_, day, _) => cell(day, outside: true),
          todayBuilder: (_, day, _) => cell(day),
          selectedBuilder: (_, day, _) => cell(day),
        ),
      ),
    );
  }
}

/// The tasks and habits of [day], one card each.
class _DayPanel extends ConsumerWidget {
  const _DayPanel({
    required this.day,
    required this.scrolls,
    required this.onMove,
  });
  final ValueChanged<Task> onMove;

  final DateTime day;
  final bool scrolls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final loaded = ref.watch(tasksForDateProvider(day));
    final habits = ref.watch(habitsForDateProvider(day));
    const padding = EdgeInsets.fromLTRB(_gutter, 4, _gutter, _gutter);

    if (loaded.hasError) {
      return Padding(
        padding: const EdgeInsets.all(_gutter),
        child: ErrorState(
          title: l10n.stateErrorTitle,
          message: l10n.stateErrorMessage,
          retryLabel: l10n.stateRetryAction,
          onRetry: () => ref.invalidate(tasksForDateProvider(day)),
        ),
      );
    }
    final tasks = loaded.valueOrNull;
    if (tasks == null || !ref.watch(habitRecordsProvider).hasValue) {
      return const Padding(
        padding: EdgeInsets.all(_gutter),
        child: SkeletonList(rows: 2),
      );
    }

    GlideItem item(LocalKey key, Widget card) => GlideItem(
      key,
      Padding(padding: const EdgeInsets.only(bottom: 10), child: card),
    );
    final count = tasks.length + habits.length;
    return GlideItems(
      key: calendarDayPanelKey,
      builder: (context, children) => scrolls
          ? ListView(padding: padding, children: children)
          : Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
      items: [
        GlideItem(
          const ValueKey('heading'),
          GroupHeading(
            l10n.longDay(day),
            trailing: count == 0 ? null : l10n.calendarItems(count),
          ),
        ),
        if (count == 0)
          item(
            const ValueKey('empty'),
            EmptyState(
              title: l10n.noTasksHabitsThisDate,
              message: l10n.calendarEmptyBody,
              action: AppButton.primary(
                label: l10n.addTaskTitle,
                onPressed: () => openTaskForm(context, date: day),
              ),
            ),
          ),
        for (final task in tasks)
          item(
            ValueKey('task-${task.id}'),
            _Movable(
              task: task,
              child: Row(
                children: [
                  Expanded(
                    child: SwipeableTask(
                      task: task,
                      child: TaskCard(
                        key: taskCardKey(task.id),
                        task: task,
                        canDuplicate: false,
                      ),
                    ),
                  ),
                  AppIconButton(
                    icon: const Icon(Icons.edit_calendar_rounded),
                    tooltip: l10n.calendarMoveAction,
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    onPressed: () => onMove(task),
                  ),
                ],
              ),
            ),
          ),
        for (final habit in habits)
          item(
            ValueKey('habit-${habit.id}'),
            HabitCard(
              key: habitCardKey(habit.id),
              habit: habit,
              date: day,
              showKind: true,
            ),
          ),
        if (tasks.isNotEmpty)
          GlideItem(
            const ValueKey('hint'),
            Text(
              l10n.calendarMoveHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.colors.inkMuted),
            ),
          ),
      ],
    );
  }
}

/// Lifts off after a long press, to be dropped on another date. A plain drag
/// keeps scrolling the list.
class _Movable extends StatelessWidget {
  const _Movable({required this.task, required this.child});

  final Task task;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LongPressDraggable<Task>(
      data: task,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: FractionalTranslation(
        translation: const Offset(-.5, -1.2),
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colors.primary, width: 1.5),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                task.title,
                style: Theme.of(context).textTheme.bodyLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: child),
      child: child,
    );
  }
}
