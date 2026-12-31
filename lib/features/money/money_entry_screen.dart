import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_format.dart';
import '../../core/utils/money_labels.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/leave_guard.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/pill_segmented.dart';
import '../../data/database/database.dart';
import '../../data/models/money.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/money_providers.dart';
import '../../providers/repository_providers.dart';
import 'money_category_grid.dart';
import 'money_category_sheets.dart';
import 'money_keypad.dart';

const Key moneyAmountKey = ValueKey('money-amount');
const Key moneyDateButtonKey = ValueKey('money-date');
const Key moneyNoteFieldKey = ValueKey('money-note');
const Key moneyDeleteButtonKey = ValueKey('money-delete');

/// What happened on the entry screen. [before] is null for a new entry.
typedef _MoneyResult = ({MoneyEntry? before, MoneyEntry? after});

/// The entry screen currently open, if any.
_MoneyEntryRoute? _openRoute;

/// Opens the entry screen, then reports the result with an undo. An entry
/// screen that is still open is closed first: a widget tap can arrive while
/// one is waiting in the background.
Future<void> openMoneyEntry(
  BuildContext context,
  WidgetRef ref, {
  MoneyEntry? entry,
  String? categoryKey,
}) async {
  final repo = ref.read(moneyRepositoryProvider);
  final navigator = Navigator.of(context);
  final previous = _openRoute;
  if (previous != null && previous.isActive) {
    // Its own sheets may sit on top of it.
    navigator
      ..popUntil((route) => route == previous)
      ..pop();
  }
  final route = _openRoute = _MoneyEntryRoute(
    builder: (_) => MoneyEntryScreen(entry: entry, categoryKey: categoryKey),
  );
  final result = await navigator.push<_MoneyResult>(route);
  if (result == null || !context.mounted) return;

  final l10n = AppLocalizations.of(context)!;
  final before = result.before;
  final after = result.after;
  if (after != null) {
    final at = after.occurredAt;
    ref.read(moneyMonthProvider.notifier).state = DateTime(at.year, at.month);
    ref.read(moneyFreshEntryProvider.notifier).state = after.id;
  }

  final String message;
  if (after == null) {
    message = l10n.moneyDeleted;
  } else if (before != null) {
    message = l10n.moneyUpdated;
  } else {
    final category = resolveMoneyCategory(
      after.category,
      isIncome: after.isIncome,
      custom: ref.read(moneyCustomCategoriesProvider).valueOrNull ?? const [],
    );
    message = l10n.moneySaved(
      moneyCategoryName(l10n, category),
      formatMoney(after.amount, l10n.localeName),
    );
  }
  showAppSnackbar(
    context,
    message,
    actionLabel: l10n.moneyUndo,
    onAction: () async {
      try {
        before == null
            ? await repo.deleteEntry(after!.id)
            : await repo.restoreEntry(before);
      } catch (error) {
        debugPrint('money undo failed: $error');
        if (context.mounted) showAppSnackbar(context, l10n.saveFailed);
      }
    },
  );
}

/// Swallows taps until the closing screen is gone. Without this, the second tap
/// of a double tap on Save lands on the add button underneath and opens a new
/// entry.
class _MoneyEntryRoute extends AppPageRoute<_MoneyResult> {
  _MoneyEntryRoute({required super.builder});

  @override
  Iterable<OverlayEntry> createOverlayEntries() => [
    OverlayEntry(builder: (_) => const AbsorbPointer(child: SizedBox.expand())),
    ...super.createOverlayEntries(),
  ];
}

/// One screen to record or edit an entry: kind, category, amount, date, note.
class MoneyEntryScreen extends ConsumerStatefulWidget {
  const MoneyEntryScreen({super.key, this.entry, this.categoryKey});

  final MoneyEntry? entry;

  /// Category to start with, from the quick-add widget.
  final String? categoryKey;

  @override
  ConsumerState<MoneyEntryScreen> createState() => _MoneyEntryScreenState();
}

class _MoneyEntryScreenState extends ConsumerState<MoneyEntryScreen> {
  late MoneyKind _kind;
  late String? _category;
  late int _amount;
  bool _overLimit = false;
  late DateTime _day;
  late final TextEditingController _note;

  /// Keeps the note field alive when the layout switches as the keyboard opens.
  final _padKey = GlobalKey();

  /// The day it started with. Midnight may pass while the form is open.
  late final DateTime _firstDay = _day;

  bool get _isDirty {
    if (_busy) return false;
    final entry = widget.entry;
    return _amount != (entry?.amount ?? 0) ||
        _note.text.trim() != (entry?.note ?? '') ||
        _day != _firstDay ||
        // Picking a category alone is a single tap, not something to lose.
        (entry != null && _category != entry.category);
  }

  /// True from the first save or delete until it fails. It stays true after a
  /// success, so a second tap during the exit transition does nothing.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _kind = entry?.isIncome ?? false ? MoneyKind.income : MoneyKind.expense;
    _category = entry?.category ?? widget.categoryKey;
    _amount = entry?.amount ?? 0;
    _day = DateUtils.dateOnly(
      entry?.occurredAt ?? ref.read(currentDateProvider),
    );
    _firstDay;
    _note = TextEditingController(text: entry?.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// Built-ins, the user's own, then the deleted one this entry was saved with.
  List<MoneyCategoryInfo> get _choices {
    final custom =
        ref.watch(moneyCustomCategoriesProvider).valueOrNull ?? const [];
    return [
      for (final c in kBuiltInMoneyCategories)
        if (c.kind == _kind) c,
      for (final c in custom)
        if (c.kind == _kind &&
            (!c.isArchived || c.key == widget.entry?.category))
          c,
    ];
  }

  void _press(MoneyPadKey key) {
    final next = key.applyTo(_amount);
    if (next > kMoneyMaxAmount) {
      if (!_overLimit) setState(() => _overLimit = true);
      return;
    }
    if (next == _amount) return;
    setState(() {
      _overLimit = false;
      _amount = next;
    });
  }

  Future<void> _run(Future<_MoneyResult> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await action();
      // Back may have been pressed while the write was running.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop(result);
      }
    } catch (error) {
      debugPrint('money entry write failed: $error');
      if (!mounted) return;
      setState(() => _busy = false);
      showAppSnackbar(context, AppLocalizations.of(context)!.saveFailed);
    }
  }

  void _save(MoneyCategoryInfo category) {
    final repo = ref.read(moneyRepositoryProvider);
    final entry = widget.entry;
    _run(() async {
      final saved = entry == null
          ? await repo.addEntry(
              category: category,
              amount: _amount,
              day: _day,
              note: _note.text,
            )
          : await repo.updateEntry(
              entry,
              category: category,
              amount: _amount,
              day: _day,
              note: _note.text,
            );
      return (before: entry, after: saved);
    });
  }

  void _delete(MoneyEntry entry) {
    final repo = ref.read(moneyRepositoryProvider);
    _run(() async {
      await repo.deleteEntry(entry.id);
      return (before: entry, after: null);
    });
  }

  Future<void> _pickDay() async {
    FocusScope.of(context).unfocus();
    final today = ref.read(currentDateProvider);
    final day = await showAppSheet<DateTime>(
      context,
      child: _DaySheet(selected: _day, today: today),
    );
    if (day != null && mounted) setState(() => _day = day);
  }

  Future<void> _manageCategories() async {
    FocusScope.of(context).unfocus();
    final change = await showMoneyCategorySheets(context, ref, _kind);
    if (change == null || !mounted) return;
    setState(() {
      if (change.deleted) {
        if (_category == change.key) _category = null;
      } else {
        _category = change.key;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entry = widget.entry;
    // Read above the Scaffold, which hides the inset from its body.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    final choices = _choices;
    final selected = choices.where((c) => c.key == _category).firstOrNull;
    final missing = selected == null
        ? l10n.moneyPickCategory
        : _amount == 0
        ? l10n.moneyFillAmount
        : null;
    final onSave = missing != null || selected == null || _busy
        ? null
        : () => _save(selected);

    final kinds = Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: PillSegmented<MoneyKind>(
        segments: [
          (MoneyKind.expense, l10n.moneyExpense),
          (MoneyKind.income, l10n.moneyIncome),
        ],
        value: _kind,
        onChanged: (kind) {
          if (kind == _kind) return;
          setState(() {
            _kind = kind;
            _category = null;
          });
        },
      ),
    );
    final grid = MoneyCategoryGrid(
      categories: choices,
      selected: selected?.key,
      onSelected: (category) => setState(() => _category = category.key),
      onAdd: _manageCategories,
    );
    final pad = KeyedSubtree(
      key: _padKey,
      child: _buildPad(
        l10n,
        keyboardOpen: keyboardOpen,
        missing: missing,
        onSave: onSave,
      ),
    );

    return LeaveGuard(
      isDirty: () => _isDirty,
      fields: [_note],
      child: AppScaffold(
        title: entry == null ? l10n.moneyEntryTitle : l10n.moneyEntryEditTitle,
        actions: [
          if (entry != null)
            AppButton.ghostDanger(
              key: moneyDeleteButtonKey,
              onPressed: _busy ? null : () => _delete(entry),
              label: l10n.moneyDelete,
            ),
        ],
        body: LayoutBuilder(
          builder: (context, box) {
            // The pad stays put while the categories scroll. When the screen is
            // too short for both, everything scrolls together instead.
            final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
            final padHeight = (keyboardOpen ? 245 : 425) + 140 * (scale - 1);
            final paddedGrid = Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: grid,
            );
            if (box.maxHeight >= 56 + 96 + padHeight) {
              return Column(
                children: [
                  kinds,
                  Expanded(
                    child: _FadingBottom(
                      child: SingleChildScrollView(child: paddedGrid),
                    ),
                  ),
                  pad,
                ],
              );
            }
            return SingleChildScrollView(
              child: Column(
                children: [
                  kinds,
                  if (context.reduceMotion)
                    paddedGrid
                  else
                    AnimatedSize(
                      duration: AppMotion.base,
                      curve: AppMotion.easeStandard,
                      alignment: Alignment.topCenter,
                      child: paddedGrid,
                    ),
                  pad,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPad(
    AppLocalizations l10n, {
    required bool keyboardOpen,
    required String? missing,
    required VoidCallback? onSave,
  }) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final today = ref.watch(currentDateProvider);
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final dayButton = TouchSurface(
      child: Material(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(14), // rounded.md
        child: InkWell(
          key: moneyDateButtonKey,
          borderRadius: BorderRadius.circular(14),
          onTap: _pickDay,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  moneyRelativeDay(l10n, _day, today) ??
                      DateFormat(
                        _day.year == today.year ? 'd MMM' : 'd MMM yyyy',
                        l10n.localeName,
                      ).format(_day),
                  semanticsLabel:
                      '${l10n.moneyDateTitle}: '
                      '${DateFormat('d MMMM yyyy', l10n.localeName).format(_day)}',
                  style: textTheme.labelLarge,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final noteField = Semantics(
      label: l10n.moneyNoteHint,
      child: AppTextField(
        key: moneyNoteFieldKey,
        controller: _note,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          LengthLimitingTextInputFormatter(kMoneyNoteMaxLength),
        ],
      ),
    );

    const topCorners = BorderRadius.vertical(top: Radius.circular(24));
    return Container(
      width: double.infinity,
      // A hairline along the top edge only; a one-sided Border cannot follow
      // rounded corners.
      decoration: BoxDecoration(color: colors.border, borderRadius: topCorners),
      padding: const EdgeInsets.only(top: 1),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: topCorners,
        ),
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    formatMoney(_amount, l10n.localeName),
                    key: moneyAmountKey,
                    style: textTheme.bodyLarge?.money.copyWith(
                      fontSize: 32,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: _amount == 0 ? colors.inkMuted : colors.ink,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Flex(
              direction: scale > 1.4 ? Axis.vertical : Axis.horizontal,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: scale > 1.4
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              children: [
                dayButton,
                const SizedBox.square(dimension: 8),
                Flexible(
                  fit: scale > 1.4 ? FlexFit.loose : FlexFit.tight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          l10n.moneyNoteHint,
                          style: textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(height: 4),
                      noteField,
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: 22 * scale),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final hint in [
                      ?missing,
                      if (_overLimit || _amount == kMoneyMaxAmount)
                        l10n.moneyAmountMaximum(
                          formatMoney(kMoneyMaxAmount, l10n.localeName),
                        ),
                    ])
                      Text(
                        hint,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (keyboardOpen)
              AppButton.primary(
                key: moneySaveKey,
                label: l10n.moneySave,
                expanded: true,
                onPressed: onSave,
              )
            else
              MoneyKeypad(
                onKey: _press,
                saveLabel: l10n.moneySave,
                onSave: onSave,
              ),
          ],
        ),
      ),
    );
  }
}

/// Fades the last 20dp, hinting that more categories sit below.
class _FadingBottom extends StatelessWidget {
  const _FadingBottom({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Colors.black, Colors.transparent],
        stops: [math.max(0, 1 - 20 / rect.height), 1],
      ).createShader(rect),
      child: child,
    );
  }
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({required this.selected, required this.today});

  final DateTime selected;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final isOther = selected != today && selected != yesterday;

    Widget? check(bool on) =>
        on ? Icon(Icons.check_rounded, color: colors.primary) : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.moneyDateTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final day in [today, yesterday])
              ListRow(
                showDivider: false,
                title: moneyRelativeDay(l10n, day, today)!,
                trailing: check(day == selected),
                onTap: () => Navigator.of(context).pop(day),
              ),
            ListRow(
              showDivider: false,
              title: l10n.moneyDateOther,
              subtitle: isOther
                  ? DateFormat('d MMMM yyyy', l10n.localeName).format(selected)
                  : null,
              trailing:
                  check(isOther) ??
                  Icon(Icons.chevron_right_rounded, color: colors.inkMuted),
              onTap: () async {
                final picked = await pickAppDate(
                  context,
                  initialDate: selected,
                  firstDate: DateTime(2000),
                  lastDate: today,
                );
                if (picked != null && context.mounted) {
                  Navigator.of(context).pop(picked);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
