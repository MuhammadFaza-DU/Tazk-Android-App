import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/glide_color.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/money_palette.dart';
import '../../core/utils/money_labels.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/category_color_options.dart';
import '../../core/widgets/leave_guard.dart';
import '../../core/widgets/list_row.dart';
import '../../data/models/enums.dart';
import '../../data/models/money.dart';
import '../../data/repositories/money_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/money_providers.dart';
import '../../providers/repository_providers.dart';
import 'money_icon.dart';

const Key moneyCategoryNewKey = ValueKey('money-category-new');
const Key moneyCategoryNameKey = ValueKey('money-category-name');
const Key moneyCategorySaveKey = ValueKey('money-category-save');
const Key moneyCategoryDeleteKey = ValueKey('money-category-delete');
Key moneyCategoryOwnKey(int id) => ValueKey('money-category-own-$id');
Key moneyCategoryIconKey(String icon) => ValueKey('money-category-icon-$icon');

/// The category that was created, changed, or deleted.
typedef MoneyCategoryChange = ({String key, bool deleted});

/// "Tambah" in the category grid: goes straight to the form, or first to the
/// list of the user's own categories once there are any of this [kind].
Future<MoneyCategoryChange?> showMoneyCategorySheets(
  BuildContext context,
  WidgetRef ref,
  MoneyKind kind,
) async {
  final repo = ref.read(moneyRepositoryProvider);
  final own = [
    for (final c
        in ref.read(moneyCustomCategoriesProvider).valueOrNull ??
            const <MoneyCategoryInfo>[])
      if (c.kind == kind && !c.isArchived) c,
  ];

  MoneyCategoryInfo? editing;
  if (own.isNotEmpty) {
    final choice = await showAppSheet<({MoneyCategoryInfo? category})>(
      context,
      child: _OwnCategoriesSheet(categories: own),
    );
    if (choice == null || !context.mounted) return null;
    editing = choice.category;
  }
  return showAppSheet<MoneyCategoryChange>(
    context,
    child: _CategoryFormSheet(repo: repo, kind: kind, category: editing),
  );
}

class _OwnCategoriesSheet extends StatelessWidget {
  const _OwnCategoriesSheet({required this.categories});

  final List<MoneyCategoryInfo> categories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final palette = MoneyPalette.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.moneyCategoryOwnTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final category in categories)
              ListRow(
                key: moneyCategoryOwnKey(category.customId!),
                showDivider: false,
                leading: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.tint(category.color),
                    borderRadius: BorderRadius.circular(14), // rounded.md
                  ),
                  child: MoneyIcon(category.icon, size: 32),
                ),
                title: moneyCategoryName(l10n, category),
                trailing: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: colors.inkMuted,
                  semanticLabel: l10n.moneyCategoryEdit,
                ),
                onTap: () => Navigator.of(context).pop((category: category)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: AppButton.secondary(
                key: moneyCategoryNewKey,
                label: l10n.moneyCategoryNew,
                icon: Icons.add_rounded,
                expanded: true,
                onPressed: () => Navigator.of(context).pop((category: null)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFormSheet extends StatefulWidget {
  const _CategoryFormSheet({
    required this.repo,
    required this.kind,
    required this.category,
  });

  final MoneyRepository repo;
  final MoneyKind kind;

  /// Null when creating.
  final MoneyCategoryInfo? category;

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  late final _name = TextEditingController(
    text: widget.category?.customName ?? '',
  );
  late String _icon = widget.category?.icon ?? kMoneyIconKeys.first;
  late CategoryColor _color = widget.category?.color ?? CategoryColor.sage;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<MoneyCategoryChange> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final change = await action();
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop(change);
      }
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      if (error is! MoneyCategoryNameTaken) {
        debugPrint('money category write failed: $error');
      }
      setState(() {
        _busy = false;
        _error = error is MoneyCategoryNameTaken
            ? l10n.categoryNameDuplicateError
            : l10n.saveFailed;
      });
    }
  }

  void _save() {
    if (_name.text.trim().isEmpty) return;
    final category = widget.category;
    _run(() async {
      if (category == null) {
        final created = await widget.repo.createCategory(
          kind: widget.kind,
          name: _name.text,
          icon: _icon,
          color: _color,
        );
        return (key: created.key, deleted: false);
      }
      await widget.repo.updateCategory(
        category.customId!,
        name: _name.text,
        icon: _icon,
        color: _color,
      );
      return (key: category.key, deleted: false);
    });
  }

  Future<void> _delete(MoneyCategoryInfo category) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppDialog<bool>(
      context,
      title: l10n.moneyCategoryDeleteTitle,
      content: Text(l10n.moneyCategoryDeleteBody),
      actions: [
        AppButton.ghost(
          label: l10n.cancelButton,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton.danger(
          label: l10n.moneyDelete,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      await widget.repo.deleteCategory(category.customId!);
      return (key: category.key, deleted: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final category = widget.category;
    final error = _error;
    final label = textTheme.labelLarge?.copyWith(color: colors.inkMuted);

    return LeaveGuard(
      isDirty: () =>
          !_busy &&
          (_name.text.trim() != (category?.customName ?? '') ||
              _icon != (category?.icon ?? kMoneyIconKeys.first) ||
              _color != (category?.color ?? CategoryColor.sage)),
      fields: [_name],
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                category == null
                    ? l10n.moneyCategoryNew
                    : l10n.moneyCategoryEdit,
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(l10n.categoryNameLabel, style: label),
              const SizedBox(height: 8),
              AppTextField(
                key: moneyCategoryNameKey,
                controller: _name,
                hintText: l10n.moneyCategoryNameHint,
                autofocus: category == null,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(kMoneyCategoryNameMaxLength),
                ],
                onChanged: (_) => setState(() => _error = null),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: textTheme.bodySmall?.copyWith(color: colors.danger),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(l10n.moneyCategoryIcon, style: label),
              const SizedBox(height: 8),
              _IconOptions(
                value: _icon,
                color: _color,
                onChanged: (icon) => setState(() => _icon = icon),
              ),
              const SizedBox(height: 20),
              Text(l10n.categoryColorLabel, style: label),
              const SizedBox(height: 8),
              CategoryColorOptions(
                value: _color,
                onChanged: (color) => setState(() => _color = color),
              ),
              const SizedBox(height: 20),
              AppButton.primary(
                key: moneyCategorySaveKey,
                label: l10n.moneySave,
                expanded: true,
                onPressed: _busy || _name.text.trim().isEmpty ? null : _save,
              ),
              if (category != null) ...[
                const SizedBox(height: 4),
                AppButton.ghostDanger(
                  key: moneyCategoryDeleteKey,
                  onPressed: _busy ? null : () => _delete(category),
                  label: l10n.moneyDelete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _IconOptions extends StatelessWidget {
  const _IconOptions({
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final String value;
  final CategoryColor color;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tint = MoneyPalette.of(context).tint(color);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final icon in kMoneyIconKeys)
          Semantics(
            button: true,
            inMutuallyExclusiveGroup: true,
            checked: icon == value,
            label: moneyIconName(l10n, icon),
            excludeSemantics: true,
            onTap: () => onChanged(icon),
            child: SizedBox.square(
              dimension: 48,
              child: TouchSurface(
                child: GlideColor(
                  icon == value ? tint : colors.surfaceAlt,
                  builder: (context, fill) => Material(
                    color: fill,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14), // rounded.md
                      side: icon == value
                          ? BorderSide(color: colors.ink, width: 2)
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      key: moneyCategoryIconKey(icon),
                      onTap: () => onChanged(icon),
                      borderRadius: BorderRadius.circular(14),
                      child: Center(child: MoneyIcon(icon, size: 34)),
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
