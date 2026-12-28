import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import 'wave.dart';

/// One row of a [GlideItems].
class GlideItem {
  const GlideItem(this.key, this.child);

  final LocalKey key;
  final Widget child;
}

/// A list whose rows make room for a new one, close the gap a removed one
/// leaves, and do both when a row moves. [builder] lays the rows out.
class GlideItems extends StatefulWidget {
  const GlideItems({super.key, required this.items, required this.builder});

  final List<GlideItem> items;
  final Widget Function(BuildContext context, List<Widget> children) builder;

  @override
  State<GlideItems> createState() => _GlideItemsState();
}

class _GlideItemsState extends State<GlideItems> with TickerProviderStateMixin {
  late List<_Slot> _slots = [for (final item in widget.items) _Slot(item)];

  @override
  void didUpdateWidget(GlideItems old) {
    super.didUpdateWidget(old);
    if (!context.reduceMotion) return _merge();
    for (final slot in _slots) {
      slot.dispose();
    }
    _slots = [for (final item in widget.items) _Slot(item)];
  }

  /// Rows that keep their relative order stay put. The rest open or close.
  void _merge() {
    final target = {
      for (var i = 0; i < widget.items.length; i++) widget.items[i].key: i,
    };
    final staying = _longestRise([
      for (final slot in _slots)
        if (!slot.leaving && target.containsKey(slot.item.key))
          (slot, target[slot.item.key]!),
    ]);
    final next = <_Slot>[];
    var index = 0;
    void enterUntil(int end) {
      for (; index < end; index++) {
        next.add(_Slot(widget.items[index])..enter(this));
      }
    }

    for (final slot in _slots) {
      if (staying.contains(slot)) {
        enterUntil(target[slot.item.key]!);
        next.add(slot..item = widget.items[index++]);
      } else {
        next.add(slot);
        if (!slot.leaving) slot.leave(this, () => _remove(slot));
      }
    }
    enterUntil(widget.items.length);
    _slots = next;
  }

  static Set<_Slot> _longestRise(List<(_Slot, int)> rows) {
    final length = List.filled(rows.length, 1);
    final before = List.filled(rows.length, -1);
    var best = -1;
    for (var i = 0; i < rows.length; i++) {
      // Already in order: the usual case, and it keeps long lists cheap.
      if (i > 0 && length[i - 1] == i && rows[i].$2 > rows[i - 1].$2) {
        length[i] = i + 1;
        before[i] = i - 1;
      } else {
        for (var j = 0; j < i; j++) {
          if (rows[j].$2 < rows[i].$2 && length[j] + 1 > length[i]) {
            length[i] = length[j] + 1;
            before[i] = j;
          }
        }
      }
      if (best < 0 || length[i] > length[best]) best = i;
    }
    final kept = <_Slot>{};
    for (var i = best; i >= 0; i = before[i]) {
      kept.add(rows[i].$1);
    }
    return kept;
  }

  void _remove(_Slot slot) {
    if (!mounted || !_slots.contains(slot)) return;
    setState(() => _slots.remove(slot));
    slot.dispose();
  }

  @override
  void dispose() {
    for (final slot in _slots) {
      slot.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, [
    for (final slot in _slots)
      _SlotView(
        key: ObjectKey(slot),
        size: slot.size,
        leaving: slot.leaving,
        child: Wave(child: slot.item.child),
      ),
  ]);
}

class _Slot {
  _Slot(this.item);

  GlideItem item;
  bool leaving = false;
  AnimationController? _controller;
  CurvedAnimation? _curve;

  Animation<double> get size => _curve ?? kAlwaysCompleteAnimation;

  void _start(TickerProvider vsync, double value) {
    _controller ??= AnimationController(
      vsync: vsync,
      duration: AppMotion.base,
      reverseDuration: AppMotion.closing,
      value: value,
    );
    _curve ??= CurvedAnimation(
      parent: _controller!,
      curve: AppMotion.easeStandard,
      reverseCurve: AppMotion.easeStandard.flipped,
    );
  }

  void enter(TickerProvider vsync) {
    _start(vsync, 0);
    _controller!.forward();
  }

  void leave(TickerProvider vsync, VoidCallback onDone) {
    leaving = true;
    _start(vsync, 1);
    _controller!.reverse().then((_) => onDone());
  }

  void dispose() {
    _curve?.dispose();
    _controller?.dispose();
  }
}

class _SlotView extends StatelessWidget {
  const _SlotView({
    super.key,
    required this.size,
    required this.leaving,
    required this.child,
  });

  final Animation<double> size;
  final bool leaving;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: leaving,
    child: ExcludeSemantics(
      excluding: leaving,
      child: AnimatedBuilder(
        animation: size,
        builder: (context, child) {
          final v = size.value;
          return ClipRect(
            clipBehavior: v == 1 ? Clip.none : Clip.hardEdge,
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: v,
              child: SizedBox(
                width: double.infinity,
                child: Opacity(opacity: v, child: child),
              ),
            ),
          );
        },
        child: child,
      ),
    ),
  );
}
