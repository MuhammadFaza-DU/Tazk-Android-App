import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../motion/slide_switcher.dart';
import '../motion/swap_text.dart';
import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';
import 'app_icon_button.dart';
import 'app_sheet.dart';

/// Key of a month in the sheet, from 1 to 12.
Key monthPickerMonthKey(int month) => ValueKey('month-picker-$month');

const Key monthPickerPreviousYearKey = ValueKey('month-picker-previous');
const Key monthPickerNextYearKey = ValueKey('month-picker-next');

/// A year of months to choose from, [first] to [last].
Future<DateTime?> showMonthPicker(
  BuildContext context, {
  required DateTime selected,
  required DateTime first,
  required DateTime last,
}) => showAppSheet<DateTime>(
  context,
  child: _MonthPicker(selected: selected, first: first, last: last),
);

class _MonthPicker extends StatefulWidget {
  const _MonthPicker({
    required this.selected,
    required this.first,
    required this.last,
  });

  final DateTime selected;
  final DateTime first;
  final DateTime last;

  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int _year = widget.selected.year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          children: [
            Row(
              children: [
                AppIconButton(
                  key: monthPickerPreviousYearKey,
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: l10n.yearPrevious,
                  onPressed: _year > widget.first.year
                      ? () => setState(() => _year--)
                      : null,
                ),
                Expanded(
                  child: SwapText(
                    '$_year',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                AppIconButton(
                  key: monthPickerNextYearKey,
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: l10n.yearNext,
                  onPressed: _year < widget.last.year
                      ? () => setState(() => _year++)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRect(
              child: SlideSwitcher(
                order: _year,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final width = MediaQuery.textScalerOf(context).scale(84);
                    final columns = ((box.maxWidth + 8) ~/ (width + 8)).clamp(
                      1,
                      3,
                    );
                    return Column(
                      spacing: 8,
                      children: [
                        for (var row = 0; row < 12 ~/ columns; row++)
                          Row(
                            spacing: 8,
                            children: [
                              for (var i = 1; i <= columns; i++)
                                Expanded(
                                  child: _month(
                                    context,
                                    l10n,
                                    row * columns + i,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _month(BuildContext context, AppLocalizations l10n, int number) {
    final colors = context.colors;
    final month = DateTime(_year, number);
    final chosen = month == widget.selected;
    final open = !month.isBefore(widget.first) && !month.isAfter(widget.last);
    return Semantics(
      selected: chosen,
      child: TouchSurface(
        press: open,
        child: Material(
          color: chosen ? colors.primary : colors.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: monthPickerMonthKey(number),
            onTap: open ? () => Navigator.of(context).pop(month) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                DateFormat('MMMM', l10n.localeName).format(month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: chosen
                      ? colors.onPrimary
                      : colors.ink.withValues(alpha: open ? 1 : .45),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
