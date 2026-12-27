import 'package:material_ui/material_ui.dart';

import '../../data/models/money.dart';

/// Category picture. Decorative: the name always stands next to it.
class MoneyIcon extends StatelessWidget {
  const MoneyIcon(this.icon, {super.key, required this.size});

  final String icon;
  final double size;

  /// Decodes every icon up front so cards never flash empty.
  static void precacheAll(BuildContext context) {
    for (final icon in kMoneyIconKeys) {
      precacheImage(
        AssetImage(moneyIconAsset(icon)),
        context,
        onError: (error, _) => debugPrint('money icon $icon failed: $error'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      moneyIconAsset(icon),
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (context, _, _) => SizedBox.square(
        dimension: size,
        child: const Icon(Icons.payments_outlined),
      ),
    );
  }
}
