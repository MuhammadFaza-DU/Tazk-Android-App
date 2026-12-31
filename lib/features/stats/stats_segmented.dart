import 'package:material_ui/material_ui.dart';

import '../../core/motion/glide_color.dart';
import '../../core/motion/sliding_pill.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/stats_repository.dart';
import '../../l10n/app_localizations.dart';

/// Key seluruh kontrol segmented (board 07: Minggu·Bulan·Tahun).
const Key statsSegmentedKey = ValueKey('stats-segmented');

/// Key satu segmen periode (dipakai test a11y: tinggi tap target >= 48).
Key statsSegmentKey(StatsPeriod period) =>
    ValueKey('stats-segment-${period.name}');

/// Segmented control bertema untuk periode Statistik (board `07 Statistik`).
///
/// Track `surfaceAlt` pill tinggi visual 39, isian aktif `surface` digambar
/// [SlidingPill]. Tiap segmen punya tap target minimal 48dp (a11y) walau
/// visualnya 39: track digambar sebagai lapisan latar, segmen 48dp di atasnya.
class StatsSegmented extends StatelessWidget {
  const StatsSegmented({
    super.key,
    required this.period,
    required this.onChanged,
  });

  final StatsPeriod period;
  final ValueChanged<StatsPeriod> onChanged;

  /// Tinggi visual track (board).
  static const double trackHeight = 39;

  /// Padding dalam track (board 4.5 → 4).
  static const double trackPadding = 4;

  /// Tap target minimum Android (`DESIGN.md` Layout: 48dp).
  static const double minTapTarget = 48;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final entries = <(StatsPeriod, String)>[
      (StatsPeriod.week, l10n.statsPeriodWeek),
      (StatsPeriod.month, l10n.statsPeriodMonth),
      (StatsPeriod.year, l10n.statsPeriodYear),
    ];
    final activeIndex = entries.indexWhere((e) => e.$1 == period);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width / MediaQuery.textScalerOf(context).scale(1) < 260) {
          return Column(
            key: statsSegmentedKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (value, label) in entries)
                Semantics(
                  key: statsSegmentKey(value),
                  selected: period == value,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: period == value
                          ? colors.primaryContainer
                          : colors.surfaceAlt,
                    ),
                    onPressed: () => onChanged(value),
                    child: Text(label),
                  ),
                ),
            ],
          );
        }

        return SizedBox(
          key: statsSegmentedKey,
          width: width,
          height: minTapTarget,
          child: Stack(
            children: [
              // Track latar (visual 39), vertikal di tengah.
              Positioned(
                left: 0,
                right: 0,
                top: (minTapTarget - trackHeight) / 2,
                height: trackHeight,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned.fill(
                child: SlidingPill(
                  index: activeIndex,
                  count: entries.length,
                  color: colors.surface,
                  inset: const EdgeInsets.symmetric(
                    horizontal: trackPadding,
                    vertical: (minTapTarget - trackHeight) / 2 + trackPadding,
                  ),
                ),
              ),
              // Label + tap target 48dp (di atas track).
              Row(
                children: [
                  for (var i = 0; i < entries.length; i++)
                    Expanded(
                      child: Semantics(
                        key: statsSegmentKey(entries[i].$1),
                        button: true,
                        selected: i == activeIndex,
                        label: entries[i].$2,
                        onTap: () => onChanged(entries[i].$1),
                        excludeSemantics: true,
                        child: SizedBox(
                          height: minTapTarget,
                          child: TouchSurface(
                            radius: 999,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onChanged(entries[i].$1),
                              child: Center(
                                child: GlideColor(
                                  i == activeIndex
                                      ? colors.ink
                                      : colors.inkMuted,
                                  builder: (context, color) => Text(
                                    entries[i].$2,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: color,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
