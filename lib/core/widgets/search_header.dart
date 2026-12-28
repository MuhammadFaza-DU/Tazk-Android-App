import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import 'app_icon_button.dart';
import 'app_scaffold.dart';

/// Key of the magnifying glass in the header of a tab.
const Key searchOpenKey = ValueKey('search-open');

/// Key of the field that opens from it.
const Key searchFieldKey = ValueKey('search-field');

/// Key of the button that closes the search again.
const Key searchCloseKey = ValueKey('search-close');

/// Header of a tab with its own search. The box opens out of the magnifying
/// glass and covers the title, so the list below stays where it is.
class SearchHeader extends StatefulWidget implements PreferredSizeWidget {
  const SearchHeader({
    super.key,
    required this.title,
    required this.hint,
    required this.onChanged,
    this.actions = const [],
  });

  final String title;
  final String hint;

  /// Called with the trimmed text, and with an empty one once closed.
  final ValueChanged<String> onChanged;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<SearchHeader> createState() => _SearchHeaderState();
}

class _SearchHeaderState extends State<SearchHeader>
    with SingleTickerProviderStateMixin {
  static const _button = 48.0;
  static const _gap = 4.0;

  final _text = TextEditingController();
  final _focus = FocusNode();
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    reverseDuration: AppMotion.closing,
  );
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.easeStandard,
    reverseCurve: AppMotion.easeStandard.flipped,
  );
  bool _open = false;

  void _setOpen(bool open) {
    setState(() => _open = open);
    if (context.reduceMotion) {
      _controller.value = open ? 1 : 0;
    } else {
      open ? _controller.forward() : _controller.reverse();
    }
    if (open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) _focus.requestFocus();
      });
    } else {
      _focus.unfocus();
      _text.clear();
      widget.onChanged('');
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    // A tab out of view keeps its search, but must not catch the back button.
    final catchesBack = _open && TickerMode.valuesOf(context).enabled;

    final title = Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        header: true,
        child: Text(
          widget.title,
          key: appScaffoldTitleKey,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: AppScaffold.titleFontSize,
            color: colors.ink,
          ),
        ),
      ),
    );

    final field = Row(
      children: [
        AppIconButton(
          key: searchOpenKey,
          icon: const Icon(Icons.search_rounded),
          color: colors.ink,
          tooltip: widget.hint,
          constraints: const BoxConstraints.tightFor(
            width: _button,
            height: _button,
          ),
          onPressed: _open ? _focus.requestFocus : () => _setOpen(true),
        ),
        Expanded(
          child: _Reveal(
            shown: _open,
            progress: _progress,
            child: TextField(
              key: searchFieldKey,
              controller: _text,
              focusNode: _focus,
              onChanged: (value) => widget.onChanged(value.trim()),
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyLarge,
              cursorColor: colors.primary,
              decoration: InputDecoration.collapsed(
                hintText: widget.hint,
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.inkMuted,
                ),
              ),
            ),
          ),
        ),
        _Reveal(
          shown: _open,
          progress: _progress,
          child: AppIconButton(
            key: searchCloseKey,
            icon: const Icon(Icons.close_rounded),
            color: colors.ink,
            tooltip: l10n.searchClose,
            onPressed: () => _setOpen(false),
          ),
        ),
      ],
    );

    return PopScope(
      canPop: !catchesBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && catchesBack) _setOpen(false);
      },
      child: ColoredBox(
        color: colors.canvas,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: kToolbarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppScaffold.gutter,
                vertical: (kToolbarHeight - _button) / 2,
              ),
              child: LayoutBuilder(
                builder: (context, box) {
                  final beside = widget.actions.length * (_button + _gap);
                  final width = box.maxWidth;
                  return AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) {
                      final v = _progress.value;
                      final aside = Offset(-16 * v, 0);
                      final fade = (1 - v * 1.7).clamp(0.0, 1.0);
                      return Stack(
                        children: [
                          Positioned.fill(
                            right: beside + _button,
                            child: ExcludeSemantics(
                              excluding: _open,
                              child: Transform.translate(
                                offset: aside,
                                child: Opacity(opacity: fade, child: title),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            bottom: 0,
                            right: 0,
                            child: IgnorePointer(
                              ignoring: _open,
                              child: ExcludeSemantics(
                                excluding: _open,
                                child: ExcludeFocus(
                                  excluding: _open,
                                  child: Transform.translate(
                                    offset: aside,
                                    child: Opacity(
                                      opacity: fade,
                                      child: Row(
                                        spacing: _gap,
                                        children: widget.actions,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            bottom: 0,
                            right: beside * (1 - v),
                            width: _button + (width - _button) * v,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.surface.withValues(alpha: v),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: colors.border.withValues(alpha: v),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: OverflowBox(
                                  alignment: Alignment.centerLeft,
                                  minWidth: width,
                                  maxWidth: width,
                                  child: Material(
                                    type: MaterialType.transparency,
                                    child: field,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Part of the box that is only there while the search is open.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.shown,
    required this.progress,
    required this.child,
  });

  final bool shown;
  final Animation<double> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !shown,
    child: ExcludeSemantics(
      excluding: !shown,
      child: ExcludeFocus(
        excluding: !shown,
        child: FadeTransition(opacity: progress, child: child),
      ),
    ),
  );
}
