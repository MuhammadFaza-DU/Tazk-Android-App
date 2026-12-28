import 'package:material_ui/material_ui.dart';

import '../motion/glide_color.dart';
import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// One answer of a few, with a line saying what it leads to.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    required this.note,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String note;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final line = selected ? colors.primary : colors.border;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: GlideColor(
        selected ? colors.primaryContainer : colors.surface,
        builder: (context, fill) => GlideColor(
          line,
          builder: (context, line) => TouchSurface(
            child: Material(
              color: fill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: line, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        margin: const EdgeInsets.only(top: 1),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? colors.primary : colors.inkMuted,
                            width: 2,
                          ),
                        ),
                        child: AnimatedScale(
                          scale: selected ? 1 : 0,
                          duration: context.motion(AppMotion.quick),
                          curve: AppMotion.easeStandard,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.ink,
                              ),
                            ),
                            Text(
                              note,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: selected ? colors.ink : colors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
