import 'package:material_ui/material_ui.dart';

import '../motion/glide_route.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Bottom sheet: `surface`, 24dp top corners, grab handle across the full
/// width. It follows the finger, and stays above the keyboard.
Future<T?> showAppSheet<T>(BuildContext context, {required Widget child}) =>
    Navigator.of(context).push(
      _SheetRoute<T>(
        child: child,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
      ),
    );

class _SheetRoute<T> extends PopupRoute<T> with GlideRoute<T> {
  _SheetRoute({required this.child, required this.barrierLabel});

  final Widget child;

  @override
  final String barrierLabel;

  @override
  Color get barrierColor => Colors.black54;

  @override
  bool get barrierDismissible => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _Sheet(animation: animation, child: child);
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> with SingleTickerProviderStateMixin {
  static const _closeAt = .35;
  static const _flingVelocity = 700.0;

  final _panel = GlobalKey();

  /// How far the finger has pulled the sheet down, in sheet heights.
  late final _pull = AnimationController.unbounded(vsync: this);

  void _onUpdate(DragUpdateDetails details) {
    final height = _panel.currentContext?.size?.height ?? 0;
    if (height == 0) return;
    _pull.value = (_pull.value + details.primaryDelta! / height).clamp(0, 1);
  }

  void _onEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final flungDown = velocity > _flingVelocity && _pull.value > 0;
    if (flungDown || (_pull.value > _closeAt && velocity > -_flingVelocity)) {
      // A form with something in it asks first, and stays up meanwhile.
      if (ModalRoute.of(context)?.popDisposition != RoutePopDisposition.pop) {
        _settle();
      }
      Navigator.of(context).maybePop();
    } else {
      _settle();
    }
  }

  void _settle() => _pull.animateTo(
    0,
    duration: context.motion(AppMotion.base),
    curve: AppMotion.easeStandard,
  );

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(
        top: media.padding.top + 24,
        bottom: media.viewInsets.bottom,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AnimatedBuilder(
            animation: Listenable.merge([widget.animation, _pull]),
            builder: (context, child) => FractionalTranslation(
              translation: Offset(0, 1 - widget.animation.value + _pull.value),
              child: child,
            ),
            child: GestureDetector(
              key: _panel,
              onVerticalDragStart: (_) => _pull.stop(),
              onVerticalDragUpdate: _onUpdate,
              onVerticalDragEnd: _onEnd,
              onVerticalDragCancel: _settle,
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                child: Material(
                  color: context.colors.surface,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24), // rounded.xl
                  ),
                  child: MediaQuery.removeViewInsets(
                    context: context,
                    removeBottom: true,
                    child: Builder(
                      builder: (context) => MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(0, 8, 0, 12),
                              child: AppSheetHandle(),
                            ),
                            Flexible(child: widget.child),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Grab handle (DESIGN `sheet-handle`), centred across the sheet.
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: context.colors.border,
          borderRadius: BorderRadius.circular(999), // rounded.pill
        ),
      ),
    ),
  );
}
