import 'package:material_ui/material_ui.dart';

import '../motion/glide_color.dart';
import '../motion/sliding_pill.dart';
import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';

/// Pill switch between a few views: `surfaceAlt` track, `surface` thumb that
/// slides to the selected segment. Each segment is a full 48dp target. With
/// [strong] the thumb is `primary`, for a setting rather than a view.
class PillSegmented<T> extends StatelessWidget {
  const PillSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.strong = false,
  });

  final List<(T, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final bool strong;

  static const double height = 48;
  static const double _inset = 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final index = segments.indexWhere((s) => s.$1 == value);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Stack(
        children: [
          SlidingPill(
            index: index,
            count: segments.length,
            color: strong ? colors.primary : colors.surface,
            inset: const EdgeInsets.all(_inset),
          ),
          Row(
            children: [
              for (final (segment, label) in segments)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: segment == value,
                    inMutuallyExclusiveGroup: true,
                    label: label,
                    excludeSemantics: true,
                    onTap: () => onChanged(segment),
                    child: TouchSurface(
                      radius: 999,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: () => onChanged(segment),
                          customBorder: const StadiumBorder(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Center(
                              // Two short words: shrinking beats cutting them.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: GlideColor(
                                  segment == value
                                      ? (strong ? colors.onPrimary : colors.ink)
                                      : colors.inkMuted,
                                  builder: (context, color) => Text(
                                    label,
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
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
