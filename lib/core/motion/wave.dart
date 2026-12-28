import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A view on its way: how far along it is, and how far its rows trail behind
/// at the start (1 on the right, -1 on the left, 0 when they do not).
typedef WaveSource = ({Animation<double> progress, double side});

/// Tells the rows of an arriving view how far along it is. A view inside
/// another one passes on both movements.
class WaveScope extends StatelessWidget {
  const WaveScope({
    super.key,
    required this.progress,
    required this.side,
    required this.child,
  });

  final Animation<double> progress;
  final double side;
  final Widget child;

  static List<WaveSource> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WaveSources>()?.sources ??
      const [];

  @override
  Widget build(BuildContext context) => _WaveSources(
    sources: [...of(context), (progress: progress, side: side)],
    child: child,
  );
}

class _WaveSources extends InheritedWidget {
  const _WaveSources({required this.sources, required super.child});

  final List<WaveSource> sources;

  @override
  bool updateShouldNotify(_WaveSources old) {
    if (old.sources.length != sources.length) return true;
    for (var i = 0; i < sources.length; i++) {
      if (old.sources[i] != sources[i]) return true;
    }
    return false;
  }
}

/// A row that trails behind the view it arrives with. Lower rows have further
/// to go, so a list rolls in like a wave and nothing has to wait its turn.
class Wave extends StatelessWidget {
  const Wave({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _WaveShift(
    sources: WaveScope.of(context),
    child: RepaintBoundary(child: child),
  );
}

class _WaveShift extends SingleChildRenderObjectWidget {
  const _WaveShift({required this.sources, required super.child});

  final List<WaveSource> sources;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWaveShift(sources);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWaveShift renderObject,
  ) => renderObject.sources = sources;
}

class _RenderWaveShift extends RenderProxyBox {
  _RenderWaveShift(this._sources);

  List<WaveSource> _sources;
  double _shift = 0;

  void _listen(bool on) {
    for (final source in _sources) {
      on
          ? source.progress.addListener(markNeedsPaint)
          : source.progress.removeListener(markNeedsPaint);
    }
  }

  set sources(List<WaveSource> value) {
    if (identical(value, _sources)) return;
    if (attached) _listen(false);
    _sources = value;
    if (attached) _listen(true);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen(true);
  }

  @override
  void detach() {
    _listen(false);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    var left = 0.0;
    for (final source in _sources) {
      left += source.side * (1 - source.progress.value);
    }
    _shift = left == 0
        ? 0
        : left * localToGlobal(Offset.zero).dy.clamp(0, 900) * .2;
    super.paint(context, offset + Offset(_shift, 0));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      super.hitTestChildren(result, position: position - Offset(_shift, 0));

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_shift, 0, 0, 1);
}
