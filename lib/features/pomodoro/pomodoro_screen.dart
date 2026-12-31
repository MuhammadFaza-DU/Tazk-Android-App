import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/glide_color.dart';
import '../../core/motion/glide_items.dart';
import '../../core/motion/swap_text.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/habit_due.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/list_row.dart';
import '../../data/database/database.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/habit_providers.dart';
import '../../providers/repository_providers.dart';
import '../../providers/settings_providers.dart';
import 'pomodoro_controller.dart';

/// Dimensi board `design-export/05 Pomodoro (dari CTA Home).png`.
///
/// Ekspor 780×1320 px = frame 390×660 dp (2×), jadi setiap angka di sini adalah
/// hasil ukur piksel dibagi dua.
class _Board {
  _Board._();

  /// Jarak antar blok: 35 px @2x ≈ 18 dp.
  static const double sectionGap = 18;

  /// Kontrol mode: track 700×82 px = 350×41 dp, radius pill, padding 4 dp.
  static const double modeHeight = 41;
  static const double modePadding = 4;

  /// Tap target Android (`DESIGN.md` Layout) — track 41 dp dibungkus area ini.
  static const double modeTapTarget = 48;

  /// Kartu habit: 702×114 px ≈ 351×57 dp.
  static const double habitCardHeight = 57;

  /// Tile ikon di kartu habit: 60×64 px ≈ 30×32 dp, radius 10.
  static const double habitIconSize = 32;
  static const double habitIconRadius = 10;

  /// Cakram timer: 522 px = 261 dp.
  static const double timerDiameter = 261;

  /// Cincin honey: diameter luar 436 px = 218 dp (inset 21,5 dp), tebal 16 px
  /// = 8 dp.
  static const double ringInset = 21.5;
  static const double ringStroke = 8;

  /// Timer "24:18" = 196×64 px ≈ 98×32 dp → Fredoka 600 44 dp.
  static const double timerFontSize = 44;

  /// Chip durasi: 138×104 px = 69×52 dp, jarak antar chip 15 px ≈ 8 dp.
  static const double chipWidth = 69;
  static const double chipHeight = 52;
  static const double chipGap = 8;

  /// Chip angka: 28×23 px ≈ 14×11,5 dp → Fredoka 18 dp (headline).
  static const double chipNumberFontSize = 18;

  /// Tombol hentikan persegi: 114×102 px ≈ 57×48 dp.
  static const double stopButtonWidth = 57;
  static const double stopButtonHeight = 48;

  /// Jarak tombol aksi utama ke tombol hentikan: 20 px = 10 dp.
  static const double actionGap = 10;

  /// Radius kartu/chip/tombol = `rounded.md`.
  static const double radiusMd = 14;
}

class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key, this.habit});

  /// Chosen from the start, when it still has minutes to go today.
  final Habit? habit;

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  late final PomodoroController _controller = ref.read(
    pomodoroControllerProvider,
  );

  @override
  void initState() {
    super.initState();
    _controller.isScreenOpen = true;
    ref.listenManual(
      pomodoroControllerProvider.select((c) => c.completionSerial),
      (_, _) => _onFinished(),
    );
    unawaited(_chooseHabit());
  }

  Future<void> _chooseHabit() async {
    try {
      await ref.read(activeHabitsProvider.future);
      await ref.read(habitRecordsProvider.future);
    } catch (_) {
      return; // The picker itself says that the habits cannot be read.
    }
    if (!mounted) return;
    final available = _availableHabits(ref.read);
    _controller.clearSelectedHabitIfUnavailable(available);
    for (final habit in available) {
      if (habit.id == widget.habit?.id) {
        _controller.setHabitMode(true);
        _controller.selectHabit(habit, progress: _minutesToday(habit));
      }
    }
  }

  @override
  void dispose() {
    _controller.isScreenOpen = false;
    super.dispose();
  }

  HabitDay? _today(Habit habit) => ref
      .read(habitRecordsProvider)
      .valueOrNull?[habit.id]?[ref.read(currentDateProvider)];

  int _minutesToday(Habit habit) => _today(habit)?.minutes ?? 0;

  List<Habit> _availableHabits(T Function<T>(ProviderListenable<T>) read) {
    final today = read(currentDateProvider);
    return availablePomodoroHabits(
      habits: read(activeHabitsProvider).valueOrNull ?? const <Habit>[],
      isDueToday: (habit) => isHabitDueOnDate(habit, today),
      isCompletedToday: (id) =>
          read(habitRecordsProvider).valueOrNull?[id]?[today]?.done ?? false,
    );
  }

  Future<void> _onFinished() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    unawaited(SystemSound.play(SystemSoundType.alert));
    final finished = _controller.lastFinished;
    if (finished == null) return showAppSnackbar(context, l10n.saveFailed);
    final xp = _controller.lastHabitXp;
    final again = await showAppDialog<bool>(
      context,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.sessionCompleteTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Text(focusMessage(l10n, finished)),
            if (xp > 0) Text('+$xp XP'),
            AppButton.ghost(
              label: l10n.focusRest,
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            ),
            AppButton.primary(
              label: _controller.isHabitMode
                  ? l10n.focusNextFree
                  : l10n.focusNext,
              onPressed: () =>
                  Navigator.of(context, rootNavigator: true).pop(true),
            ),
          ],
        ),
      ),
    );
    if (again == true && mounted && _controller.isEditable) {
      _controller.setHabitMode(false);
      await _controller.start();
    }
  }

  void _stop() {
    final takeBack = _controller.stop();
    if (takeBack == null) return;
    final l10n = AppLocalizations.of(context)!;
    showAppSnackbar(
      context,
      l10n.focusStopped,
      actionLabel: l10n.moneyUndo,
      onAction: takeBack,
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _habitSubtitle(AppLocalizations l10n, Habit habit, int progress) {
    return l10n.habitProgressLabel(progress, habit.targetMinutes ?? 0);
  }

  /// Pemilih habit lewat sheet (pola yang sama dengan pemilih avatar di Profil).
  Future<void> _pickHabit(List<Habit> habits, Habit? current) async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = context.colors;

    final picked = await showAppSheet<Habit>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.selectHabitLabel,
              style: theme.textTheme.headlineSmall?.copyWith(color: colors.ink),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final habit in habits)
                  ListRow(
                    key: Key('pomodoro_habit_option_${habit.id}'),
                    title: habit.name,
                    subtitle: _habitSubtitle(l10n, habit, _minutesToday(habit)),
                    trailing: habit.id == current?.id
                        ? Icon(Icons.check_rounded, color: colors.primary)
                        : null,
                    onTap: () => Navigator.of(context).pop(habit),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );

    if (picked == null || !mounted) return;
    _controller.selectHabit(picked, progress: _minutesToday(picked));
  }

  /// Buka sheet "ketuk angka → ubah durasi" untuk mode bebas.
  Future<void> _openDurationEditor() async {
    final l10n = AppLocalizations.of(context)!;
    final minutes = await _showDurationEditor(
      title: l10n.customDurationTitle,
      helperText: l10n.customDurationHint,
      initialValue: _controller.durationMinutes,
    );
    if (minutes == null || !mounted) return;
    _controller.setDurationMinutes(minutes);
  }

  /// Buka sheet "tekan lama chip → ubah nilai chip" dan terapkan hasilnya.
  Future<void> _editPreset(List<int> presets, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(settingsRepositoryProvider);
    final minutes = await _showDurationEditor(
      title: l10n.presetEditTitle,
      helperText: l10n.customDurationHint,
      initialValue: presets[index],
    );
    if (minutes == null || minutes == presets[index]) return;
    try {
      await repo.updateFocusPresets([...presets]..[index] = minutes);
    } catch (error) {
      debugPrint('PomodoroScreen: saving a preset failed: $error');
      if (mounted) showAppSnackbar(context, l10n.saveFailed);
      return;
    }
    // The one that was chosen stays chosen.
    if (_controller.durationMinutes == presets[index]) {
      _controller.setDurationMinutes(minutes);
    }
  }

  Future<void> _openPresetPicker(List<int> presets) async {
    if (!_controller.isEditable) return;
    final l10n = AppLocalizations.of(context)!;
    final picked = await showAppSheet<int>(
      context,
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.focusEditPresets,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          for (var index = 0; index < presets.length; index++)
            ListRow(
              key: Key('pomodoro_edit_preset_option_$index'),
              title: l10n.habitMinutes(presets[index]),
              onTap: () => Navigator.of(context).pop(index),
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
    if (picked != null && mounted && _controller.isEditable) {
      await _editPreset(presets, picked);
    }
  }

  /// Sheet editor angka (1..180) yang mengembalikan nilai terkonfirmasi, atau
  /// `null` bila dibatalkan.
  Future<int?> _showDurationEditor({
    required String title,
    required String helperText,
    required int initialValue,
  }) {
    return showAppSheet<int>(
      context,
      child: _DurationEditorSheet(
        title: title,
        helperText: helperText,
        initialValue: initialValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(pomodoroControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final habits = _availableHabits(ref.watch);
    final presets = focusPresetsOf(ref.watch(appSettingsProvider).valueOrNull);
    final isEditable = controller.isEditable;
    final selected = controller.selectedHabit;

    GlideItem block(String key, Widget child) => GlideItem(
      ValueKey(key),
      Padding(
        padding: const EdgeInsets.only(top: _Board.sectionGap),
        child: child,
      ),
    );

    return AppScaffold(
      title: l10n.pomodoroScreenTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppScaffold.gutter,
          12,
          AppScaffold.gutter,
          20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ModeSelector(
              isHabitMode: controller.isHabitMode,
              onChanged: isEditable ? controller.setHabitMode : null,
            ),
            if (isEditable)
              Text(
                controller.isHabitMode
                    ? l10n.focusLinkHint
                    : l10n.focusFreeHint,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            GlideItems(
              builder: (context, children) => Column(children: children),
              items: [
                if (controller.isHabitMode)
                  block(
                    'habit',
                    _HabitCard(
                      habit: selected,
                      placeholder: l10n.selectHabitLabel,
                      subtitle: selected != null
                          ? _habitSubtitle(
                              l10n,
                              selected,
                              _minutesToday(selected),
                            )
                          : habits.isEmpty
                          ? l10n.focusNoHabits
                          : null,
                      enabled: isEditable,
                      hasOptions: habits.isNotEmpty,
                      onTap: () => _pickHabit(habits, selected),
                    ),
                  ),
                block(
                  'timer',
                  _FocusTimer(
                    controller: controller,
                    format: _formatDuration,
                    onTap: isEditable ? _openDurationEditor : null,
                  ),
                ),
                block(
                  'presets',
                  _DurationPresets(
                    presets: presets,
                    selectedMinutes: controller.durationMinutes,
                    enabled: isEditable,
                    onSelected: controller.setDurationMinutes,
                    onEdit: (index) => _editPreset(presets, index),
                  ),
                ),
                if (isEditable)
                  GlideItem(
                    const ValueKey('hint'),
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            l10n.presetEditHint,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: context.colors.inkMuted),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppButton.ghost(
                          label: l10n.focusEditPresets,
                          onPressed: () => _openPresetPicker(presets),
                        ),
                      ],
                    ),
                  ),
                if (!isEditable)
                  GlideItem(
                    const ValueKey('stop-hint'),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        selected == null
                            ? l10n.focusStopHint
                            : l10n.focusStopHabitHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: context.colors.inkMuted),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: _Board.sectionGap),
            _buildActions(controller, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(PomodoroController controller, AppLocalizations l10n) {
    final (label, icon, action) = switch (controller.status) {
      PomodoroSessionStatus.idle => (
        l10n.startButton,
        Icons.play_arrow_rounded,
        controller.canStart ? controller.start : null,
      ),
      PomodoroSessionStatus.running => (
        l10n.pauseButton,
        Icons.pause_rounded,
        controller.pause,
      ),
      PomodoroSessionStatus.paused => (
        l10n.resumeButton,
        Icons.play_arrow_rounded,
        controller.resume,
      ),
    };
    return Row(
      children: [
        Expanded(
          child: AppButton.primary(
            key: const Key('pomodoro_primary_action'),
            label: label,
            icon: icon,
            onPressed: action,
            expanded: true,
          ),
        ),
        // Makes room for itself while there is something to stop.
        TweenAnimationBuilder<double>(
          tween: Tween(end: controller.isEditable ? 0 : 1),
          duration: context.motion(AppMotion.base),
          curve: AppMotion.easeStandard,
          builder: (context, v, child) => v == 0
              ? const SizedBox.shrink()
              : IgnorePointer(
                  ignoring: controller.isEditable,
                  child: ClipRect(
                    clipBehavior: v == 1 ? Clip.none : Clip.hardEdge,
                    child: Align(
                      alignment: Alignment.centerRight,
                      widthFactor: v,
                      child: Opacity(opacity: v, child: child),
                    ),
                  ),
                ),
          child: Padding(
            padding: const EdgeInsets.only(left: _Board.actionGap),
            child: _StopButton(onPressed: _stop),
          ),
        ),
      ],
    );
  }
}

/// Fades back what cannot be changed during a session.
class _Dimmed extends StatelessWidget {
  const _Dimmed({required this.dimmed, required this.child});

  final bool dimmed;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: dimmed ? .45 : 1,
    duration: context.motion(AppMotion.quick),
    curve: AppMotion.easeStandard,
    child: child,
  );
}

/// Pemilih mode seperti board: track `surface-alt` radius pill, segmen aktif
/// `surface` (bukan `primary`), label aktif `ink` w600, label pasif `inkMuted`
/// w400. Visual 41 dp tapi area sentuh tiap segmen 48 dp.
class _ModeSelector extends StatelessWidget {
  const _ModeSelector({required this.isHabitMode, required this.onChanged});

  final bool isHabitMode;

  /// `null` = sesi sedang berjalan → kontrol tidak bisa diubah.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final enabled = onChanged != null;

    Widget label(String text, {required bool selected}) => FittedBox(
      fit: BoxFit.scaleDown,
      child: GlideColor(
        selected ? colors.ink : colors.inkMuted,
        builder: (context, color) => Text(
          text,
          style: theme.textTheme.labelLarge?.copyWith(
            color: color,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );

    Widget segment({
      required Key key,
      required String text,
      required bool selected,
      required VoidCallback? onTap,
    }) {
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          enabled: enabled,
          child: TouchSurface(
            press: onTap != null,
            radius: 999,
            child: InkWell(
              key: key,
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Center(child: label(text, selected: selected)),
              ),
            ),
          ),
        ),
      );
    }

    final l10n = AppLocalizations.of(context)!;

    return _Dimmed(
      dimmed: !enabled,
      child: SizedBox(
        height: _Board.modeTapTarget,
        child: Stack(
          children: [
            Positioned.fill(
              top: (_Board.modeTapTarget - _Board.modeHeight) / 2,
              bottom: (_Board.modeTapTarget - _Board.modeHeight) / 2,
              child: DecoratedBox(
                key: const Key('pomodoro_mode_selector'),
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: BorderRadius.circular(999), // rounded.pill
                ),
              ),
            ),
            Positioned.fill(
              top:
                  (_Board.modeTapTarget - _Board.modeHeight) / 2 +
                  _Board.modePadding,
              bottom:
                  (_Board.modeTapTarget - _Board.modeHeight) / 2 +
                  _Board.modePadding,
              left: _Board.modePadding,
              right: _Board.modePadding,
              child: AnimatedAlign(
                alignment: isHabitMode
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                duration: context.motion(AppMotion.base),
                curve: AppMotion.easeStandard,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 1,
                  child: DecoratedBox(
                    key: const Key('pomodoro_mode_pill'),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Row(
                children: [
                  segment(
                    key: const Key('pomodoro_mode_habit'),
                    text: l10n.modeHabitLinked,
                    selected: isHabitMode,
                    onTap: onChanged == null ? null : () => onChanged!(true),
                  ),
                  segment(
                    key: const Key('pomodoro_mode_free'),
                    text: l10n.modeFreeStanding,
                    selected: !isHabitMode,
                    onTap: onChanged == null ? null : () => onChanged!(false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu pemilih habit: `surface` + border 1 px, radius `md`, tile ikon
/// `primary-container` 32 dp, judul habit + progress menit, chevron kanan.
class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.placeholder,
    required this.subtitle,
    required this.enabled,
    required this.hasOptions,
    required this.onTap,
  });

  final Habit? habit;
  final String placeholder;
  final String? subtitle;
  final bool enabled;
  final bool hasOptions;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final canTap = enabled && hasOptions;
    final habit = this.habit;

    return _Dimmed(
      dimmed: !enabled,
      child: TouchSurface(
        press: canTap,
        child: Material(
          key: const Key('pomodoro_habit_card'),
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_Board.radiusMd),
            side: BorderSide(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: canTap ? onTap : null,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: _Board.habitCardHeight,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              child: Row(
                children: [
                  Container(
                    key: const Key('pomodoro_habit_icon'),
                    width: _Board.habitIconSize,
                    height: _Board.habitIconSize,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        _Board.habitIconRadius,
                      ),
                    ),
                    // Habit menyimpan frekuensi, bukan ikon, jadi tile memakai
                    // glyph habit yang sama dengan Habit Detail (bukan buku
                    // seperti contoh di board).
                    child: Icon(
                      Icons.repeat_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SwapText(
                          habit?.name ?? placeholder,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: habit == null ? colors.inkMuted : colors.ink,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          SwapText(
                            subtitle!,
                            maxLines: 2,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (hasOptions)
                    Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: colors.inkMuted,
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

/// Cakram timer `surface` + cincin progress `honey` 8 dp + digit tabular.
///
/// Label waktu tetap memakai `ValueListenableBuilder` atas
/// `controller.remainingNotifier` supaya tick per detik hanya membangun ulang
/// sub-tree ini, bukan seluruh layar.
class _FocusTimer extends StatelessWidget {
  const _FocusTimer({
    required this.controller,
    required this.format,
    required this.onTap,
  });

  final PomodoroController controller;
  final String Function(Duration) format;

  /// `null` saat sesi berjalan/jeda → angka tidak bisa diketuk.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isIdle = controller.status == PomodoroSessionStatus.idle;

    final statusCaption = switch (controller.status) {
      PomodoroSessionStatus.idle => l10n.pomodoroStatusIdle,
      PomodoroSessionStatus.running => l10n.pomodoroStatusRunning,
      PomodoroSessionStatus.paused => l10n.pomodoroStatusPaused,
    };

    final timerStyle = theme.textTheme.displayLarge?.copyWith(
      fontFamily: AppTypography.titleFont,
      fontSize: _Board.timerFontSize,
      fontWeight: FontWeight.w600,
      height: 1.1,
      color: colors.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(_Board.timerDiameter, constraints.maxWidth);
        final ringSize = diameter - _Board.ringInset * 2;

        return Center(
          child: Container(
            key: const Key('pomodoro_timer'),
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.border),
            ),
            child: Center(
              child: SizedBox(
                width: ringSize,
                height: ringSize,
                child: ValueListenableBuilder<Duration>(
                  valueListenable: controller.remainingNotifier,
                  builder: (context, remaining, _) {
                    final shown = isIdle
                        ? controller.sessionDuration
                        : remaining;
                    final total = controller.sessionDuration.inMilliseconds;
                    final progress = total <= 0
                        ? 0.0
                        : (shown.inMilliseconds / total).clamp(0.0, 1.0);

                    Widget digits = _TabularTimeText(
                      key: const Key('pomodoro_timer_text'),
                      text: format(shown),
                      // The second it stops running is a change to show.
                      animate:
                          controller.status != PomodoroSessionStatus.running,
                      style: timerStyle!,
                    );

                    digits = Semantics(
                      container: true,
                      button: onTap != null,
                      enabled: onTap != null,
                      // Once a session starts the duration is locked. Keep
                      // the live clock announced without suggesting that it
                      // can still be edited.
                      label: isIdle ? l10n.pomodoroDurationHint : statusCaption,
                      child: digits,
                    );

                    if (onTap != null) {
                      digits = Tooltip(
                        message: l10n.pomodoroDurationHint,
                        child: TouchSurface(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onTap,
                            child: digits,
                          ),
                        ),
                      );
                    }

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: _Ring(
                            progress: progress,
                            running:
                                controller.status ==
                                PomodoroSessionStatus.running,
                            paused:
                                controller.status ==
                                PomodoroSessionStatus.paused,
                            minutes: controller.durationMinutes,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(fit: BoxFit.scaleDown, child: digits),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SwapText(
                                      statusCaption,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: colors.inkMuted),
                                    ),
                                    if (isIdle) ...[
                                      const SizedBox(width: 3),
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 14,
                                        color: colors.inkMuted,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// `mm:ss` dengan lebar digit tetap.
///
/// `Fredoka` tidak punya fitur `tnum`, jadi lebar digit 1 (0,396 em) dan 2
/// (0,608 em) berbeda dan label akan bergeser tiap detik. Setiap digit diberi
/// slot selebar digit terlebar supaya angka tidak melompat; bentuk glyph, warna,
/// dan ukuran tetap sama dengan board.
class _TabularTimeText extends StatelessWidget {
  const _TabularTimeText({
    super.key,
    required this.text,
    required this.style,
    required this.animate,
  });

  final String text;
  final TextStyle style;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final digitWidth = _widestDigit(scaler);
    final colonWidth = _measure(':', scaler);

    return Semantics(
      container: true,
      label: text,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, char) in text.split('').indexed)
              SizedBox(
                // Counted from the back, so minutes keep their place when a
                // third digit joins them.
                key: ValueKey(text.length - i),
                width: _isDigit(char) ? digitWidth : colonWidth,
                child: SwapText(
                  char,
                  animate: animate,
                  style: style,
                  textAlign: TextAlign.center,
                  softWrap: false,
                ),
              ),
          ],
        ),
      ),
    );
  }

  double _widestDigit(TextScaler scaler) {
    var widest = 0.0;
    for (var digit = 0; digit <= 9; digit++) {
      widest = math.max(widest, _measure('$digit', scaler));
    }
    return widest;
  }

  double _measure(String value, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  static bool _isDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 0x30 && code <= 0x39;
  }
}

class _Ring extends StatelessWidget {
  const _Ring({
    required this.progress,
    required this.running,
    required this.paused,
    required this.minutes,
  });

  final double progress;
  final bool running;
  final bool paused;
  final int minutes;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: progress),
    // A long session moves less than a dot a second. Only a short one needs
    // the steps in between, and drawing them all would cost battery.
    duration: context.motion(
      !running
          ? AppMotion.fill
          : minutes <= 10
          ? const Duration(seconds: 1)
          : Duration.zero,
    ),
    curve: running ? Curves.linear : AppMotion.easeStandard,
    builder: (context, value, _) => RepaintBoundary(
      child: CustomPaint(
        key: const Key('pomodoro_timer_ring'),
        painter: PomodoroRingPainter(
          progress: value,
          color: context.colors.honey,
          strokeWidth: paused ? _Board.ringStroke - 2 : _Board.ringStroke,
        ),
      ),
    ),
  );
}

/// Cincin progress board: busur `honey` tebal 8 dp mulai dari puncak, tanpa
/// track di belakangnya (board hanya menggambar cincin).
///
/// Publik supaya bisa diuji (`pomodoro_screen_board_test`).
class PomodoroRingPainter extends CustomPainter {
  const PomodoroRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(PomodoroRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Empat chip durasi preset, ditengahkan: 69×52 dp, radius `md`, terpilih
/// `primary`/`onPrimary`, sisanya `surface` + border `border`.
class _DurationPresets extends StatelessWidget {
  const _DurationPresets({
    required this.presets,
    required this.selectedMinutes,
    required this.enabled,
    required this.onSelected,
    required this.onEdit,
  });

  final List<int> presets;
  final int selectedMinutes;
  final bool enabled;
  final ValueChanged<int> onSelected;

  /// Dipanggil dengan indeks chip saat ditekan lama (untuk mengubah nilainya).
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    return _Dimmed(
      dimmed: !enabled,
      child: LayoutBuilder(
        builder: (context, box) {
          final count = presets.length;
          final room = (box.maxWidth - _Board.chipGap * (count - 1)) / count;
          return Row(
            key: const Key('pomodoro_duration_presets'),
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: _Board.chipGap,
            children: [
              for (var i = 0; i < count; i++)
                _DurationChip(
                  minutes: presets[i],
                  width: math.min(_Board.chipWidth, room),
                  selected: presets[i] == selectedMinutes,
                  onTap: enabled ? () => onSelected(presets[i]) : null,
                  onLongPress: enabled ? () => onEdit(i) : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.minutes,
    required this.width,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final int minutes;
  final double width;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontSize: _Board.chipNumberFontSize);

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: AppLocalizations.of(context)!.habitMinutes(minutes),
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: TouchSurface(
        press: onTap != null,
        child: AnimatedContainer(
          duration: context.motion(AppMotion.quick),
          curve: AppMotion.easeStandard,
          width: width,
          height: _Board.chipHeight,
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.surface,
            borderRadius: BorderRadius.circular(_Board.radiusMd),
            border: Border.all(
              color: selected ? colors.primary : colors.border,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GlideColor(
                    selected ? colors.onPrimary : colors.ink,
                    builder: (context, color) => SwapText(
                      '$minutes',
                      softWrap: false,
                      style: style?.copyWith(color: color),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: Key('pomodoro_duration_chip_$minutes'),
                    borderRadius: BorderRadius.circular(_Board.radiusMd),
                    onTap: onTap,
                    onLongPress: onLongPress,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol hentikan sesi: kotak `surface` + border, ikon `stop` `inkMuted`.
class _StopButton extends StatelessWidget {
  const _StopButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: _Board.stopButtonWidth,
      height: _Board.stopButtonHeight,
      child: TouchSurface(
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_Board.radiusMd),
            side: BorderSide(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('pomodoro_stop_button'),
            onTap: onPressed,
            child: Tooltip(
              message: l10n.focusStop,
              child: Icon(Icons.stop_rounded, size: 20, color: colors.inkMuted),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sheet editor angka durasi (1..180 menit) untuk "atur durasi bebas" dan
/// "ubah nilai chip". Menampilkan judul + `AppTextField` numerik + pesan
/// galat/helper, lalu mengembalikan nilai lewat `Navigator.pop` saat Simpan.
///
/// Tombol Simpan nonaktif selama input di luar rentang valid.
class _DurationEditorSheet extends StatefulWidget {
  const _DurationEditorSheet({
    required this.title,
    required this.helperText,
    required this.initialValue,
  });

  final String title;
  final String helperText;
  final int initialValue;

  @override
  State<_DurationEditorSheet> createState() => _DurationEditorSheetState();
}

class _DurationEditorSheetState extends State<_DurationEditorSheet> {
  late final TextEditingController _field = TextEditingController(
    text: '${widget.initialValue}',
  );

  bool get _valid {
    final value = int.tryParse(_field.text);
    return value != null && value >= 1 && value <= 180;
  }

  bool get _showError => _field.text.isNotEmpty && !_valid;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  /// `AppTextField` tidak mendukung `inputFormatters`, jadi digit-only
  /// diterapkan manual di sini.
  void _onChanged(String raw) {
    final digits = raw.replaceAll(RegExp('[^0-9]'), '');
    if (digits != raw) {
      _field.value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
    setState(() {});
  }

  void _submit() {
    if (!_valid) return;
    Navigator.of(context).pop(int.parse(_field.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.headlineSmall?.copyWith(color: colors.ink),
          ),
          const SizedBox(height: 16),
          AppTextField(
            key: const Key('pomodoro_duration_field'),
            controller: _field,
            keyboardType: TextInputType.number,
            labelText: l10n.customDurationFieldLabel,
            autofocus: true,
            onChanged: _onChanged,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 4),
          Text(
            _showError ? l10n.customDurationInvalid : widget.helperText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: _showError ? colors.danger : colors.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton.ghost(
                  key: const Key('pomodoro_duration_cancel'),
                  label: l10n.cancelButton,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton.primary(
                  key: const Key('pomodoro_duration_save'),
                  label: l10n.saveButton,
                  onPressed: _valid ? _submit : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
