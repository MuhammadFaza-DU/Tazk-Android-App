import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../motion/frozen_while.dart';
import '../motion/glide_route.dart';
import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Key of the clip that grows with an opening screen.
const Key pageGrowthKey = ValueKey('page-growth');

/// A screen that grows out of the card or button that opened it, and shrinks
/// back into it. Without one, for example from a widget tap, it slides in from
/// the right.
class AppPageRoute<T> extends PageRoute<T> with GlideRoute<T> {
  AppPageRoute({required this.builder, this.fades = false, super.settings});

  final WidgetBuilder builder;

  /// Fades in on the spot. For the splash, which leads to a screen but is not
  /// a place to come from.
  final bool fades;

  final _source = ValueNotifier<_Source?>(null);
  TouchOrigin? _origin;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  void install() {
    super.install();
    if (isStill || fades) return;
    _origin = TouchSurface.takeOrigin();
    _lookAtOrigin();
  }

  /// Drops the message of the screen below. A snackbar follows the user onto
  /// the next screen, where its "Urungkan" button covered the keypad and undid
  /// the previous entry when 000 was tapped.
  @override
  TickerFuture didPush() {
    ScaffoldMessenger.maybeOf(navigator!.context)
      ?..clearSnackBars()
      ..removeCurrentSnackBar();
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    // The card below may have changed or gone since this screen opened.
    if (_origin != null && !isStill) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator != null) _lookAtOrigin(closing: true);
      });
    }
    return super.didPop(result);
  }

  void _lookAtOrigin({bool closing = false}) {
    var rect = _origin?.rect;
    final before = _source.value;
    if (rect == null) {
      if (before == null) return;
      _source.value = _Source(before.rect, before.radius, null, gone: true);
      before.picture?.dispose();
      return;
    }
    final context = navigator!.context;
    if (closing) {
      final screen = (context.findRenderObject()! as RenderBox).size;
      rect = _Recede.undo(rect, screen, animation!.value);
    }
    final picture = _origin!.snapshot(MediaQuery.devicePixelRatioOf(context));
    _source.value = _Source(rect, _origin!.radius, picture);
    before?.picture?.dispose();
  }

  @override
  void dispose() {
    _source.value?.picture?.dispose();
    _source.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (context.reduceMotion) return child;
    return AnimatedBuilder(
      animation: animation,
      // A closing screen lets every touch through to the one below.
      builder: (context, child) => IgnorePointer(
        ignoring: animation.status == AnimationStatus.reverse,
        child: child,
      ),
      child: _Recede(
        animation: secondaryAnimation,
        child: _Grow(
          animation: animation,
          source: _source,
          fades: fades,
          child: child,
        ),
      ),
    );
  }
}

class _Source {
  const _Source(this.rect, this.radius, this.picture, {this.gone = false});

  final Rect rect;
  final double radius;
  final ui.Image? picture;

  /// The card was deleted from the screen this one opened.
  final bool gone;
}

/// The screen underneath, stepping back a little while another covers it.
class _Recede extends StatelessWidget {
  const _Recede({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  static const _shrink = .05;
  static const _anchor = Alignment(0, -.2);

  /// Where [rect] sits once the screen is back at full size.
  static Rect undo(Rect rect, Size screen, double progress) {
    final scale = 1 - _shrink * progress;
    final anchor = _anchor.alongSize(screen);
    Offset back(Offset point) => anchor + (point - anchor) / scale;
    return Rect.fromPoints(back(rect.topLeft), back(rect.bottomRight));
  }

  @override
  Widget build(BuildContext context) {
    final canvas = context.colors.canvas;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final v = animation.value;
        return ColoredBox(
          // Only fills the edges the smaller screen leaves free. While this
          // screen is on top, whatever is below has to show around it.
          color: v == 0 ? Colors.transparent : canvas,
          child: Transform.scale(
            scale: 1 - _shrink * v,
            alignment: _anchor,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .14 * v),
              ),
              child: child,
            ),
          ),
        );
      },
      // Live again on the way back, to show what was just saved.
      child: FrozenWhile(
        animation: animation,
        status: AnimationStatus.forward,
        child: child,
      ),
    );
  }
}

class _Grow extends StatelessWidget {
  const _Grow({
    required this.animation,
    required this.source,
    required this.fades,
    required this.child,
  });

  final Animation<double> animation;
  final ValueNotifier<_Source?> source;
  final bool fades;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedBuilder(
      animation: Listenable.merge([animation, source]),
      builder: (context, page) {
        final v = animation.value;
        final from = source.value;
        final picture = from?.picture;
        final top = from == null ? 0.0 : from.rect.top * (1 - v);
        final width = MediaQuery.sizeOf(context).width;
        return Transform.translate(
          offset: Offset(from == null && !fades ? width * (1 - v) : 0, 0),
          child: Opacity(
            opacity: fades || (from?.gone ?? false) ? (v / .6).clamp(0, 1) : 1,
            child: ClipRRect(
              key: pageGrowthKey,
              clipBehavior: from == null || v == 1 ? Clip.none : Clip.antiAlias,
              clipper: _GrowthClipper(from, v),
              child: ColoredBox(
                color: Color.lerp(colors.surface, colors.canvas, v)!,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.translate(
                      offset: Offset(0, top),
                      child: Opacity(
                        opacity: from == null
                            ? 1
                            : ((v - .12) / .5).clamp(0.0, 1.0),
                        child: page,
                      ),
                    ),
                    if (from != null && picture != null && v < .4)
                      Positioned(
                        left: from.rect.left,
                        top: top,
                        width: from.rect.width,
                        height: from.rect.height,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 1 - v / .4,
                            child: RawImage(image: picture, fit: BoxFit.fill),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      child: FrozenWhile(
        animation: animation,
        status: AnimationStatus.reverse,
        child: child,
      ),
    );
  }
}

class _GrowthClipper extends CustomClipper<RRect> {
  const _GrowthClipper(this.from, this.progress);

  final _Source? from;
  final double progress;

  @override
  RRect getClip(Size size) {
    final full = Offset.zero & size;
    final from = this.from;
    if (from == null) return RRect.fromRectXY(full, 0, 0);
    final radius = from.radius.clamp(0.0, from.rect.shortestSide / 2);
    return RRect.fromRectAndRadius(
      Rect.lerp(from.rect, full, progress)!,
      Radius.circular(radius * (1 - progress)),
    );
  }

  @override
  bool shouldReclip(_GrowthClipper old) =>
      old.from != from || old.progress != progress;
}
