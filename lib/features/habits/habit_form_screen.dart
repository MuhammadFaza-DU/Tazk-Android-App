import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/glide_color.dart';
import '../../core/motion/glide_items.dart';
import '../../core/motion/swap_text.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/day_label.dart';
import '../../core/utils/habit_due.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/category_picker.dart';
import '../../core/widgets/leave_guard.dart';
import '../../data/database/database.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/repository_providers.dart';

/// Key of one answer to how often the habit comes back.
Key habitFormRhythmKey(HabitRhythm rhythm) =>
    ValueKey('habit-form-rhythm-${rhythm.name}');

/// Key of a weekday, from 1 (Monday) to 7.
Key habitFormDayKey(int weekday) => ValueKey('habit-form-day-$weekday');

const Key habitFormIntervalKey = ValueKey('habit-form-interval');
const Key habitFormMonthDayKey = ValueKey('habit-form-month-day');
const Key habitFormStartKey = ValueKey('habit-form-start');

/// Key of the line saying when the habit first shows up.
const Key habitFormInfoKey = ValueKey('habit-form-info');
const Key habitFormReminderRowKey = ValueKey('habit-form-reminder');
const Key habitFormProgressCardKey = ValueKey('habit-form-progress');
const Key habitFormTargetRowKey = ValueKey('habit-form-target');
const Key habitFormSaveButtonKey = ValueKey('habit-form-save');

class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  /// Null means "create new habit"; non-null means "edit existing habit".
  final Habit? habit;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  static const _gutter = 20.0;
  static const _maxInterval = 365;

  final _formKey = GlobalKey<FormState>();
  final _targetFocus = FocusNode();

  late final DateTime _today = ref.read(currentDateProvider);
  late final Habit? _old = widget.habit;

  late final _name = TextEditingController(text: _old?.name);
  late final _target = TextEditingController(
    text: _old?.targetMinutes?.toString(),
  );
  late final _interval = TextEditingController(
    text:
        '${switch (_old?.customInterval) {
          final every? when every > 1 => every,
          _ => 2,
        }}',
  );
  late final _monthDay = TextEditingController(
    text: '${_old == null ? _today.day : _oldMonthDay(_old)}',
  );

  late HabitRhythm _rhythm = _old == null
      ? HabitRhythm.daily
      : habitRhythm(_old);

  /// Weekdays as bits, Monday first.
  late int _days = _old == null || _rhythm != HabitRhythm.weekdays
      ? 0
      : habitWeekdays(_old).fold(0, (mask, day) => mask | 1 << (day - 1));

  late DateTime _start = dateOnly(
    _old == null ? _today : _old.startDate ?? _old.createdAt,
  );
  late DateTime? _end = _old?.endDate;
  late TimeOfDay? _time = switch (_old?.scheduledTime) {
    final time? => TimeOfDay.fromDateTime(time),
    null => null,
  };
  late bool _hasTarget = _old?.hasProgress ?? false;
  late int? _category = _old?.categoryId;
  bool _saving = false;

  late final Object _daysAtOpen = _daysNow;
  late final Object _formAtOpen = _formNow;

  int _oldMonthDay(Habit habit) => habitRhythm(habit) == HabitRhythm.monthly
      ? habitMonthDay(habit)
      : _today.day;

  /// Everything that decides which days the habit falls on.
  Object get _daysNow => (
    _rhythm,
    _rhythm == HabitRhythm.weekdays ? _days : null,
    _rhythm == HabitRhythm.interval ? _interval.text : null,
    _rhythm == HabitRhythm.monthly ? _monthDay.text : null,
    _start,
  );

  Object get _formNow => (
    _name.text.trim(),
    _daysNow,
    _end,
    _time,
    _hasTarget,
    _hasTarget ? _target.text : null,
    _category,
  );

  bool get _daysChanged => _daysNow != _daysAtOpen;

  /// New days cannot reach back, so they apply from today.
  DateTime get _effectiveStart =>
      _old != null && _daysChanged && _start.isBefore(_today) ? _today : _start;

  @override
  void initState() {
    super.initState();
    // Read while nothing has been touched yet.
    _daysAtOpen;
    _formAtOpen;
    for (final field in [_interval, _monthDay]) {
      field.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final field in [_name, _target, _interval, _monthDay]) {
      field.dispose();
    }
    _targetFocus.dispose();
    super.dispose();
  }

  int? _number(TextEditingController field, int min, int max) {
    final value = int.tryParse(field.text.trim());
    return value == null || value < min || value > max ? null : value;
  }

  bool get _hasDays => switch (_rhythm) {
    HabitRhythm.daily => true,
    HabitRhythm.weekdays => _days != 0,
    HabitRhythm.interval => _number(_interval, 2, _maxInterval) != null,
    HabitRhythm.monthly => _number(_monthDay, 1, 31) != null,
  };

  /// The habit as the form describes it.
  Habit _draft() {
    final time = _time;
    final base =
        _old ??
        Habit(
          id: 0,
          name: '',
          frequency: HabitFrequency.daily,
          hasProgress: false,
          isActive: true,
          createdAt: _today,
        );
    final filled = base.copyWith(
      name: _name.text.trim(),
      scheduledTime: Value(
        time == null
            ? null
            : DateTime(
                _today.year,
                _today.month,
                _today.day,
                time.hour,
                time.minute,
              ),
      ),
      hasProgress: _hasTarget,
      targetMinutes: Value(
        _hasTarget ? int.tryParse(_target.text.trim()) : null,
      ),
      categoryId: Value(_category),
      endDate: Value(_end),
      skippedDates: Value(_skippedDates()),
    );
    if (_old != null && !_daysChanged) return filled;
    return filled.copyWith(
      startDate: Value(_effectiveStart),
      frequency: _rhythm == HabitRhythm.daily
          ? HabitFrequency.daily
          : HabitFrequency.custom,
      customFrequencyType: Value(switch (_rhythm) {
        HabitRhythm.daily => null,
        HabitRhythm.weekdays => 0,
        HabitRhythm.interval => 1,
        HabitRhythm.monthly => 2,
      }),
      customDaysOfWeek: Value(_rhythm == HabitRhythm.weekdays ? _days : null),
      customInterval: Value(
        _rhythm == HabitRhythm.interval
            ? _number(_interval, 2, _maxInterval)
            : null,
      ),
      customDayOfMonth: Value(
        _rhythm == HabitRhythm.monthly ? _number(_monthDay, 1, 31) : null,
      ),
    );
  }

  /// A habit that had stopped and goes on again was not missed in between.
  String? _skippedDates() {
    var skipped = _old?.skippedDates;
    final stoppedAt = _old?.endDate;
    if (stoppedAt == null || _end != null) return skipped;
    for (var i = 0; ; i++) {
      final day = DateTime(stoppedAt.year, stoppedAt.month, stoppedAt.day + i);
      if (!day.isBefore(_today)) return skipped;
      skipped = addSkippedDate(skipped, day);
    }
  }

  Future<void> _pickTime() async {
    final picked = await pickAppTime(
      context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _pickStart() async {
    final start = _effectiveStart;
    final picked = await pickAppDate(
      context,
      initialDate: start.isBefore(_today) ? _today : start,
      firstDate: _today,
      lastDate: DateTime(_today.year + 5, 12, 31),
    );
    if (picked != null && mounted) setState(() => _start = picked);
  }

  /// One save at a time, and a failure keeps the form open with its content.
  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    if (!_hasDays) {
      showAppSnackbar(context, l10n.customDaysRequiredError);
      return;
    }
    _saving = true;
    final habit = _draft();
    try {
      final repo = ref.read(habitRepositoryProvider);
      if (_old != null) {
        await repo.updateHabit(habit);
      } else {
        await repo.createHabit(
          name: habit.name,
          frequency: habit.frequency,
          scheduledTime: habit.scheduledTime,
          hasProgress: habit.hasProgress,
          targetMinutes: habit.targetMinutes,
          customDaysOfWeek: habit.customDaysOfWeek,
          customInterval: habit.customInterval,
          customDayOfMonth: habit.customDayOfMonth,
          customFrequencyType: habit.customFrequencyType,
          categoryId: habit.categoryId,
          startDate: habit.startDate,
        );
      }
    } catch (error) {
      debugPrint('HabitFormScreen: save failed: $error');
      _saving = false;
      if (mounted) showAppSnackbar(context, l10n.saveFailed);
      return;
    }
    // Back may have closed the form while it was saving.
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).pop();
    final first = nextHabitDate(habit, _today);
    if (_old == null && first != null) {
      showAppSnackbar(context, l10n.habitSavedFrom(l10n.longDay(first)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LeaveGuard(
      isDirty: () => !_saving && _formNow != _formAtOpen,
      fields: [_name, _target],
      child: AppScaffold(
        title: _old != null ? l10n.editHabitTitle : l10n.addHabitTitle,
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(_gutter, 4, _gutter, _gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FieldLabel(l10n.fieldNameLabel),
                AppTextField(
                  controller: _name,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? l10n.habitNameRequiredError
                      : null,
                ),
                const SizedBox(height: 16),
                _FieldLabel(l10n.fieldFrequencyLabel),
                _rhythms(l10n),
                GlideItems(
                  builder: (context, children) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                  items: [
                    if (_rhythm == HabitRhythm.weekdays)
                      GlideItem(const ValueKey('days'), _weekdays(l10n)),
                    if (_rhythm == HabitRhythm.interval)
                      GlideItem(const ValueKey('interval'), _everyDays(l10n)),
                    if (_rhythm == HabitRhythm.monthly)
                      GlideItem(const ValueKey('month'), _dayOfMonth(l10n)),
                    GlideItem(const ValueKey('start'), _startField(l10n)),
                    if (_end case final end?)
                      GlideItem(const ValueKey('end'), _endRow(l10n, end)),
                    if (_info(l10n) case final info?)
                      GlideItem(const ValueKey('info'), _InfoBox(info)),
                  ],
                ),
                const SizedBox(height: 16),
                _FieldLabel(l10n.fieldCategoryOptionalLabel),
                CategoryPicker(
                  value: _category,
                  onChanged: (value) => setState(() => _category = value),
                ),
                const SizedBox(height: 16),
                _FieldLabel(l10n.fieldScheduledTimeOptionalLabel),
                _reminder(l10n),
                const SizedBox(height: 8),
                _targetCard(l10n),
                const SizedBox(height: 16),
                AppButton.primary(
                  key: habitFormSaveButtonKey,
                  label: l10n.saveButton,
                  onPressed: _save,
                  expanded: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// When the habit shows up next, once the form changes that.
  String? _info(AppLocalizations l10n) {
    if (_old != null && !_daysChanged) return null;
    if (!_hasDays) {
      return _rhythm == HabitRhythm.weekdays
          ? l10n.customDaysRequiredError
          : null;
    }
    final first = nextHabitDate(_draft(), _effectiveStart);
    if (first == null) return l10n.habitNoUpcoming;
    final day = l10n.longDay(first);
    return _old == null ? l10n.habitFirstInfo(day) : l10n.habitChangeInfo(day);
  }

  Widget _rhythms(AppLocalizations l10n) {
    Widget choice(HabitRhythm rhythm, String label) => Expanded(
      child: _Choice(
        key: habitFormRhythmKey(rhythm),
        label: label,
        selected: _rhythm == rhythm,
        oneOfMany: true,
        onTap: () => setState(() => _rhythm = rhythm),
      ),
    );
    return Column(
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            choice(HabitRhythm.daily, l10n.habitGroupDaily),
            choice(HabitRhythm.weekdays, l10n.habitGroupWeekdays),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            choice(HabitRhythm.interval, l10n.habitGroupInterval),
            choice(HabitRhythm.monthly, l10n.habitGroupMonthly),
          ],
        ),
      ],
    );
  }

  Widget _weekdays(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(l10n.habitDaysLabel),
        LayoutBuilder(
          builder: (context, box) {
            final columns =
                box.maxWidth >= 7 * 48 + 30 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 17
                ? 7
                : 4;
            return Wrap(
              spacing: 5,
              runSpacing: 6,
              children: [
                for (var weekday = 1; weekday <= 7; weekday++)
                  SizedBox(
                    width: (box.maxWidth - 5 * (columns - 1)) / columns,
                    child: _Choice(
                      key: habitFormDayKey(weekday),
                      label: l10n.weekdayShort(weekday),
                      semanticLabel: DateFormat.EEEE(l10n.localeName)
                          .format(DateTime(2024, 1, weekday)),
                      selected: _days & 1 << (weekday - 1) != 0,
                      onTap: () => setState(() => _days ^= 1 << (weekday - 1)),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _numberField({
    required Key key,
    required String label,
    required TextEditingController controller,
    required String? Function() error,
    String? helper,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label),
        AppTextField(
          key: key,
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          validator: (_) => error(),
        ),
        if (helper != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              helper,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.colors.inkMuted),
            ),
          ),
      ],
    ),
  );

  Widget _everyDays(AppLocalizations l10n) => _numberField(
    key: habitFormIntervalKey,
    label: l10n.habitEveryLabel,
    controller: _interval,
    // A field on its way out is not part of the form any more.
    error: () => _rhythm == HabitRhythm.interval && !_hasDays
        ? l10n.customIntervalInvalidError
        : null,
  );

  Widget _dayOfMonth(AppLocalizations l10n) => _numberField(
    key: habitFormMonthDayKey,
    label: l10n.habitMonthDateLabel,
    controller: _monthDay,
    error: () => _rhythm == HabitRhythm.monthly && !_hasDays
        ? l10n.customDayOfMonthInvalidError
        : null,
    helper: (_number(_monthDay, 1, 31) ?? 0) > 28
        ? l10n.customDayOfMonthHelper
        : null,
  );

  Widget _startField(AppLocalizations l10n) {
    final colors = context.colors;
    final start = _effectiveStart;
    final label = start == _today
        ? l10n.habitStartToday(l10n.dayAndMonth(start))
        : start.year == _today.year
        ? l10n.longDay(start)
        : DateFormat('d MMMM yyyy', l10n.localeName).format(start);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FieldLabel(l10n.habitStartLabel),
          TouchSurface(
            child: Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: habitFormStartKey,
                onTap: _pickStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: SwapText(
                            label,
                            maxLines: null,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: colors.inkMuted,
                          semanticLabel: l10n.pickDate,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _endRow(AppLocalizations l10n, DateTime end) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            l10n.habitStopsOn(l10n.longDay(end)),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        AppButton.ghost(
          label: l10n.habitGoOn,
          onPressed: () => setState(() => _end = null),
        ),
      ],
    ),
  );

  Widget _reminder(AppLocalizations l10n) {
    final time = _time;
    return Wrap(
      key: habitFormReminderRowKey,
      spacing: 8,
      children: [
        _ReminderPill(
          icon: Icons.access_time_rounded,
          label: time?.format(context) ?? l10n.habitPickTime,
          filled: time != null,
          onTap: _pickTime,
        ),
        if (time != null)
          _ReminderPill(
            icon: Icons.close_rounded,
            label: l10n.deleteButton,
            filled: false,
            onTap: () => setState(() => _time = null),
          ),
      ],
    );
  }

  Widget _targetCard(AppLocalizations l10n) {
    final colors = context.colors;
    return AppCard(
      key: habitFormProgressCardKey,
      padding: const EdgeInsets.all(14),
      child: GlideItems(
        builder: (context, children) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
        items: [
          GlideItem(
            const ValueKey('switch'),
            Semantics(
              container: true,
              excludeSemantics: true,
              label: l10n.hasProgressLabel,
              toggled: _hasTarget,
              enabled: true,
              onTap: () => setState(() => _hasTarget = !_hasTarget),
              child: TouchSurface(
                child: InkWell(
                  onTap: () => setState(() => _hasTarget = !_hasTarget),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.hasProgressLabel,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.ink,
                              ),
                        ),
                      ),
                      ExcludeFocus(
                        child: IgnorePointer(
                          child: AppSwitch(
                            value: _hasTarget,
                            onChanged: (value) =>
                                setState(() => _hasTarget = value),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          GlideItem(
            const ValueKey('explanation'),
            Text(
              _hasTarget ? l10n.habitFocusHint : l10n.habitCheckHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.inkMuted),
            ),
          ),
          if (_hasTarget) GlideItem(const ValueKey('target'), _targetRow(l10n)),
        ],
      ),
    );
  }

  Widget _targetRow(AppLocalizations l10n) {
    final colors = context.colors;
    final theme = Theme.of(context);
    return Column(
      key: habitFormTargetRowKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: Text(
            l10n.targetMinutesLabel,
            style: theme.textTheme.labelLarge?.copyWith(color: colors.inkMuted),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: l10n.targetMinutesLabel,
          child: TextFormField(
            controller: _target,
            focusNode: _targetFocus,
            keyboardType: TextInputType.number,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.ink,
            ),
            validator: (_) =>
                _hasTarget &&
                    (!RegExp(r'^[0-9]+$').hasMatch(_target.text.trim()) ||
                        _number(_target, 1, 1440) == null)
                ? l10n.targetMinutesInvalidError
                : null,
            decoration: InputDecoration(
              filled: true,
              fillColor: colors.canvas,
              suffixIcon: const Icon(Icons.edit_outlined, size: 18),
              errorMaxLines: 10,
              errorStyle: theme.textTheme.bodySmall?.copyWith(
                color: colors.danger,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: context.colors.inkMuted),
    ),
  );
}

class _InfoBox extends StatelessWidget {
  const _InfoBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    key: habitFormInfoKey,
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: context.colors.primaryContainer,
      borderRadius: BorderRadius.circular(14),
    ),
    child: SwapText(
      text,
      maxLines: null,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: context.colors.primary),
    ),
  );
}

/// A choice that fills with `primary` once taken.
class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.oneOfMany = false,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool oneOfMany;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: oneOfMany,
      child: TouchSurface(
        radius: 12,
        child: GlideColor(
          selected ? colors.primary : colors.surface,
          builder: (context, fill) => Material(
            color: fill,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: selected ? colors.primary : colors.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GlideColor(
                  selected ? colors.onPrimary : colors.inkMuted,
                  builder: (context, color) => Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: color),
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

/// A 32dp pill in a 48dp target.
class _ReminderPill extends StatelessWidget {
  const _ReminderPill({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = filled ? colors.primary : colors.inkMuted;
    return TouchSurface(
      radius: 999,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: GlideColor(
            filled ? colors.primaryContainer : colors.surface,
            builder: (context, fill) => Container(
              constraints: const BoxConstraints(minHeight: 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: filled ? colors.primaryContainer : colors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Icon(icon, size: 16, color: foreground),
                  Flexible(
                    child: SwapText(
                      label,
                      maxLines: null,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
