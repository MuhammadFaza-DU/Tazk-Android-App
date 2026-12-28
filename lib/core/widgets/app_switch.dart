import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// On/off switch, 52×32 in a 48dp target. The thumb stretches as it travels,
/// which the stock switch cannot do at the app's pace.
class AppSwitch extends StatefulWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  State<AppSwitch> createState() => _AppSwitchState();
}

class _AppSwitchState extends State<AppSwitch>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.quick,
    value: widget.value ? 1 : 0,
  );

  @override
  void didUpdateWidget(AppSwitch old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    _controller.animateTo(
      widget.value ? 1 : 0,
      duration: context.motion(AppMotion.quick),
      curve: AppMotion.easeStandard,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onChanged = widget.onChanged;
    final onTap = onChanged == null ? null : () => onChanged(!widget.value);
    return Semantics(
      toggled: widget.value,
      enabled: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: onTap == null ? .4 : 1,
        child: SizedBox(
          width: 60,
          height: 48,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: Center(
                child: CustomPaint(
                  size: const Size(52, 32),
                  painter: _SwitchPainter(_controller, colors),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter(this.position, this.colors) : super(repaint: position);

  final Animation<double> position;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final v = position.value;
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas
      ..drawRRect(
        track,
        Paint()..color = Color.lerp(colors.surfaceAlt, colors.primary, v)!,
      )
      ..drawRRect(
        track.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Color.lerp(colors.inkMuted, colors.primary, v)!,
      );
    final diameter = 16 + 8 * v;
    final stretch = 10 * 4 * v * (1 - v);
    final center = Offset(16 + (size.width - 32) * v, size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: diameter + stretch,
          height: diameter,
        ),
        Radius.circular(diameter / 2),
      ),
      Paint()..color = Color.lerp(colors.inkMuted, colors.onPrimary, v)!,
    );
  }

  @override
  bool shouldRepaint(_SwitchPainter old) => old.colors != colors;
}
