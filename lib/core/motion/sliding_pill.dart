import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// The marker behind the chosen one of [count] equal segments. Its front edge
/// runs ahead of its back edge, so it stretches on the way and settles again.
class SlidingPill extends StatefulWidget {
  const SlidingPill({
    super.key,
    required this.index,
    required this.count,
    required this.color,
    this.radius = 999,
    this.inset = EdgeInsets.zero,
  });

  /// Chosen segment. Null hides the marker.
  final int? index;
  final int count;
  final Color color;
  final double radius;

  /// Space kept free around the marker inside its segment.
  final EdgeInsets inset;

  @override
  State<SlidingPill> createState() => SlidingPillState();
}

class SlidingPillState extends State<SlidingPill>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );
  late (double, double) _from = _edgesOf(widget.index ?? 0);
  late (double, double) _to = _from;

  (double, double) _edgesOf(int index) =>
      (index / widget.count, (index + 1) / widget.count);

  /// Left and right edge as a share of the width.
  (double, double) get edges {
    final t = _controller.value;
    final back = AppMotion.easeStandard.transform(t);
    final front = AppMotion.easeStandard.transform((t / .55).clamp(0, 1));
    final right = _to.$1 >= _from.$1;
    return (
      _from.$1 + (_to.$1 - _from.$1) * (right ? back : front),
      _from.$2 + (_to.$2 - _from.$2) * (right ? front : back),
    );
  }

  @override
  void didUpdateWidget(SlidingPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.index;
    if (index == null ||
        (index == oldWidget.index && widget.count == oldWidget.count)) {
      return;
    }
    final still = context.reduceMotion || oldWidget.index == null;
    _from = still ? _edgesOf(index) : edges;
    _to = _edgesOf(index);
    _controller.forward(from: still ? 1 : 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.index == null
      ? const SizedBox.expand()
      : CustomPaint(
          painter: _PillPainter(
            this,
            widget.color,
            widget.radius,
            widget.inset,
          ),
          child: const SizedBox.expand(),
        );
}

class _PillPainter extends CustomPainter {
  _PillPainter(this.state, this.color, this.radius, this.inset)
    : super(repaint: state._controller);

  final SlidingPillState state;
  final Color color;
  final double radius;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    final (left, right) = state.edges;
    final rect = inset.deflateRect(
      Rect.fromLTRB(left * size.width, 0, right * size.width, size.height),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(radius.clamp(0, rect.shortestSide / 2)),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_PillPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.inset != inset;
}
