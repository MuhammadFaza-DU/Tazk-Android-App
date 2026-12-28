import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Themed snackbar: `ink` card with `surface` text.
///
/// With an [actionLabel] it stays for 6 seconds, and until dismissed while a
/// screen reader is on. When there is little height for the text size, it sits
/// at the bottom edge, because the floating one can be pushed off screen by
/// the button above it.
void showAppSnackbar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final theme = Theme.of(context);
  final colors = context.colors;
  final hasAction = actionLabel != null;
  final messenger = ScaffoldMessenger.of(context);
  final height =
      MediaQuery.sizeOf(context).height /
      MediaQuery.textScalerOf(context).scale(1);
  final card = _MessageCard(
    color: colors.ink,
    padding: EdgeInsets.only(left: 16, right: hasAction ? 4 : 16),
    message: Text(
      message,
      style: theme.textTheme.bodyMedium?.copyWith(color: colors.surface),
    ),
    action: hasAction
        ? TouchSurface(
            child: SnackBarAction(
              label: actionLabel,
              textColor: colors.surface,
              onPressed: onAction ?? () {},
            ),
          )
        : null,
  );

  // The old message makes way at once. Its "Urungkan" undoes something else,
  // so it must not be the one under the finger while it leaves.
  final before = context.reduceMotion ? null : _shown[messenger];
  messenger.removeCurrentSnackBar();
  final shown = messenger.showSnackBar(
    _RisingSnackBar(
      behavior: hasAction && height < 480
          ? SnackBarBehavior.fixed
          : SnackBarBehavior.floating,
      duration: Duration(seconds: hasAction ? 6 : 4),
      persist: hasAction && MediaQuery.accessibleNavigationOf(context),
      replaces: before,
      content: card,
    ),
    snackBarAnimationStyle: AnimationStyle(
      duration: context.motion(AppMotion.base),
      reverseDuration: context.motion(AppMotion.closing),
    ),
  );
  _shown[messenger] = card;
  unawaited(
    shown.closed.then((_) {
      if (identical(_shown[messenger], card)) _shown[messenger] = null;
    }),
  );
}

/// The message on screen, so the next one can take its place smoothly.
final _shown = Expando<_MessageCard>();

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.color,
    required this.padding,
    required this.message,
    this.action,
  });

  final Color color;
  final EdgeInsets padding;
  final Widget message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14), // rounded.md
    ),
    child: Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: message,
            ),
          ),
          ?action,
        ],
      ),
    ),
  );
}

/// The stock snackbar stays invisible for the first 40% of its entrance, which
/// at this pace hides "Urungkan" for a second. This one is seen right away.
class _RisingSnackBar extends SnackBar {
  const _RisingSnackBar({
    super.key,
    required super.content,
    required super.behavior,
    required super.duration,
    required super.persist,
    this.replaces,
    super.animation,
  }) : super(
         backgroundColor: Colors.transparent,
         elevation: 0,
         padding: EdgeInsets.zero,
       );

  final Widget? replaces;

  @override
  SnackBar withAnimation(Animation<double> newAnimation, {Key? fallbackKey}) =>
      _RisingSnackBar(
        key: key ?? fallbackKey,
        behavior: behavior,
        duration: duration,
        persist: persist,
        animation: kAlwaysCompleteAnimation,
        content: _Rise(
          animation: newAnimation,
          replaces: replaces,
          child: content,
        ),
      );
}

class _Rise extends StatefulWidget {
  const _Rise({
    required this.animation,
    required this.replaces,
    required this.child,
  });

  final Animation<double> animation;
  final Widget? replaces;
  final Widget child;

  @override
  State<_Rise> createState() => _RiseState();
}

class _RiseState extends State<_Rise> {
  late final _curve = CurvedAnimation(
    parent: widget.animation,
    curve: AppMotion.easeStandard,
    reverseCurve: AppMotion.easeStandard.flipped,
  );

  @override
  void dispose() {
    _curve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _curve,
    builder: (context, child) {
      final v = _curve.value;
      final old = v < .5 && widget.animation.isForwardOrCompleted
          ? widget.replaces
          : null;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          if (old != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 16 * v,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Opacity(opacity: 1 - v * 2, child: old),
                ),
              ),
            ),
          Transform.translate(
            offset: Offset(0, 28 * (1 - v)),
            child: Opacity(opacity: (v / .25).clamp(0, 1), child: child),
          ),
        ],
      );
    },
    child: widget.child,
  );
}
