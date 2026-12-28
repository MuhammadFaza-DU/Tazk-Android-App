import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A column that lays out what fits on a screen first and the rest over the
/// next frames, so a long one does not hold up the movement it arrives with.
class GradualColumn extends StatefulWidget {
  const GradualColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  State<GradualColumn> createState() => _GradualColumnState();
}

class _GradualColumnState extends State<GradualColumn> {
  int _shown = 14;

  void _more() {
    if (mounted) setState(() => _shown += 6);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.children.length;
    if (_shown < total) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _more());
    } else {
      // Complete once is complete for good: later rows open in place.
      _shown = 1 << 30;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widget.children.sublist(0, math.min(_shown, total)),
    );
  }
}
