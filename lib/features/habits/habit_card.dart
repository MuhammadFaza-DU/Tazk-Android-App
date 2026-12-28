import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/swap_text.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/day_label.dart';
import '../../core/utils/habit_due.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/completion_checkbox.dart';
import '../../core/widgets/strike_text.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/habit_providers.dart';
import '../../providers/repository_providers.dart';
import 'habit_detail_screen.dart';
import 'habit_labels.dart';

/// Key of the card of a habit.
Key habitCardKey(int id) => ValueKey('habit-card-$id');

void _open(BuildContext context, Habit habit, DateTime? date) =>
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => HabitDetailScreen(habit: habit, date: date),
      ),
    );

TextStyle? _metaStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.colors.inkMuted, height: 1.35);

TextStyle? _nameStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .bodyLarge
    ?.copyWith(
      color: context.colors.ink,
      fontWeight: FontWeight.w600,
      height: 1.3,
    );

/// A habit on [date], with its tick box. A day that has not come yet cannot be
/// ticked.
class HabitCard extends ConsumerWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.date,
    this.showKind = false,
  });

  final Habit habit;
  final DateTime date;

  /// Says that it is a habit, in a list that also has tasks.
  final bool showKind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(currentDateProvider);
    final record = ref.watch(habitDayProvider((habit: habit.id, day: date)));
    final repo = ref.read(habitRepositoryProvider);
    final streak = ref.watch(habitStreakProvider(habit.id));
    final time = habit.scheduledTime;
    final target = habit.hasProgress ? habit.targetMinutes ?? 0 : 0;
    final meta = _metaStyle(context);
    final canTick = !date.isAfter(today);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(6, 8, 14, 8),
      onTap: () => _open(context, habit, date),
      child: Row(
        children: [
          CompletionCheckbox(
            label: habit.name,
            value: record.done,
            onComplete: canTick
                ? () => repo.completeHabitOnDate(habit.id, date)
                : null,
            onUncomplete: canTick
                ? () => repo.uncompleteHabitOnDate(habit.id, date)
                : null,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StrikeText(
                  habit.name,
                  done: record.done,
                  style: _nameStyle(context),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (showKind)
                      AppChip(
                        label: l10n.notifHabitLabel,
                        backgroundColor: context.colors.primaryContainer,
                        foregroundColor: context.colors.primary,
                      ),
                    Text(
                      time == null
                          ? l10n.habitSchedule(habit)
                          : clockLabel(context, time),
                      style: meta,
                    ),
                    if (streak > 0)
                      Text(l10n.habitTimesInRow(streak), style: meta),
                    if (target > 0)
                      SwapText(
                        l10n.homeHabitMinutes(record.minutes, target),
                        style: meta?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A habit that is not on the chosen day, with the [next] day it is.
class HabitNextCard extends ConsumerWidget {
  const HabitNextCard({super.key, required this.habit, required this.next});

  final Habit habit;
  final DateTime next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(currentDateProvider);
    final meta = _metaStyle(context);
    final day = Text(
      l10n.shortDay(next),
      style: meta?.copyWith(
        color: context.colors.primary,
        fontWeight: FontWeight.w600,
      ),
    );
    final away = Text(l10n.daysAway(daysBetween(today, next)), style: meta);
    // Large text leaves no room for the date beside the name.
    final below = MediaQuery.textScalerOf(context).scale(10) > 14;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      onTap: () => _open(context, habit, next),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _nameStyle(context),
                ),
                const SizedBox(height: 3),
                Text(l10n.habitSchedule(habit), style: meta),
                if (below) Wrap(spacing: 10, children: [day, away]),
              ],
            ),
          ),
          if (!below) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [day, away],
            ),
          ],
        ],
      ),
    );
  }
}

/// A habit seen as a plan: which days it falls on, whatever today is.
class HabitPlanCard extends ConsumerWidget {
  const HabitPlanCard({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(currentDateProvider);
    final streak = ref.watch(habitStreakProvider(habit.id));
    final time = habit.scheduledTime;
    final first = habitFirstDay(habit);
    final meta = _metaStyle(context);
    final onWeekdays = habitRhythm(habit) == HabitRhythm.weekdays;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      onTap: () => _open(context, habit, null),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              habit.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _nameStyle(context),
            ),
            if (onWeekdays) ...[
              const SizedBox(height: 6),
              _Weekdays(habit: habit),
            ],
            const SizedBox(height: 3),
            Wrap(
              spacing: 10,
              runSpacing: 2,
              children: [
                if (!onWeekdays) Text(l10n.habitSchedule(habit), style: meta),
                if (time != null) Text(clockLabel(context, time), style: meta),
                if (first.isAfter(today))
                  Text(l10n.habitStartsOn(l10n.shortDay(first)), style: meta),
                if (streak > 0) Text(l10n.habitTimesInRow(streak), style: meta),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Seven small circles, the days of the habit filled.
class _Weekdays extends StatelessWidget {
  const _Weekdays({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final days = habitWeekdays(habit);
    return Semantics(
      label: l10n.habitSchedule(habit),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (var weekday = 1; weekday <= 7; weekday++)
            Container(
              width: 22,
              height: 22,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: days.contains(weekday)
                    ? colors.primary
                    : colors.surfaceAlt,
              ),
              child: FittedBox(
                child: Text(
                  l10n.weekdayShort(weekday).characters.first,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: days.contains(weekday)
                        ? colors.onPrimary
                        : colors.inkMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
