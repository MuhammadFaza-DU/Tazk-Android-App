import 'package:material_ui/material_ui.dart';

/// Shows a still picture of [child] while [animation] has [status]. Drawing two
/// full screens in every frame of a transition is more than a mid-range phone
/// keeps up with, and one of the two is not changing anyway.
class FrozenWhile extends StatefulWidget {
  const FrozenWhile({
    super.key,
    required this.animation,
    required this.status,
    required this.child,
  });

  final Animation<double> animation;
  final AnimationStatus status;
  final Widget child;

  @override
  State<FrozenWhile> createState() => _FrozenWhileState();
}

class _FrozenWhileState extends State<FrozenWhile> {
  late final _snapshot = SnapshotController(
    allowSnapshotting: widget.animation.status == widget.status,
  );

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(FrozenWhile old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation) return;
    old.animation.removeStatusListener(_onStatus);
    widget.animation.addStatusListener(_onStatus);
    _onStatus(widget.animation.status);
  }

  void _onStatus(AnimationStatus status) =>
      _snapshot.allowSnapshotting = status == widget.status;

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SnapshotWidget(
    controller: _snapshot,
    mode: SnapshotMode.permissive,
    autoresize: true,
    child: RepaintBoundary(child: widget.child),
  );
}
