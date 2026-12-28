import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Something that can be tapped. Everything in the app that responds to a tap
/// sits in one of these, so all of it gives way under the finger alike. It also
/// remembers where it is, so the screen it opens can grow out of it.
class TouchSurface extends StatefulWidget {
  const TouchSurface({
    super.key,
    required this.child,
    this.radius = 14,
    this.press = true,
  });

  final Widget child;
  final double radius;

  /// Off for what cannot be tapped right now, and for the checkbox and switch,
  /// which move by themselves.
  final bool press;

  static TouchOrigin? _last;
  static int? _pointer;

  /// The surface touched just now, or null when a screen opens by itself.
  static TouchOrigin? takeOrigin() {
    final origin = _last;
    _last = null;
    if (origin == null || origin.rect == null) return null;
    final age = DateTime.now().difference(origin._touchedAt);
    return age > const Duration(seconds: 3) ? null : origin;
  }

  @override
  State<TouchSurface> createState() => _TouchSurfaceState();
}

class _TouchSurfaceState extends State<TouchSurface>
    with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final _press = AnimationController(
    vsync: this,
    duration: AppMotion.pressDown,
    reverseDuration: AppMotion.pressUp,
  )..addStatusListener(_onStatus);
  late final _curve = CurvedAnimation(
    parent: _press,
    // The short wait keeps a list from twitching when a scroll starts on it.
    curve: const Interval(.25, 1, curve: Curves.easeOut),
    reverseCurve: AppMotion.easeStandard.flipped,
  );
  Offset? _downAt;
  double _depth = 0;

  void _onDown(PointerDownEvent event) {
    // Events reach the innermost surface first, and that one is the target.
    if (TouchSurface._pointer == event.pointer) return;
    TouchSurface._pointer = event.pointer;
    TouchSurface._last = TouchOrigin._(_boundary, widget.radius);
    if (!widget.press || context.reduceMotion) return;
    _downAt = event.position;
    // About the same distance for a small button and a wide card.
    final size = context.size?.longestSide ?? 0;
    _depth = size == 0 ? 0 : (10 / size).clamp(.03, .08);
    _press.forward();
  }

  void _onMove(PointerMoveEvent event) {
    final from = _downAt;
    if (from == null || (event.position - from).distance <= kTouchSlop) return;
    // A scroll, not a tap.
    _downAt = null;
    if (mounted) _press.reverse();
  }

  void _onUp() {
    _downAt = null;
    // A quick tap still goes all the way down first, so it is always felt.
    if (mounted && _press.isCompleted) _press.reverse();
  }

  void _onStatus(AnimationStatus status) {
    if (status.isCompleted && _downAt == null) _press.reverse();
  }

  @override
  void dispose() {
    _curve.dispose();
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _onDown,
    onPointerMove: _onMove,
    onPointerUp: (_) => _onUp(),
    onPointerCancel: (_) => _onUp(),
    child: AnimatedBuilder(
      animation: _curve,
      builder: (context, child) =>
          Transform.scale(scale: 1 - _depth * _curve.value, child: child),
      child: RepaintBoundary(key: _boundary, child: widget.child),
    ),
  );
}

/// Where a touched surface is, and what it looks like.
class TouchOrigin {
  TouchOrigin._(this._key, this.radius);

  final GlobalKey _key;
  final double radius;
  final DateTime _touchedAt = DateTime.now();

  RenderRepaintBoundary? get _box {
    final box = _key.currentContext?.findRenderObject();
    return box is RenderRepaintBoundary && box.attached && box.hasSize
        ? box
        : null;
  }

  /// Its place on screen, or null once it is gone.
  Rect? get rect {
    final box = _box;
    if (box == null) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  /// A picture of it. The caller disposes the image.
  ui.Image? snapshot(double pixelRatio) {
    final box = _box;
    if (box == null || box.size.isEmpty) return null;
    var stale = false;
    assert(() {
      stale = box.debugNeedsPaint;
      return true;
    }());
    return stale ? null : box.toImageSync(pixelRatio: pixelRatio);
  }
}
