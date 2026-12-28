import 'package:material_ui/material_ui.dart';

import '../motion/touch_surface.dart';

/// [IconButton] that gives way under the finger like everything else.
class AppIconButton extends IconButton {
  const AppIconButton({
    super.key,
    required super.icon,
    required super.onPressed,
    super.tooltip,
    super.color,
    super.disabledColor,
    super.iconSize,
    super.padding,
    super.constraints,
    super.visualDensity,
    super.style,
  });

  @override
  Widget build(BuildContext context) => TouchSurface(
    radius: 24,
    press: onPressed != null,
    child: super.build(context),
  );
}
