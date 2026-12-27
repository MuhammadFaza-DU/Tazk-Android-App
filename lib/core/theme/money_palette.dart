import 'package:material_ui/material_ui.dart';

import '../../data/models/enums.dart';

/// Colors of the money screens, one pair per [CategoryColor].
///
/// [tint] is a card fill that carries `ink` and [onTint] text at 4.5:1 or
/// better. [solid] is for shapes only (dots, bars, donut), never for text.
class MoneyPalette {
  const MoneyPalette._(this._tints, this._solids, this.onTint, this.barIn, this.barOut);

  factory MoneyPalette.of(BuildContext context) =>
      MoneyPalette.forTheme(dark: Theme.of(context).brightness == Brightness.dark);

  /// For the home screen widget, which has no [BuildContext].
  factory MoneyPalette.forTheme({required bool dark}) => dark ? _dark : _light;

  final Map<CategoryColor, Color> _tints;
  final Map<CategoryColor, Color> _solids;

  /// Secondary text on a [tint].
  final Color onTint;

  /// Income and expense bars of the six-month chart.
  final Color barIn;
  final Color barOut;

  Color tint(CategoryColor color) => _tints[color]!;
  Color solid(CategoryColor color) => _solids[color]!;

  static const _light = MoneyPalette._(
    {
      CategoryColor.sage: Color(0xFFDDE3D6),
      CategoryColor.honey: Color(0xFFF6E4C2),
      CategoryColor.rose: Color(0xFFF2DCD1),
      CategoryColor.sky: Color(0xFFD5E3E6),
      CategoryColor.plum: Color(0xFFE8DCE8),
      CategoryColor.sand: Color(0xFFEBE1CB),
    },
    {
      CategoryColor.sage: Color(0xFF6B7F5E),
      CategoryColor.honey: Color(0xFFD69A3C),
      CategoryColor.rose: Color(0xFFC97B5A),
      CategoryColor.sky: Color(0xFF5E8C9B),
      CategoryColor.plum: Color(0xFF8F6A93),
      CategoryColor.sand: Color(0xFFA88D5E),
    },
    Color(0xFF5C584C),
    Color(0xFF6B7F5E),
    Color(0xFFC97B5A),
  );

  static const _dark = MoneyPalette._(
    {
      CategoryColor.sage: Color(0xFF20362A),
      CategoryColor.honey: Color(0xFF3A3220),
      CategoryColor.rose: Color(0xFF3A2620),
      CategoryColor.sky: Color(0xFF1D3238),
      CategoryColor.plum: Color(0xFF33263A),
      CategoryColor.sand: Color(0xFF353020),
    },
    {
      CategoryColor.sage: Color(0xFF8FE0A9),
      CategoryColor.honey: Color(0xFFF2C765),
      CategoryColor.rose: Color(0xFFE0A183),
      CategoryColor.sky: Color(0xFF9CC3CF),
      CategoryColor.plum: Color(0xFFC7A3C9),
      CategoryColor.sand: Color(0xFFD8C79E),
    },
    Color(0xFFB9C6BA),
    Color(0xFF5FAE7C),
    Color(0xFFE0A183),
  );
}
