import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Snackbar bertema: bg `ink`, teks `surface` (kontras tinggi, lolos AA di
/// light & dark). Floating + radius `md` (14).
///
/// Dengan [actionLabel], snackbar tampil 6 detik supaya sempat diketuk, dan
/// menetap selama pembaca layar aktif. Di layar pendek ia menempel ke bawah,
/// karena versi mengambang bisa terdorong tombol sampai keluar layar.
void showAppSnackbar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final theme = Theme.of(context);
  final colors = context.colors;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior:
            actionLabel != null && MediaQuery.sizeOf(context).height < 480
                ? SnackBarBehavior.fixed
                : SnackBarBehavior.floating,
        duration: Duration(seconds: actionLabel == null ? 4 : 6),
        persist: actionLabel != null &&
            MediaQuery.accessibleNavigationOf(context),
        backgroundColor: colors.ink,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)), // rounded.md
        ),
        content: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.surface),
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: colors.surface,
                onPressed: onAction ?? () {},
              ),
      ),
    );
}