import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import 'wave.dart';

/// Swaps one view for another: the old one leaves on one side while the new
/// one comes in from the other. A higher [order] comes from the right.
///
/// Switching again halfway sends each view on from where it is.
class SlideSwitcher extends StatefulWidget {
  const SlideSwitcher({
    super.key,
    required this.order,
    required this.child,
    this.expand = false,
  });

  final int order;
  final Widget child;

  /// Fills the space it is given, for views that scroll by themselves.
  final bool expand;

  @override
  State<SlideSwitcher> createState() => _SlideSwitcherState();
}

class _SlideSwitcherState extends State<SlideSwitcher>
    with TickerProviderStateMixin {
  late final List<_View> _views = [_View(this, widget.child)];

  @override
  void didUpdateWidget(SlideSwitcher old) {
    super.didUpdateWidget(old);
    if (old.order == widget.order) {
      _views.last.child = widget.child;
      return;
    }
    if (context.reduceMotion) {
      for (final view in _views) {
        view.dispose();
      }
      _views
        ..clear()
        ..add(_View(this, widget.child));
      return;
    }
    final side = widget.order > old.order ? 1 : -1;
    for (final view in _views) {
      view.goTo(-side.toDouble(), onDone: () => _drop(view));
    }
    _views.add(_View(this, widget.child)..comeFrom(side));
  }

  void _drop(_View view) {
    if (!mounted || !_views.contains(view)) return;
    setState(() => _views.remove(view));
    view.dispose();
  }

  @override
  void dispose() {
    for (final view in _views) {
      view.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: widget.expand ? StackFit.expand : StackFit.loose,
    children: [
      for (final view in _views)
        Positioned(
          key: ObjectKey(view),
          // Leaving views no longer decide the height.
          top: view == _views.last ? null : 0,
          left: view == _views.last ? null : 0,
          right: view == _views.last ? null : 0,
          bottom: view == _views.last || !widget.expand ? null : 0,
          child: LaneView(
            lane: view,
            leaving: view != _views.last,
            child: view.child,
          ),
        ),
    ],
  );
}

class _View extends Lane {
  _View(super.vsync, this.child);

  Widget child;
}

/// The place of one view, in screen widths: 0 is in view, 1 is off to the
/// right, and -1 is off to the left.
class Lane {
  Lane(TickerProvider vsync)
    : _controller = AnimationController(
        vsync: vsync,
        duration: AppMotion.base,
        value: 1,
      );

  final AnimationController _controller;
  late final Animation<double> progress = _controller.drive(
    CurveTween(curve: AppMotion.easeStandard),
  );
  double _from = 0;
  double _to = 0;

  /// The side its rows trail behind on while it arrives.
  int side = 0;

  double get place => _from + (_to - _from) * progress.value;

  void comeFrom(int side) {
    this.side = side;
    _from = side.toDouble();
    _to = 0;
    _controller.forward(from: 0);
  }

  void goTo(double place, {VoidCallback? onDone}) {
    _from = this.place;
    _to = place;
    side = 0;
    _controller.forward(from: 0).then((_) => onDone?.call());
  }

  void jumpTo(double place) {
    _controller.value = 1;
    _from = _to = place;
    side = 0;
  }

  void dispose() => _controller.dispose();
}

class LaneView extends StatelessWidget {
  const LaneView({
    super.key,
    required this.lane,
    required this.leaving,
    required this.child,
  });

  final Lane lane;
  final bool leaving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return IgnorePointer(
      ignoring: leaving,
      child: ExcludeSemantics(
        excluding: leaving,
        child: ExcludeFocus(
          excluding: leaving,
          child: AnimatedBuilder(
            animation: lane.progress,
            builder: (context, child) => Transform.translate(
              offset: Offset(lane.place * width, 0),
              child: child,
            ),
            child: WaveScope(
              progress: lane.progress,
              side: lane.side,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
