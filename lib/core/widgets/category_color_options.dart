import 'package:material_ui/material_ui.dart';

import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../motion/touch_surface.dart';
import '../theme/app_colors.dart';
import '../theme/category_palette.dart';

/// Key satu bulatan warna.
Key categoryColorOptionKey(CategoryColor color) =>
    ValueKey('category-color-${color.name}');

/// Enam bulatan warna. Status terpilih ditandai cincin + centang, bukan warna
/// saja (`DESIGN.md` "Don't rely on color alone").
///
/// Tiap sasaran sentuh berukuran tetap 48×48 (`DESIGN.md` Layout) di dalam `Wrap`,
/// bukan `Expanded` enam arah: pada layar 320dp pembagian rata hanya menyisakan
/// ~46dp per bulatan, di bawah lantai tap target. `Wrap` membiarkan barisnya
/// turun ke baris kedua alih-alih mengecilkan sasarannya.
class CategoryColorOptions extends StatelessWidget {
  const CategoryColorOptions({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final CategoryColor value;
  final ValueChanged<CategoryColor> onChanged;

  /// Area sentuh per bulatan (tap target).
  static const double tapTarget = 48;

  /// Diameter bulatan visual.
  static const double dotSize = 28;

  /// Jarak antar bulatan (horizontal dan vertikal saat turun baris).
  static const double gap = 8;

  /// Nama warna per nilai enum, dua bahasa.
  static String colorName(AppLocalizations l10n, CategoryColor color) {
    return switch (color) {
      CategoryColor.sage => l10n.categoryColorSage,
      CategoryColor.honey => l10n.categoryColorHoney,
      CategoryColor.rose => l10n.categoryColorRose,
      CategoryColor.sky => l10n.categoryColorSky,
      CategoryColor.plum => l10n.categoryColorPlum,
      CategoryColor.sand => l10n.categoryColorSand,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final color in CategoryColor.values)
          Semantics(
            button: true,
            selected: value == color,
            // Bulatan warna tidak terbaca sebagai apa pun; namanya (Sage, Madu,
            // …) yang membuat pilihan ini bisa dibedakan dengan pembaca layar.
            label: colorName(l10n, color),
            excludeSemantics: true,
            child: SizedBox(
              width: tapTarget,
              height: tapTarget,
              child: TouchSurface(
                radius: 24,
                child: InkWell(
                  key: categoryColorOptionKey(color),
                  onTap: () => onChanged(color),
                  customBorder: const CircleBorder(),
                  child: Center(
                    child: Container(
                      width: dotSize,
                      height: dotSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: categoryColor(context, color),
                        border: Border.all(
                          color: value == color
                              ? colors.ink
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: value == color
                          ? Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: colors.onPrimary,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}