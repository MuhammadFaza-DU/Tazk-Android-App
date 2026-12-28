import 'package:material_ui/material_ui.dart';

import '../motion/swap_text.dart';
import '../theme/app_colors.dart';

/// Heading above a group of cards, with a short count on the right.
class GroupHeading extends StatelessWidget {
  const GroupHeading(this.text, {super.key, this.trailing, this.color});

  final String text;
  final String? trailing;

  /// Colour of the heading. `ink` unless the group needs attention.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trailing = this.trailing;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 17,
                  color: color ?? context.colors.ink,
                ),
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            SwapText(
              trailing,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.colors.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
