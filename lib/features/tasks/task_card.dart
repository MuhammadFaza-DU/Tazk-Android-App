import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/swap_text.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/day_label.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/completion_checkbox.dart';
import '../../core/widgets/strike_text.dart';
import '../../data/database/database.dart';
import '../../data/models/enums.dart';
import '../../data/repositories/task_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/repository_providers.dart';
import '../../providers/task_providers.dart';
import 'task_form_screen.dart';

/// Key of the card of a task.
Key taskCardKey(int id) => ValueKey('task-card-$id');

extension TaskPriorityLabel on AppLocalizations {
  String taskPriority(TaskPriority priority) => switch (priority) {
    TaskPriority.low => priorityLowShort,
    TaskPriority.medium => priorityMedShort,
    TaskPriority.high => priorityHighShort,
  };
}

/// Opens [task], or a new one on [date].
void openTaskForm(BuildContext context, {Task? task, DateTime? date}) =>
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => TaskFormScreen(task: task, date: date),
      ),
    );

/// Deletes [task] and offers to take that back. Both messages show on
/// [overlay], because the card or form that asked may be gone by then. Returns
/// whether it worked.
Future<bool> deleteTaskFrom(
  BuildContext overlay,
  TaskRepository repo,
  Task task,
) async {
  final l10n = AppLocalizations.of(overlay)!;
  final DeletedTask? deleted;
  try {
    deleted = await repo.deleteTask(task.id);
  } catch (error) {
    debugPrint('deleteTaskFrom: delete failed: $error');
    if (overlay.mounted) showAppSnackbar(overlay, l10n.stateErrorMessage);
    return false;
  }
  if (deleted == null || !overlay.mounted) return true;
  final restorable = deleted;
  showAppSnackbar(
    overlay,
    l10n.taskDeleted,
    actionLabel: l10n.moneyUndo,
    onAction: () async {
      try {
        await repo.restoreTask(restorable);
      } catch (error) {
        debugPrint('deleteTaskFrom: undo failed: $error');
        if (overlay.mounted) showAppSnackbar(overlay, l10n.stateErrorMessage);
      }
    },
  );
  return true;
}

/// Ticks [task]. One from an earlier day leaves the tab with that, so it gets
/// an "Urungkan".
Future<void> completeTaskFrom(
  BuildContext context,
  WidgetRef ref,
  Task task,
) async {
  final l10n = AppLocalizations.of(context)!;
  final overlay = Navigator.of(context).context;
  final repo = ref.read(taskRepositoryProvider);
  final leaves = task.date.isBefore(ref.read(currentDateProvider));
  await repo.completeTask(task.id);
  if (!leaves || !overlay.mounted) return;
  showAppSnackbar(
    overlay,
    l10n.taskFinished(task.title),
    actionLabel: l10n.moneyUndo,
    onAction: () => _taskAction(overlay, () => repo.uncompleteTask(task.id)),
  );
}

Future<void> _taskAction(
  BuildContext context,
  Future<void> Function() run,
) async {
  final message = AppLocalizations.of(context)!.saveFailed;
  final overlay = Navigator.of(context).context;
  try {
    await run();
  } catch (error) {
    debugPrint('Task action failed: ${error.runtimeType}');
    if (overlay.mounted) showAppSnackbar(overlay, message);
  }
}

/// A task with its tick box, priority, and time. A tap opens the form.
class TaskCard extends ConsumerWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.showDate = false,
    this.canDuplicate = true,
  });

  final Task task;

  /// Names the day as well, where the heading above does not.
  final bool showDate;
  final bool canDuplicate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final meta = theme.textTheme.bodySmall?.copyWith(color: colors.inkMuted);
    final time = task.time;
    final checklist = ref.watch(taskSubtasksProvider(task.id));
    final subtasks = checklist.valueOrNull ?? const [];

    return AppCard(
      padding: EdgeInsets.fromLTRB(6, 8, canDuplicate ? 4 : 14, 8),
      onTap: () => openTaskForm(context, task: task),
      child: Row(
        children: [
          CompletionCheckbox(
            label: task.title,
            value: task.isCompleted,
            onComplete: () => _taskAction(
              context,
              () => completeTaskFrom(context, ref, task),
            ),
            onUncomplete: () => _taskAction(
              context,
              () => ref.read(taskRepositoryProvider).uncompleteTask(task.id),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StrikeText(
                  task.title,
                  done: task.isCompleted,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      excludeSemantics: true,
                      label: switch (task.priority) {
                        TaskPriority.low => l10n.priorityLow,
                        TaskPriority.medium => l10n.priorityMedium,
                        TaskPriority.high => l10n.priorityHigh,
                      },
                      child: AppChip.priority(
                        task.priority,
                        label: l10n.taskPriority(task.priority),
                      ),
                    ),
                    if (showDate) Text(l10n.shortDay(task.date), style: meta),
                    if (time != null)
                      Text(clockLabel(context, time), style: meta),
                    if (checklist.hasError)
                      AppIconButton(
                        icon: const Icon(Icons.refresh_rounded),
                        tooltip:
                            '${l10n.taskSubtasksError} ${l10n.stateRetryAction}',
                        onPressed: () =>
                            ref.invalidate(taskSubtasksProvider(task.id)),
                      )
                    else if (subtasks.isNotEmpty)
                      SwapText(
                        l10n.subtaskProgress(
                          subtasks.where((s) => s.isCompleted).length,
                          subtasks.length,
                        ),
                        style: meta,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (canDuplicate)
            AppIconButton(
              icon: const Icon(Icons.copy_rounded),
              iconSize: 18,
              color: colors.inkMuted,
              tooltip: l10n.taskDuplicateTooltip,
              onPressed: () => _taskAction(context, () async {
                await ref.read(taskRepositoryProvider).duplicateTask(task);
              }),
            ),
        ],
      ),
    );
  }
}
