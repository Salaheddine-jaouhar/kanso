import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/toggle_row.dart';
import '../../domain/models/category.dart';
import '../dashboard/dashboard_providers.dart';
import '../../core/icons/icon_library.dart';

/// What "Apply" chose: the category, and whether to remember it for this
/// item name (DATA_MODEL §2.7).
typedef CategoryChoice = ({String categoryId, bool remember});

/// S25 Choose category [DESIGN: ReceiptCategory]: every main expense
/// category in the user's order [DEC-E] + "New"; "Remember this" (on);
/// "Apply" once a category is selected.
Future<CategoryChoice?> showChooseCategorySheet(
  BuildContext context, {
  required String itemName,
  required Money amount,
  String? selectedId,
}) => showKansoSheet<CategoryChoice>(
  context: context,
  builder: (_) => _ChooseCategorySheet(
    itemName: itemName,
    amount: amount,
    selectedId: selectedId,
  ),
);

class _ChooseCategorySheet extends ConsumerStatefulWidget {
  const _ChooseCategorySheet({
    required this.itemName,
    required this.amount,
    this.selectedId,
  });

  final String itemName;
  final Money amount;
  final String? selectedId;

  @override
  ConsumerState<_ChooseCategorySheet> createState() =>
      _ChooseCategorySheetState();
}

class _ChooseCategorySheetState extends ConsumerState<_ChooseCategorySheet> {
  late String? _selected = widget.selectedId;
  bool _remember = true;

  Future<void> _newCategory() async {
    final id = await context.push<String>(
      '${AppRoutes.categoryNew}?type=${CategoryType.expense.name}',
    );
    if (id != null && mounted) setState(() => _selected = id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final categories = [
      for (final cat in view?.data.categories ?? const <Category>[])
        if (cat.type == CategoryType.expense &&
            cat.isMain &&
            !cat.isDeleted &&
            !cat.isUncategorized)
          cat,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    Widget tile({
      required Widget icon,
      required String label,
      required VoidCallback onTap,
      bool selected = false,
    }) => Pressable(
      onTap: onTap,
      semanticLabel: label,
      selected: selected,
      child: Column(
        children: [
          icon,
          const SizedBox(height: KansoSpacing.s),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                (selected
                        ? KansoTypography.gridLabelSelected
                        : KansoTypography.gridLabel)
                    .copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );

    final tiles = [
      for (final cat in categories)
        tile(
          icon: CategoryIcon(
            icon: iconNamed(cat.icon) ?? KansoIcons.otherDots,
            color: KansoPalette.byKey(cat.colorKey),
            size: KansoScanSizes.categoryCircle,
            selected: cat.id == _selected,
          ),
          label: cat.name,
          selected: cat.id == _selected,
          onTap: () => setState(() => _selected = cat.id),
        ),
      tile(
        icon: const CategoryIcon(
          icon: KansoIcons.plus,
          style: CategoryIconStyle.dashed,
          size: KansoScanSizes.categoryCircle,
        ),
        label: l10n.categoryNewShort,
        onTap: _newCategory,
      ),
    ];
    const cols = KansoScanSizes.categoryColumns;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(
          title: l10n.chooseCategoryTitle,
          sub: l10n.itemNameAmount(
            widget.itemName,
            MoneyFormat.full(widget.amount),
          ),
        ),
        for (var r = 0; r < tiles.length; r += cols) ...[
          if (r > 0) const SizedBox(height: KansoSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = r; i < r + cols; i++)
                Expanded(child: i < tiles.length ? tiles[i] : const SizedBox()),
            ],
          ),
        ],
        const SizedBox(height: KansoSpacing.xl),
        ToggleRow(
          title: l10n.rememberThis,
          subtitle: l10n.rememberThisSub(widget.itemName),
          value: _remember,
          onChanged: (v) => setState(() => _remember = v),
        ),
        const SizedBox(height: KansoSpacing.l),
        PrimaryButton(
          label: l10n.buttonApply,
          size: KansoButtonSize.compact,
          onPressed: _selected == null
              ? null
              : () =>
                    Navigator.of(context)
                        .pop((categoryId: _selected!, remember: _remember)),
        ),
      ],
    );
  }
}
