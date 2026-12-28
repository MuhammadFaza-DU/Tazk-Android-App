import 'package:material_ui/material_ui.dart';

/// One line that shrinks instead of being cut off or breaking a word, for
/// numbers and their labels in narrow tiles. It keeps the height of [style], so
/// tiles next to each other stay equal.
class FitLine extends StatelessWidget {
  const FitLine({super.key, required this.style, required this.child});

  /// The style [child] is drawn in.
  final TextStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(this.style);
    final size = MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14);
    return SizedBox(
      height: (size * (style.height ?? 1.2)).ceilToDouble(),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
    );
  }
}
