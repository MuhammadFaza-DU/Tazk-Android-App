import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/money_palette.dart';
import '../../core/utils/money_labels.dart';
import '../../data/models/money.dart';
import '../../l10n/app_localizations.dart';
import 'money_icon.dart';

Key moneyCategoryTileKey(String category) =>
    ValueKey('money-category-$category');
const Key moneyCategoryAddTileKey = ValueKey('money-category-add');

/// Category choices as picture tiles, ending with "Tambah". Columns follow the
/// width and the text size, and every tile in a row shares its height.
class MoneyCategoryGrid extends StatelessWidget {
  const MoneyCategoryGrid({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
    required this.onAdd,
  });

  final List<MoneyCategoryInfo> categories;
  final String? selected;
  final ValueChanged<MoneyCategoryInfo> onSelected;
  final VoidCallback onAdd;

  static const double _gap = 8;
  static const double _minTile = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final palette = MoneyPalette.of(context);
    final minTile = MediaQuery.textScalerOf(context).scale(_minTile);

    final tiles = <Widget>[
      for (final category in categories)
        _Tile(
          key: moneyCategoryTileKey(category.key),
          color: palette.tint(category.color),
          label: moneyCategoryName(l10n, category),
          picture: MoneyIcon(category.icon, size: 38),
          selected: category.key == selected,
          onTap: () => onSelected(category),
        ),
      _Tile(
        key: moneyCategoryAddTileKey,
        color: colors.surface,
        outline: colors.border,
        label: l10n.moneyCategoryAddTile,
        semanticLabel: l10n.moneyCategoryOwnTitle,
        picture: SizedBox.square(
          dimension: 38,
          child: Icon(Icons.add_rounded, color: colors.primary),
        ),
        onTap: onAdd,
      ),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        final columns = math.max(1, (box.maxWidth + _gap) ~/ (minTile + _gap));
        final custom = categories.indexWhere((c) => c.customId != null);
        final compactCount = custom < 0 ? tiles.length : custom;
        return Column(
          spacing: _gap,
          children: [
            for (var start = 0; start < compactCount; start += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    for (var i = start; i < start + columns; i++)
                      Expanded(
                        child: i < compactCount ? tiles[i] : const SizedBox(),
                      ),
                  ],
                ),
              ),
            for (final tile in tiles.skip(compactCount))
              SizedBox(width: double.infinity, child: tile),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.color,
    required this.label,
    required this.picture,
    required this.onTap,
    this.semanticLabel,
    this.outline,
    this.selected,
  });

  final Color color;
  final Color? outline;
  final String label;
  final String? semanticLabel;
  final Widget picture;

  /// Null for a tile that is an action, not a choice.
  final bool? selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final chosen = selected ?? false;
    final radius = BorderRadius.circular(18); // rounded.lg

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: selected != null,
      checked: selected,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: TouchSurface(
        radius: 18,
        child: Material(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: chosen
                ? BorderSide(color: colors.ink, width: 2)
                : BorderSide(color: outline ?? Colors.transparent),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      picture,
                      const SizedBox(height: 4),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.3,
                          // The theme's 0.4 breaks "Kesehatan" in two.
                          letterSpacing: 0,
                          fontWeight: chosen
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (chosen)
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.ink,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: colors.canvas,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
