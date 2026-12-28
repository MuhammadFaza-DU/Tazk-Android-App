import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Text that changes in place: the new value rises in as the old one fades up
/// and away. The new value is there from the first frame, so it is never wrong.
class SwapText extends StatefulWidget {
  const SwapText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines = 1,
    this.softWrap,
    this.semanticsLabel,
    this.animate = true,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  /// Off for a number on its own, which may stick out while it changes.
  final bool? softWrap;
  final String? semanticsLabel;

  /// Off while the text changes too often to follow, like a running clock.
  final bool animate;

  @override
  State<SwapText> createState() => _SwapTextState();
}

class _SwapTextState extends State<SwapText>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.quick,
    value: 1,
  );
  String? _old;

  @override
  void didUpdateWidget(SwapText old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text || !widget.animate || context.reduceMotion) {
      return;
    }
    _old = old.text;
    _controller.forward(from: 0).then((_) {
      if (mounted) setState(() => _old = null);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _text(String text) => Text(
    text,
    style: widget.style,
    textAlign: widget.textAlign,
    maxLines: widget.maxLines,
    softWrap: widget.softWrap,
    semanticsLabel: widget.semanticsLabel,
    overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
  );

  @override
  Widget build(BuildContext context) {
    final old = _old;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final v = AppMotion.easeStandard.transform(_controller.value);
        return Stack(
          clipBehavior: Clip.none,
          // A width set from outside is what the text is aligned in.
          fit: StackFit.passthrough,
          children: [
            if (old != null)
              Positioned(
                left: 0,
                right: widget.softWrap == false ? null : 0,
                top: -10 * v,
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: (1 - v * 2.5).clamp(0, 1),
                    child: _text(old),
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(0, 10 * (1 - v)),
              child: Opacity(
                opacity: ((v - .08) / .5).clamp(0, 1),
                child: _text(widget.text),
              ),
            ),
          ],
        );
      },
    );
  }
}
