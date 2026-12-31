import 'package:material_ui/material_ui.dart';

import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/app_localizations.dart';

const Key moneySaveKey = ValueKey('money-save');
Key moneyPadKeyKey(MoneyPadKey key) => ValueKey('money-pad-${key.label}');

enum MoneyPadKey {
  one('1'),
  two('2'),
  three('3'),
  four('4'),
  five('5'),
  six('6'),
  seven('7'),
  eight('8'),
  nine('9'),
  doubleZero('00'),
  zero('0'),
  tripleZero('000'),
  backspace('del');

  const MoneyPadKey(this.label);

  final String label;

  int applyTo(int amount) =>
      this == backspace ? amount ~/ 10 : int.parse('$amount$label');
}

/// Number pad with the save button on its right side.
class MoneyKeypad extends StatelessWidget {
  const MoneyKeypad({
    super.key,
    required this.onKey,
    required this.saveLabel,
    required this.onSave,
  });

  final ValueChanged<MoneyPadKey> onKey;

  /// "Simpan", or what is still missing while [onSave] is null.
  final String saveLabel;
  final VoidCallback? onSave;

  static const double _keyHeight = 50;
  static const double _gap = 6;
  static const _rows = [
    [MoneyPadKey.one, MoneyPadKey.two, MoneyPadKey.three],
    [MoneyPadKey.four, MoneyPadKey.five, MoneyPadKey.six],
    [MoneyPadKey.seven, MoneyPadKey.eight, MoneyPadKey.nine],
    [MoneyPadKey.doubleZero, MoneyPadKey.zero, MoneyPadKey.tripleZero],
  ];

  @override
  Widget build(BuildContext context) {
    // Keys keep a fixed height, so their digits stop growing at 1.5x.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: SizedBox(
        height: 4 * _keyHeight + 3 * _gap,
        child: Row(
          spacing: _gap,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                spacing: _gap,
                children: [
                  for (final row in _rows)
                    Expanded(
                      child: Row(
                        spacing: _gap,
                        children: [
                          for (final key in row)
                            Expanded(child: _PadButton(key, onKey)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                spacing: _gap,
                children: [
                  SizedBox(
                    height: _keyHeight,
                    child: _PadButton(MoneyPadKey.backspace, onKey),
                  ),
                  Expanded(child: _SaveButton(saveLabel, onSave)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PadButton extends StatelessWidget {
  _PadButton(this.padKey, this.onKey) : super(key: moneyPadKeyKey(padKey));

  final MoneyPadKey padKey;
  final ValueChanged<MoneyPadKey> onKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isBackspace = padKey == MoneyPadKey.backspace;
    return Semantics(
      button: true,
      label: isBackspace
          ? AppLocalizations.of(context)!.moneyDeleteDigit
          : padKey.label,
      excludeSemantics: true,
      onTap: () => onKey(padKey),
      child: TouchSurface(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => onKey(padKey),
            borderRadius: BorderRadius.circular(14), // rounded.md
            highlightColor: colors.surfaceAlt,
            child: Center(
              child: isBackspace
                  ? Icon(Icons.backspace_outlined, size: 22, color: colors.ink)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        padKey.label,
                        style: Theme.of(context).textTheme.bodyLarge?.money
                            .copyWith(
                              fontSize: 22,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton(this.label, this.onSave) : super(key: moneySaveKey);

  final String label;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onSave != null;
    final ink = enabled ? colors.onPrimary : colors.inkMuted;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onSave,
      child: TouchSurface(
        press: enabled,
        child: Material(
          color: enabled ? colors.primary : colors.surfaceAlt,
          borderRadius: BorderRadius.circular(14), // rounded.md
          child: InkWell(
            onTap: onSave,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.expand(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (enabled) ...[
                      Icon(Icons.check_rounded, color: ink),
                      const SizedBox(height: 6),
                    ],
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        // The key is narrow: larger text would split the words.
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 1.2),
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
