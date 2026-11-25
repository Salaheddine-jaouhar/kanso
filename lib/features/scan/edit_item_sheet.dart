import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/money/money_input.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/pressable.dart';
import '../dashboard/dashboard_providers.dart';
import 'choose_category_sheet.dart';
import '../../core/icons/icon_library.dart';

/// What the Edit item sheet decided. [delete] = "Delete item".
typedef ItemEdit = ({
  String name,
  Money amount,
  String? categoryId,
  bool remember,
  bool delete,
});

/// S26 Edit item / Add item [DESIGN: ReceiptEditItem]. Opened empty
/// ("Add item", or with the missing amount from S24) or with a line.
Future<ItemEdit?> showEditItemSheet(
  BuildContext context, {
  required bool isNew,
  String name = '',
  Money? amount,
  String? categoryId,
}) => showKansoSheet<ItemEdit>(
  context: context,
  builder: (_) => _EditItemSheet(
    isNew: isNew,
    name: name,
    amount: amount,
    categoryId: categoryId,
  ),
);

class _EditItemSheet extends ConsumerStatefulWidget {
  const _EditItemSheet({
    required this.isNew,
    required this.name,
    this.amount,
    this.categoryId,
  });

  final bool isNew;
  final String name;
  final Money? amount;
  final String? categoryId;

  @override
  ConsumerState<_EditItemSheet> createState() => _EditItemSheetState();
}

class _EditItemSheetState extends ConsumerState<_EditItemSheet> {
  static const int _nameMax = 40;

  late final TextEditingController _name = TextEditingController(
    text: widget.name,
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.amount == null ? '' : MoneyFormat.full(widget.amount!),
  );
  late String? _category = widget.categoryId;
  bool _remember = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Money? get _amount => MoneyInput.parse(_price.text);

  bool get _valid =>
      _name.text.trim().isNotEmpty && (_amount?.isPositive ?? false);

  Future<void> _chooseCategory() async {
    final choice = await showChooseCategorySheet(
      context,
      itemName: _name.text.trim(),
      amount: _amount ?? Money.zero,
      selectedId: _category,
    );
    if (choice != null && mounted) {
      setState(() {
        _category = choice.categoryId;
        _remember = choice.remember;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final data = ref.watch(dashboardProvider)?.data;
    final catId = _category == null ? null : data?.mainCategoryOf(_category!);
    final cat = catId == null ? null : data?.categoriesById[catId];

    final categoryRow = Pressable(
      onTap: _chooseCategory,
      isButton: false,
      semanticLabel: cat?.name ?? l10n.chooseACategory,
      child: Container(
        height: KansoSizes.fieldHeight + 2,
        padding: const EdgeInsets.symmetric(horizontal: KansoSpacing.xl),
        decoration: BoxDecoration(
          color: cat == null ? c.warningBg : c.glassFill,
          borderRadius: BorderRadius.circular(KansoRadii.fieldLarge),
          border: Border.all(
            color: cat == null ? c.warningBorder : c.glassBorder,
          ),
        ),
        child: Row(
          children: [
            if (cat != null) ...[
              CategoryIcon(
                icon: iconNamed(cat.icon) ?? KansoIcons.otherDots,
                color: KansoPalette.byKey(cat.colorKey),
                size: KansoSizes.icon + KansoSpacing.sm,
              ),
              const SizedBox(width: KansoSpacing.ml),
            ],
            Expanded(
              child: Text(
                cat?.name ?? l10n.chooseACategory,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KansoTypography.body.copyWith(
                  color: cat == null ? c.warning : c.textPrimary,
                ),
              ),
            ),
            KansoIcon(
              KansoIcons.chevronRight,
              size: KansoSizes.iconSmall,
              color: cat == null ? c.warning : c.textSecondary,
            ),
          ],
        ),
      ),
    );

    void save() => Navigator.of(context).pop((
      name: _name.text.trim(),
      amount: _amount!,
      categoryId: _category,
      remember: _remember,
      delete: false,
    ));

    final saveButton = PrimaryButton(
      label: l10n.buttonSaveItem,
      size: KansoButtonSize.sheet,
      interLabel: true, // Inter, like "Delete item" (ReceiptEditItem)
      onPressed: _valid ? save : null,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(
          title: widget.isNew ? l10n.addItemTitle : l10n.editItemTitle,
        ),
        KansoTextField(
          label: l10n.fieldName,
          controller: _name,
          maxLength: _nameMax,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: KansoSpacing.l),
        KansoTextField(
          label: l10n.fieldPrice,
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.,₺ ]')),
          ],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: KansoSpacing.l),
        FieldLabel(text: l10n.fieldCategory),
        categoryRow,
        const SizedBox(height: KansoSpacing.xl),
        if (widget.isNew)
          saveButton
        else
          Row(
            children: [
              // Order fixed by Salaheddine: Delete (1) · Save (1.4).
              Expanded(
                flex: 10,
                child: DangerButton(
                  label: l10n.buttonDeleteItem,
                  onPressed: () => Navigator.of(context).pop((
                    name: widget.name,
                    amount: widget.amount ?? Money.zero,
                    categoryId: widget.categoryId,
                    remember: false,
                    delete: true,
                  )),
                ),
              ),
              const SizedBox(width: KansoSpacing.ml),
              Expanded(flex: 14, child: saveButton),
            ],
          ),
      ],
    );
  }
}
