import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_format.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_text_field.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/money_providers.dart';
import '../../providers/repository_providers.dart';

const Key moneyStartingFieldKey = ValueKey('money-starting-field');
const Key moneyStartingSaveKey = ValueKey('money-starting-save');

Future<void> showMoneyStartingSheet(BuildContext context, WidgetRef ref) {
  final repo = ref.read(moneyRepositoryProvider);
  return showAppSheet<void>(
    context,
    child: _StartingSheet(
      initial: ref.read(moneyStartingBalanceProvider).valueOrNull ?? 0,
      onSave: repo.setStartingBalance,
    ),
  );
}

class _StartingSheet extends StatefulWidget {
  const _StartingSheet({required this.initial, required this.onSave});

  final int initial;
  final Future<void> Function(int amount) onSave;

  @override
  State<_StartingSheet> createState() => _StartingSheetState();
}

class _StartingSheetState extends State<_StartingSheet> {
  TextEditingController? _controller;
  bool _busy = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= TextEditingController(
      text: widget.initial == 0
          ? ''
          : formatMoney(
              widget.initial,
              AppLocalizations.of(context)!.localeName,
            ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.onSave(parseMoney(_controller!.text));
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      debugPrint('setStartingBalance failed: $error');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.moneyStartingTitle, style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              l10n.moneyStartingBody,
              style: textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 12),
            Semantics(
              label: l10n.moneyStartingTitle,
              child: AppTextField(
                key: moneyStartingFieldKey,
                controller: _controller,
                hintText: 'Rp0',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofocus: true,
                inputFormatters: [MoneyInputFormatter(l10n.localeName)],
                style: textTheme.bodyLarge?.money.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                hintStyle: textTheme.bodyLarge?.money.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: colors.inkMuted,
                ),
                onFieldSubmitted: (_) => _save(),
              ),
            ),
            if (_failed) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.moneySaveFailed,
                  style: textTheme.bodySmall?.copyWith(color: colors.danger),
                ),
              ),
            ],
            const SizedBox(height: 16),
            AppButton.primary(
              key: moneyStartingSaveKey,
              label: l10n.moneySave,
              expanded: true,
              onPressed: _busy ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
