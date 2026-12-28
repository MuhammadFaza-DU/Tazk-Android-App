import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'app_button.dart';
import 'app_dialog.dart';

/// Keys of the two answers when leaving a form that is not saved.
const Key leaveGuardKeepKey = ValueKey('leave-guard-keep');
const Key leaveGuardDiscardKey = ValueKey('leave-guard-discard');

/// Asks before a form closes with something in it that is not saved.
class LeaveGuard extends StatelessWidget {
  const LeaveGuard({
    super.key,
    required this.isDirty,
    required this.fields,
    required this.child,
  });

  final bool Function() isDirty;

  /// The text fields of the form. Everything else rebuilds the form itself.
  final List<Listenable> fields;
  final Widget child;

  Future<void> _ask(BuildContext context) async {
    // The form may have been saved since the last frame.
    if (!isDirty()) return Navigator.of(context).pop();
    final l10n = AppLocalizations.of(context)!;
    final leave = await showAppDialog<bool>(
      context,
      title: l10n.discardTitle,
      content: Text(l10n.discardBody),
      actions: [
        AppButton.ghost(
          key: leaveGuardKeepKey,
          label: l10n.discardKeep,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        AppButton.danger(
          key: leaveGuardDiscardKey,
          label: l10n.discardLeave,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );
    if (leave == true && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(fields),
    builder: (context, child) => PopScope(
      canPop: !isDirty(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _ask(context);
      },
      child: child!,
    ),
    child: child,
  );
}
