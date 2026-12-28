import 'package:material_ui/material_ui.dart';

import '../../core/utils/day_label.dart';
import '../../core/utils/habit_due.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/choice_tile.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

/// Keys of the two answers and the button that carries one out.
const Key habitDeleteOnlyKey = ValueKey('habit-delete-only');
const Key habitDeleteFromKey = ValueKey('habit-delete-from');
const Key habitDeleteConfirmKey = ValueKey('habit-delete-confirm');

enum HabitDeletion { onlyThisDay, fromThisDay }

/// Asks how much of [habit] goes: [day] alone, or everything from it on. With
/// no day left to choose, it asks about the habit as a whole.
Future<HabitDeletion?> askHabitDeletion(
  BuildContext context, {
  required Habit habit,
  required DateTime? day,
}) => showAppSheet<HabitDeletion>(
  context,
  child: _DeleteSheet(habit: habit, day: day),
);

class _DeleteSheet extends StatefulWidget {
  const _DeleteSheet({required this.habit, required this.day});

  final Habit habit;
  final DateTime? day;

  @override
  State<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends State<_DeleteSheet> {
  late var _choice = widget.day == null
      ? HabitDeletion.fromThisDay
      : HabitDeletion.onlyThisDay;

  void _choose(HabitDeletion choice) => setState(() => _choice = choice);

  List<Widget> _choices(AppLocalizations l10n, DateTime date) {
    final day = l10n.longDay(date);
    return [
      ChoiceTile(
        key: habitDeleteOnlyKey,
        title: l10n.habitDeleteOnly(day),
        note: l10n.habitDeleteOnlyNote,
        selected: _choice == HabitDeletion.onlyThisDay,
        onTap: () => _choose(HabitDeletion.onlyThisDay),
      ),
      const SizedBox(height: 10),
      ChoiceTile(
        key: habitDeleteFromKey,
        title: l10n.habitDeleteFrom(day),
        note: habitFirstDay(widget.habit).isBefore(date)
            ? l10n.habitDeleteFromNote
            : l10n.habitDeleteAllNote,
        selected: _choice == HabitDeletion.fromThisDay,
        onTap: () => _choose(HabitDeletion.fromThisDay),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.habitDeleteTitle(widget.habit.name),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            if (widget.day case final day?)
              ..._choices(l10n, day)
            else
              Text(l10n.habitDeleteAllNote),
            const SizedBox(height: 18),
            AppButton.danger(
              key: habitDeleteConfirmKey,
              label: l10n.deleteButton,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(_choice),
            ),
            const SizedBox(height: 4),
            AppButton.ghost(
              label: l10n.cancelButton,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
