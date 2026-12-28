import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Blends to [color] whenever it changes.
class GlideColor extends StatelessWidget {
  const GlideColor(this.color, {super.key, required this.builder});

  final Color color;
  final Widget Function(BuildContext context, Color color) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: context.motion(AppMotion.quick),
    curve: AppMotion.easeStandard,
    builder: (context, value, _) => builder(context, value ?? color),
  );
}
