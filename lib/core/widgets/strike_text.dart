import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Name of a task or habit. Once [done], a line is drawn through it from left
/// to right, row by row, and the text steps back.
class StrikeText extends StatelessWidget {
  const StrikeText(
    this.text, {
    super.key,
    required this.done,
    this.style,
    this.maxLines = 2,
  });

  final String text;
  final bool done;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = DefaultTextStyle.of(context).style.merge(style);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: done ? 1 : 0),
      duration: context.motion(AppMotion.base),
      curve: AppMotion.easeStandard,
      builder: (context, v, _) {
        final shown = base.copyWith(
          color: Color.lerp(base.color ?? colors.ink, colors.inkMuted, v),
        );
        return CustomPaint(
          foregroundPainter: v == 0
              ? null
              : _StrikePainter(
                  text: TextSpan(text: text, style: shown),
                  progress: v,
                  color: colors.inkMuted,
                  maxLines: maxLines,
                  scaler: MediaQuery.textScalerOf(context),
                  direction: Directionality.of(context),
                ),
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: shown,
          ),
        );
      },
    );
  }
}

class _StrikePainter extends CustomPainter {
  _StrikePainter({
    required this.text,
    required this.progress,
    required this.color,
    required this.maxLines,
    required this.scaler,
    required this.direction,
  });

  final TextSpan text;
  final double progress;
  final Color color;
  final int maxLines;
  final TextScaler scaler;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: text,
      maxLines: maxLines,
      ellipsis: '\u2026',
      textScaler: scaler,
      textDirection: direction,
    )..layout(maxWidth: size.width);
    final lines = painter.computeLineMetrics();
    var left = lines.fold(0.0, (sum, line) => sum + line.width) * progress;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (final line in lines) {
      if (left <= 0) break;
      final y = line.baseline - line.ascent * .3;
      canvas.drawLine(
        Offset(line.left, y),
        Offset(line.left + left.clamp(0, line.width), y),
        paint,
      );
      left -= line.width;
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_StrikePainter old) =>
      old.text != text || old.progress != progress || old.color != color;
}
