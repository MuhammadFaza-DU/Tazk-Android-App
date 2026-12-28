import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Tick box of a task or habit: 24dp drawn in a 48dp target. The box fills and
/// the tick is drawn by hand, and a small sprout grows out of it when the user
/// completes something.
///
/// Without callbacks it is dashed: the day has not come yet.
class CompletionCheckbox extends StatefulWidget {
  const CompletionCheckbox({
    super.key,
    required this.value,
    this.label,
    this.onComplete,
    this.onUncomplete,
    this.tapSize = const Size.square(48),
  });

  final bool value;

  /// Name read by the screen reader, usually the task or habit.
  final String? label;
  final Future<void> Function()? onComplete;
  final Future<void> Function()? onUncomplete;

  final Size tapSize;

  @override
  State<CompletionCheckbox> createState() => _CompletionCheckboxState();
}

class _CompletionCheckboxState extends State<CompletionCheckbox>
    with TickerProviderStateMixin {
  late final _tick = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    reverseDuration: AppMotion.closing,
    value: widget.value ? 1 : 0,
  );
  late final _tickCurve = CurvedAnimation(
    parent: _tick,
    curve: AppMotion.easeStandard,
    reverseCurve: AppMotion.easeStandard.flipped,
  );
  late final _sprout = AnimationController(
    vsync: this,
    duration: AppMotion.fill,
  );
  bool _pressed = false;

  VoidCallback? get _onTap {
    if (widget.value) {
      final undo = widget.onUncomplete;
      return undo == null ? null : () => unawaited(undo());
    }
    final complete = widget.onComplete;
    if (complete == null) return null;
    return () {
      if (!context.reduceMotion) {
        _sprout.forward(from: 0).then((_) {
          if (mounted) setState(_sprout.reset);
        });
        setState(() {});
      }
      unawaited(complete());
    };
  }

  @override
  void didUpdateWidget(CompletionCheckbox old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    if (context.reduceMotion) {
      _tick.value = widget.value ? 1 : 0;
    } else {
      widget.value ? _tick.forward() : _tick.reverse();
    }
  }

  @override
  void dispose() {
    _tickCurve.dispose();
    _tick.dispose();
    _sprout.dispose();
    super.dispose();
  }

  void _press(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onTap = _onTap;
    final enabled = onTap != null;
    return Semantics(
      checked: widget.value,
      enabled: enabled,
      label: widget.label,
      onTap: onTap,
      excludeSemantics: true,
      child: SizedBox.fromSize(
        size: widget.tapSize,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onTap,
            onTapDown: enabled ? (_) => _press(true) : null,
            onTapUp: enabled ? (_) => _press(false) : null,
            onTapCancel: enabled ? () => _press(false) : null,
            radius: 24,
            child: AnimatedScale(
              scale: _pressed && !context.reduceMotion ? .86 : 1,
              duration: context.motion(
                _pressed ? AppMotion.pressDown : AppMotion.pressUp,
              ),
              curve: AppMotion.easeStandard,
              child: CustomPaint(
                painter: _BoxPainter(
                  _tickCurve,
                  dashed: !enabled && !widget.value,
                  line: colors.inkMuted,
                  fill: colors.primary,
                  tick: colors.onPrimary,
                ),
                foregroundPainter: _sprout.isAnimating
                    ? _SproutPainter(_sprout, colors.primarySoft)
                    : null,
                child: _sprout.isAnimating
                    ? const SizedBox.expand(key: Key('completion_sprout'))
                    : const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(
    this.progress, {
    required this.dashed,
    required this.line,
    required this.fill,
    required this.tick,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final bool dashed;
  final Color line;
  final Color fill;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final v = progress.value;
    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(center: size.center(Offset.zero), width: 18, height: 18),
      const Radius.circular(5),
    );
    if (v > 0) {
      canvas.drawRRect(
        box,
        Paint()..color = fill.withValues(alpha: (v * 1.6).clamp(0, 1)),
      );
    }
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Color.lerp(line, fill, (v * 1.6).clamp(0, 1))!;
    if (dashed && v == 0) {
      final outline = Path()..addRRect(box);
      for (final metric in outline.computeMetrics()) {
        final step = metric.length / 10;
        for (var i = 0; i < 10; i++) {
          canvas.drawPath(
            metric.extractPath(i * step, (i + .5) * step),
            edge..color = line.withValues(alpha: .7),
          );
        }
      }
    } else {
      canvas.drawRRect(box, edge);
    }
    if (v == 0) return;
    final origin = size.center(const Offset(-12, -12));
    final stroke = Path()
      ..moveTo(origin.dx + 7.5, origin.dy + 12.5)
      ..lineTo(origin.dx + 10.5, origin.dy + 15.5)
      ..lineTo(origin.dx + 16.5, origin.dy + 9);
    final metric = stroke.computeMetrics().single;
    canvas.drawPath(
      metric.extractPath(0, metric.length * v),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = tick,
    );
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.dashed != dashed ||
      old.line != line ||
      old.fill != fill ||
      old.tick != tick;
}

/// Two leaves on a stem at the top right corner of the box. It shoots up,
/// sways, and fades.
class _SproutPainter extends CustomPainter {
  _SproutPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static double _between(double t, double from, double to) =>
      Curves.easeOut.transform(((t - from) / (to - from)).clamp(0, 1));

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final grow = _between(t, 0, .35);
    final settle = _between(t, .35, .6);
    final scale = grow * 1.1 - settle * .1;
    final degrees = -30 + grow * 38 - settle * 12 + _between(t, .6, 1) * 4;
    final alpha = 1 - _between(t, .65, 1);
    if (scale <= 0 || alpha <= 0) return;

    canvas
      ..save()
      ..translate(size.width / 2 + 8, size.height / 2 - 8)
      ..rotate(degrees * math.pi / 180)
      ..scale(scale)
      ..translate(-4, -24);
    final leaf = Paint()..color = color.withValues(alpha: alpha);
    canvas
      ..drawPath(
        Path()
          ..moveTo(4, 24)
          ..cubicTo(5, 16, 6, 12, 9, 8),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = leaf.color,
      )
      ..drawPath(
        Path()
          ..moveTo(8, 11)
          ..cubicTo(2, 10, 1, 5, 2, 1)
          ..cubicTo(7, 2, 10, 5, 8, 11)
          ..close(),
        leaf,
      )
      ..drawPath(
        Path()
          ..moveTo(8, 11)
          ..cubicTo(8, 5, 13, 2, 20, 3)
          ..cubicTo(20, 9, 15, 13, 8, 11)
          ..close(),
        leaf,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SproutPainter old) => old.color != color;
}
