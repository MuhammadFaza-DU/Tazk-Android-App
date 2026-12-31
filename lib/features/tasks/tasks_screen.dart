import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/glide_items.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/group_heading.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/task_providers.dart';
import 'swipeable_task.dart';
import 'task_card.dart';

/// Key of the add button in the header.
const Key tasksAddButtonKey = ValueKey('tasks-add');
const Key tasksDismissSwipeHintKey = ValueKey('tasks-dismiss-swipe-hint');

// Kept across tab changes, without writing tutorial state to user backups.
final _swipeHintDismissed = StateProvider<bool>((ref) => false);

/// The tasks tab: what is late, today, tomorrow, and later.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  static const _gutter = 20.0;

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final searching = _query.isNotEmpty;
    final tasks = searching
        ? ref.watch(tasksMatchingProvider(_query))
        : ref.watch(openTasksProvider);

    return AppScaffold(
      title: l10n.tasksScreenTitle,
      searchHint: l10n.tasksSearchHint,
      onSearch: (query) => setState(() => _query = query),
      actions: [
        AppIconButton(
          key: tasksAddButtonKey,
          icon: const Icon(Icons.add_rounded),
          tooltip: l10n.addTaskTitle,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          style: IconButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.primary,
          ),
          onPressed: () => openTaskForm(context),
        ),
      ],
      body: switch (tasks) {
        AsyncValue(hasError: true) => Center(
          child: Padding(
            padding: const EdgeInsets.all(_gutter),
            child: ErrorState(
              title: l10n.stateErrorTitle,
              message: l10n.stateErrorMessage,
              retryLabel: l10n.stateRetryAction,
              onRetry: () {
                ref.invalidate(openTasksProvider);
                ref.invalidate(tasksMatchingProvider);
              },
            ),
          ),
        ),
        AsyncValue(:final value?) => LayoutBuilder(
          builder: (context, box) => _list(
            searching
                ? _found(value, l10n)
                : _grouped(value, l10n, height: box.maxHeight),
          ),
        ),
        // A search answers within a frame or two. No skeleton in between.
        _ when searching => _list(const []),
        _ => const Padding(
          padding: EdgeInsets.all(_gutter),
          child: SkeletonList(),
        ),
      },
    );
  }

  Widget _list(List<GlideItem> items) => GlideItems(
    items: items,
    builder: (context, children) => ListView(
      padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: children,
    ),
  );

  GlideItem _row(Task task, {required bool showDate}) => GlideItem(
    ValueKey('task-${task.id}'),
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SwipeableTask(
        task: task,
        child: TaskCard(
          key: taskCardKey(task.id),
          task: task,
          showDate: showDate,
        ),
      ),
    ),
  );

  List<GlideItem> _grouped(
    List<Task> tasks,
    AppLocalizations l10n, {
    required double height,
  }) {
    final colors = context.colors;
    final today = ref.watch(currentDateProvider);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final late = <Task>[], now = <Task>[], next = <Task>[], later = <Task>[];
    for (final task in tasks) {
      final day = DateTime(task.date.year, task.date.month, task.date.day);
      final group = day.isBefore(today)
          ? late
          : day == today
          ? now
          : day == tomorrow
          ? next
          : later;
      group.add(task);
    }
    if (tasks.isEmpty) {
      return [
        GlideItem(
          const ValueKey('empty'),
          Container(
            // The list leaves 24 below, so 24 above puts this in the middle.
            padding: const EdgeInsets.only(top: 24),
            constraints: BoxConstraints(minHeight: math.max(0, height - 24)),
            alignment: Alignment.center,
            child: EmptyState(
              mascot: 'otter-sleep',
              title: l10n.stateEmptyTasksTitle,
              message: l10n.stateEmptyTasksSubtitle,
              action: AppButton.primary(
                label: l10n.stateEmptyTasksAction,
                onPressed: () => openTaskForm(context),
              ),
            ),
          ),
        ),
      ];
    }
    return [
      if (!ref.watch(_swipeHintDismissed))
        GlideItem(
          const ValueKey('task-swipe-hint'),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.taskSwipeHint,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.inkMuted),
                ),
              ),
              AppIconButton(
                key: tasksDismissSwipeHintKey,
                icon: const Icon(Icons.close_rounded, size: 18),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                onPressed: () =>
                    ref.read(_swipeHintDismissed.notifier).state = true,
              ),
            ],
          ),
        ),
      for (final (title, group) in [
        (l10n.tasksLate, late),
        (l10n.tasksToday, now),
        (l10n.tasksTomorrow, next),
        (l10n.tasksLater, later),
      ])
        if (group.isNotEmpty) ...[
          GlideItem(
            ValueKey('heading-$title'),
            GroupHeading(
              title,
              color: group == late ? colors.danger : null,
              trailing: switch (group.where((t) => !t.isCompleted).length) {
                0 => l10n.tasksGroupDone,
                final left => '$left',
              },
            ),
          ),
          for (final task in group)
            _row(task, showDate: group == late || group == later),
        ],
    ];
  }

  List<GlideItem> _found(List<Task> tasks, AppLocalizations l10n) => [
    if (tasks.isEmpty)
      GlideItem(
        const ValueKey('not-found'),
        EmptyState(
          mascot: 'otter-peek',
          title: l10n.searchNoResultsTitle,
          message: l10n.searchNoMatch(_query),
        ),
      )
    else
      GlideItem(
        const ValueKey('found'),
        GroupHeading(l10n.searchFound(tasks.length)),
      ),
    for (final task in tasks) _row(task, showDate: true),
  ];
}
