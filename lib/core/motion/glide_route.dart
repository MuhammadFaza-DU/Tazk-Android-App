import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Gives a route the app's timing. Leaving mirrors the curve so it reacts to
/// the tap at once, and turning back halfway continues from where it is.
mixin GlideRoute<T> on ModalRoute<T> {
  CurvedAnimation? _glide;

  bool get isStill => navigator?.context.reduceMotion ?? false;

  @override
  Duration get transitionDuration => isStill ? Duration.zero : AppMotion.base;

  @override
  Duration get reverseTransitionDuration =>
      isStill ? Duration.zero : AppMotion.closing;

  /// Lets go of the field being typed in. It would take the focus back when
  /// this route closes, and the keyboard would pop up again by itself.
  @override
  void install() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
      focus!.unfocus();
    }
    super.install();
  }

  @override
  Animation<double> createAnimation() => _glide = CurvedAnimation(
    parent: super.createAnimation(),
    curve: AppMotion.easeStandard,
    reverseCurve: AppMotion.easeStandard.flipped,
  );

  @override
  void dispose() {
    _glide?.dispose();
    super.dispose();
  }
}
