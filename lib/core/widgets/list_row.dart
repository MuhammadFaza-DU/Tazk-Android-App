import 'package:material_ui/material_ui.dart';

import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';

/// Baris list pengganti `ListTile` (tanpa style Material default polos):
/// `leading` opsional, `title`, `subtitle` opsional, `trailing`, `onTap`,
/// min height 48, divider antar-baris pakai `border`.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = true,
    this.crossedOut = false,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  /// Marks the title as completed (strikethrough + dimmed). Paired with a
  /// leading checkbox so the state is signalled by shape, never color alone
  /// (DESIGN.md "Do's and Don'ts").
  final bool crossedOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    return TouchSurface(
      press: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48), // tap target
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: showDivider
              ? BoxDecoration(
                  border: Border(bottom: BorderSide(color: colors.border)),
                )
              : null,
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration: crossedOut
                            ? TextDecoration.lineThrough
                            : null,
                        color: crossedOut ? colors.inkMuted : null,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.inkMuted,
                        ),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}