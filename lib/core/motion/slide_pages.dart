import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import 'slide_switcher.dart';

/// Pages side by side, one in view. Every page stays alive, so a tab keeps its
/// scroll position and typed text, and pages slide past each other on a switch.
class SlidePages extends StatefulWidget {
  const SlidePages({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<SlidePages> createState() => _SlidePagesState();
}

class _SlidePagesState extends State<SlidePages> with TickerProviderStateMixin {
  late final List<Lane> _lanes = [for (final _ in widget.children) Lane(this)];

  /// Pages on screen. The others are kept but neither painted nor ticking.
  late final Set<int> _visible = {widget.index};

  @override
  void didUpdateWidget(SlidePages old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    if (context.reduceMotion) {
      _visible
        ..clear()
        ..add(widget.index);
      _lanes[widget.index].jumpTo(0);
      return;
    }
    final side = widget.index > old.index ? 1 : -1;
    for (final page in _visible) {
      if (page == widget.index) continue;
      _lanes[page].goTo(-side.toDouble(), onDone: () => _hide(page));
    }
    final arriving = _lanes[widget.index];
    if (_visible.add(widget.index)) {
      arriving.comeFrom(side);
    } else {
      arriving.goTo(0);
    }
  }

  void _hide(int page) {
    if (!mounted || page == widget.index) return;
    setState(() => _visible.remove(page));
  }

  @override
  void dispose() {
    for (final lane in _lanes) {
      lane.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      for (var i = 0; i < widget.children.length; i++)
        Offstage(
          offstage: !_visible.contains(i),
          child: TickerMode(
            enabled: _visible.contains(i),
            child: LaneView(
              lane: _lanes[i],
              leaving: i != widget.index,
              child: RepaintBoundary(child: widget.children[i]),
            ),
          ),
        ),
    ],
  );
}
