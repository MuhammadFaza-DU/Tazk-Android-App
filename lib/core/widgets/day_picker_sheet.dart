import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../motion/slide_switcher.dart';
import '../motion/swap_text.dart';
import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';
import '../utils/day_label.dart';
import 'app_icon_button.dart';
import 'app_sheet.dart';

/// Key of one day in the sheet.
Key dayPickerDayKey(DateTime day) =>
    ValueKey('day-picker-${day.year}-${day.month}-${day.day}');

/// A month to jump to a day in. [marked] days get a dot, explained by [note].
Future<DateTime?> showDayPicker(
  BuildContext context, {
  required DateTime selected,
  required DateTime today,
  required bool Function(DateTime day) marked,
  required String note,
}) => showAppSheet<DateTime>(
  context,
  child: _DayPicker(
    selected: selected,
    today: today,
    marked: marked,
    note: note,
  ),
);

class _DayPicker extends StatefulWidget {
  const _DayPicker({
    required this.selected,
    required this.today,
    required this.marked,
    required this.note,
  });

  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime day) marked;
  final String note;

  @override
  State<_DayPicker> createState() => _DayPickerState();
}

class _DayPickerState extends State<_DayPicker> {
  late DateTime _month = DateTime(widget.selected.year, widget.selected.month);

  void _step(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final muted = theme.textTheme.labelMedium?.copyWith(color: colors.inkMuted);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          children: [
            Row(
              children: [
                AppIconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: material.previousMonthTooltip,
                  onPressed: _month.year <= 2000 && _month.month == 1
                      ? null
                      : () => _step(-1),
                ),
                Expanded(
                  child: SwapText(
                    l10n.monthAndYear(_month),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                AppIconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: material.nextMonthTooltip,
                  onPressed: _month.year >= 2100 ? null : () => _step(1),
                ),
              ],
            ),
            Row(
              children: [
                for (var weekday = 1; weekday <= 7; weekday++)
                  Expanded(
                    child: ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.weekdayShort(weekday), style: muted),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            ClipRect(
              child: SlideSwitcher(
                order: _month.year * 12 + _month.month,
                child: _MonthGrid(
                  month: _month,
                  selected: widget.selected,
                  today: widget.today,
                  marked: widget.marked,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(widget.note, textAlign: TextAlign.center, style: muted),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.today,
    required this.marked,
  });

  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime day) marked;

  @override
  Widget build(BuildContext context) {
    final first = mondayOf(month);
    return Column(
      children: [
        // Six rows always, so the sheet keeps its height between months.
        for (var week = 0; week < 6; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _day(
                    context,
                    DateTime(first.year, first.month, first.day + week * 7 + i),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(BuildContext context, DateTime day) {
    if (day.month != month.month) return const SizedBox(height: 48);
    final colors = context.colors;
    final chosen = day == selected;
    final hasMark = marked(day);
    return Semantics(
      selected: chosen,
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: TouchSurface(
          child: Material(
            color: chosen ? colors.primary : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: day == today && !chosen
                  ? BorderSide(color: colors.primary, width: 1.5)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: dayPickerDayKey(day),
              onTap: () => Navigator.of(context).pop(day),
              child: SizedBox(
                height: 46,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${day.day}',
                        semanticsLabel: AppLocalizations.of(context)!
                            .longDay(day),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: chosen ? colors.onPrimary : colors.ink,
                        ),
                      ),
                    ),
                    if (hasMark)
                      Positioned(
                        bottom: 5,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: chosen ? colors.onPrimary : colors.clay,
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
  }
}
