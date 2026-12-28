import 'package:material_ui/material_ui.dart';

import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';

/// Design system v2 card: `surface` with a 1px `border`, radius `md` (14), and
/// 16dp padding. No shadow (DESIGN: "cards never need a shadow").
///
/// With [onTap] it gives way under the finger, and the screen it opens grows
/// out of it.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  static const double radius = 14; // rounded.md

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final padding = this.padding ?? const EdgeInsets.all(16); // spacing.lg
    final onTap = this.onTap;
    if (onTap == null) {
      return Container(
        padding: padding,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: colors.border),
        ),
        child: child,
      );
    }
    return TouchSurface(
      radius: radius,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
