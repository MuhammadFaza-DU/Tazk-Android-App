import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/list_row.dart';

/// Give long descriptions the full width at large text sizes.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(14) <= 16 &&
        MediaQuery.sizeOf(context).width >= 360) {
      return ListRow(
        title: title,
        subtitle: subtitle,
        leading: leading,
        trailing: trailing,
        onTap: onTap,
        showDivider: showDivider,
      );
    }
    final theme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: showDivider
            ? BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: context.colors.border),
                ),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: theme.bodyLarge)),
                ?trailing,
              ],
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: theme.bodySmall?.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.leading,
    this.showDivider = true,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? leading;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final tap = onChanged == null ? null : () => onChanged!(!value);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: title,
      hint: subtitle,
      toggled: value,
      enabled: tap != null,
      onTap: tap,
      child: SettingsRow(
        title: title,
        subtitle: subtitle,
        leading: leading,
        showDivider: showDivider,
        onTap: tap,
        trailing: AppSwitch(value: value, onChanged: onChanged),
      ),
    );
  }
}
