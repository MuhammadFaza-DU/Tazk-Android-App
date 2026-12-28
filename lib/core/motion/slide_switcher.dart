import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import 'wave.dart';

/// Swaps one view for another: the old one leaves on one side while the new
/// one comes in from the other. A higher [order] comes from the right. The
/// height moves along, so what is below does not jump.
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
  Widget build(BuildContext context) {
    final stack = Stack(
      clipBehavior: Clip.none,
      // The view in place is as wide as a leaving one. Otherwise a centered
      // view shrinks to the left and jumps to the middle once it has to go.
      fit: widget.expand ? StackFit.expand : StackFit.passthrough,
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
    return widget.expand
        ? stack
        : _HeightAlong(progress: _views.last.progress, child: stack);
  }
}

/// Goes from the height it had to the height of its child while [progress]
/// runs. Another [progress] sets off from the height at that moment.
class _HeightAlong extends SingleChildRenderObjectWidget {
  const _HeightAlong({required this.progress, required super.child});

  final Animation<double> progress;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightAlong(progress);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightAlong renderObject,
  ) => renderObject.progress = progress;
}

class _RenderHeightAlong extends RenderProxyBox {
  _RenderHeightAlong(this._progress);

  Animation<double> _progress;
  double? _from;
  double? _height;

  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) _progress.removeListener(_tick);
    _progress = value;
    if (attached) _progress.addListener(_tick);
    _from = _height;
    markNeedsLayout();
  }

  void _tick() {
    if (_from != null) markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_tick);
  }

  @override
  void detach() {
    _progress.removeListener(_tick);
    super.detach();
  }

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(
        Size(
          child.width,
          lerpDouble(_from ?? child.height, child.height, _progress.value)!,
        ),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(constraints, child!.getDryLayout(constraints));

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    if (_progress.value == 1) _from = null;
    size = _sizeFor(constraints, child!.size);
    _height = size.height;
  }

  /// Views leave through the sides, so only what sticks out below is cut.
  static const double _beyond = 10000;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_from == null) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      Rect.fromLTRB(-_beyond, 0, size.width + _beyond, size.height),
      super.paint,
      oldLayer: layer as ClipRectLayer?,
    );
  }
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

  /// How far its rows trail behind at the start: 1 on the right, -1 on the
  /// left.
  double side = 0;

  double get place => _from + (_to - _from) * progress.value;

  void comeFrom(int side) {
    this.side = side.toDouble();
    _from = side.toDouble();
    _to = 0;
    _controller.forward(from: 0);
  }

  void goTo(double place, {VoidCallback? onDone}) {
    _from = this.place;
    _to = place;
    // Rows that have not caught up yet do so on the way.
    side *= 1 - progress.value;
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
