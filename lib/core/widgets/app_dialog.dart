import 'package:material_ui/material_ui.dart';

import '../motion/glide_route.dart';
import '../theme/app_colors.dart';

/// Themed dialog: `surface`, 14dp corners, Fredoka title.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  String? title,
  required Widget content,
  List<Widget>? actions,
}) => showGlideDialog<T>(
  context,
  builder: (context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      backgroundColor: context.colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)), // rounded.md
      ),
      title: title == null ? null : Text(title, style: textTheme.headlineSmall),
      content: DefaultTextStyle.merge(
        style: textTheme.bodyLarge ?? const TextStyle(),
        child: content,
      ),
      actions: actions,
    );
  },
);

/// Any dialog, with the app's motion: it rises and grows into place.
Future<T?> showGlideDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => Navigator.of(context, rootNavigator: true).push(
  _GlideDialogRoute<T>(
    builder: builder,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  ),
);

Future<DateTime?> pickAppDate(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) => showGlideDialog<DateTime>(
  context,
  builder: (_) => DatePickerDialog(
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  ),
);

Future<TimeOfDay?> pickAppTime(
  BuildContext context, {
  required TimeOfDay initialTime,
}) => showGlideDialog<TimeOfDay>(
  context,
  builder: (_) => TimePickerDialog(initialTime: initialTime),
);

class _GlideDialogRoute<T> extends PopupRoute<T> with GlideRoute<T> {
  _GlideDialogRoute({required this.builder, required this.barrierLabel});

  final WidgetBuilder builder;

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
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: SafeArea(child: Builder(builder: builder)),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final v = animation.value;
      return Opacity(
        opacity: (v / .5).clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 80 * (1 - v)),
          child: Transform.scale(scale: .9 + .1 * v, child: child),
        ),
      );
    },
    child: RepaintBoundary(child: child),
  );
}
