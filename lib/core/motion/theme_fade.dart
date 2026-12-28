import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Wraps the whole app. Fades from one theme to the other with a picture of
/// the old one: blending the colours themselves rebuilds every widget in every
/// frame, which a mid-range phone cannot keep up with.
class ThemeFade extends StatefulWidget {
  const ThemeFade({super.key, required this.child});

  final Widget child;

  @override
  State<ThemeFade> createState() => _ThemeFadeState();
}

class _ThemeFadeState extends State<ThemeFade>
    with SingleTickerProviderStateMixin {
  final _app = GlobalKey();
  late final _fade = AnimationController(vsync: this, duration: AppMotion.base)
    ..addStatusListener(_onStatus);
  Brightness? _brightness;
  ui.Image? _old;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final before = _brightness;
    _brightness = Theme.of(context).brightness;
    if (before == null || before == _brightness || context.reduceMotion) return;
    // The app below has not been rebuilt yet, so it still shows the old theme.
    final box = _app.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary || !box.hasSize) return;
    var stale = false;
    assert(() {
      stale = box.debugNeedsPaint;
      return true;
    }());
    if (stale) return;
    _old?.dispose();
    _old = box.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    _fade.forward(from: 0);
  }

  void _onStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    setState(() {
      _old?.dispose();
      _old = null;
    });
  }

  @override
  void dispose() {
    _fade.dispose();
    _old?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    // Without this Android darkens the status bar on screens with no app bar.
    value:
        (_brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
    child: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _app, child: widget.child),
        if (_old case final old?)
          IgnorePointer(
            child: RawImage(
              image: old,
              fit: BoxFit.fill,
              opacity: Tween(begin: 1.0, end: 0.0).animate(_fade),
            ),
          ),
      ],
    ),
  );
}
