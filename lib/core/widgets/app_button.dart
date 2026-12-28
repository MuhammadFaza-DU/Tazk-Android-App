import 'package:material_ui/material_ui.dart';

import '../motion/swap_text.dart';
import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

enum _AppButtonVariant { primary, secondary, ghost, danger, ghostDanger }

/// Design system v2 button — tiga variant, radius `md` (14), min height 48
/// (tap target). Tidak pakai gradient/shad lebih; aksen cuma lewat token.
///
/// Respons tekannya dari [TouchSurface], sama dengan semua elemen lain.
class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expanded = false,
    this.height,
    this.padding,
    this.labelStyle,
  }) : _variant = _AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expanded = false,
    this.height,
    this.padding,
    this.labelStyle,
  }) : _variant = _AppButtonVariant.secondary;

  const AppButton.ghost({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expanded = false,
    this.height,
    this.padding,
    this.labelStyle,
  }) : _variant = _AppButtonVariant.ghost;

  const AppButton.danger({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expanded = false,
    this.height,
    this.padding,
    this.labelStyle,
  }) : _variant = _AppButtonVariant.danger;

  const AppButton.ghostDanger({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expanded = false,
    this.height,
    this.padding,
    this.labelStyle,
  }) : _variant = _AppButtonVariant.ghostDanger;

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expanded;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final TextStyle? labelStyle;
  final _AppButtonVariant _variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    final (background, foreground) = switch (_variant) {
      _AppButtonVariant.primary => (colors.primary, colors.onPrimary),
      _AppButtonVariant.secondary => (colors.primaryContainer, colors.primary),
      _AppButtonVariant.ghost => (Colors.transparent, colors.primary),
      _AppButtonVariant.danger => (colors.danger, colors.onPrimary),
      _AppButtonVariant.ghostDanger => (Colors.transparent, colors.danger),
    };

    const radius = BorderRadius.all(Radius.circular(14)); // rounded.md

    final content = Padding(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              AnimatedSwitcher(
                duration: context.motion(AppMotion.quick),
                child: Icon(
                  icon,
                  key: ValueKey(icon),
                  size: 18,
                  color: foreground,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: SwapText(
                label,
                maxLines: null,
                textAlign: TextAlign.center,
                style: (labelStyle ?? theme.textTheme.labelLarge)?.copyWith(
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final enabled = onPressed != null;
    final button = Material(
      color: background,
      shape: const RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height ?? 48), // tap target
          child: content,
        ),
      ),
    );

    final surface = TouchSurface(press: enabled, child: button);

    // Disabled: turunkan opasitas + tanpa ripple (affordance non-warna).
    return AnimatedOpacity(
      opacity: enabled ? 1 : 0.4,
      duration: context.motion(AppMotion.quick),
      curve: AppMotion.easeStandard,
      child: expanded
          ? SizedBox(width: double.infinity, child: surface)
          : surface,
    );
  }
}