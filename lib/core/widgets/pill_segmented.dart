import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Pill switch between a few views: `surfaceAlt` track, `surface` thumb that
/// slides to the selected segment. Each segment is a full 48dp target.
class PillSegmented<T> extends StatelessWidget {
  const PillSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;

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
          AnimatedAlign(
            duration: context.motion(AppMotion.base),
            curve: AppMotion.easeStandard,
            alignment: AlignmentDirectional(
              segments.length < 2 ? 0 : -1 + 2 * index / (segments.length - 1),
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / segments.length,
              child: Container(
                margin: const EdgeInsets.all(_inset),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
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
                              child: Text(
                                label,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: segment == value
                                      ? colors.ink
                                      : colors.inkMuted,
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
