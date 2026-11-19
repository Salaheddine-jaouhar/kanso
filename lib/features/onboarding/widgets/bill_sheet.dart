import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/day_grid.dart';
import '../../../core/widgets/kanso_bottom_sheet.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_chip.dart';
import '../../../core/widgets/kanso_fields.dart';
import '../../../data/data_providers.dart';
import '../../../domain/models/category.dart';
import '../setup_controller.dart';

/// Category of a new or suggested bill unless the user picks another:
/// Bills, Rent → Home (SCREEN_SPECIFICATIONS SetupBills: "default
/// Bills/Home").
const String defaultBillCategory = 'bills';
const String _rentCategory = 'home';

/// The five suggested bills on S05, names only (DEC-12: real mode starts
/// with every suggestion unselected and without amounts).
List<SetupBill> suggestedBills(AppLocalizations l10n) => [
  SetupBill(key: 'rent', name: l10n.billRent, categoryId: _rentCategory),
  SetupBill(
    key: 'phone',
    name: l10n.billPhone,
    categoryId: defaultBillCategory,
  ),
  SetupBill(
    key: 'internet',
    name: l10n.billInternet,
    categoryId: defaultBillCategory,
  ),
  SetupBill(
    key: 'netflix',
    name: l10n.billNetflix,
    categoryId: defaultBillCategory,
  ),
  SetupBill(
    key: 'electricity',
    name: l10n.billElectricity,
    categoryId: defaultBillCategory,
  ),
];

/// The compact bill sheet [DERIVED, M4-BILLSHEET]: amount, day of the
/// month and category (+ name for "Add my own"). "Done" returns the bill,
/// selected. Dismissing returns null and changes nothing.
Future<SetupBill?> showBillSheet({
  required BuildContext context,
  required SetupBill bill,
  required bool askName,
}) => showKansoSheet<SetupBill>(
  context: context,
  builder: (_) => _BillSheet(bill: bill, askName: askName),
);

class _BillSheet extends ConsumerStatefulWidget {
  const _BillSheet({required this.bill, required this.askName});

  final SetupBill bill;
  final bool askName;

  @override
  ConsumerState<_BillSheet> createState() => _BillSheetState();
}

class _BillSheetState extends ConsumerState<_BillSheet> {
  static const int _nameMaxLength = 30;

  late String _name = widget.bill.name;
  late Money? _amount = widget.bill.amount;
  late int? _day = widget.bill.day;
  late String _category = widget.bill.categoryId;

  bool get _valid =>
      _name.trim().isNotEmpty &&
      _amount != null &&
      _amount!.isPositive &&
      _day != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? <Category>[])
        if (c.type == CategoryType.expense &&
            c.isMain &&
            !c.isDeleted &&
            !c.isUncategorized)
          c,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: widget.askName ? l10n.billAddMyOwn : _name),
        if (widget.askName) ...[
          KansoTextField(
            label: l10n.fieldName,
            placeholder: l10n.fieldName,
            maxLength: _nameMaxLength,
            onChanged: (v) => setState(() => _name = v),
          ),
          const SizedBox(height: KansoSpacing.l),
        ],
        AmountInput(
          initial: _amount,
          autofocus: !widget.askName,
          size: AmountFieldSize.large,
          clearLabel: l10n.a11yClearAmount,
          onChanged: (v) => setState(() => _amount = v),
        ),
        const SizedBox(height: KansoSpacing.l),
        FieldLabel(text: l10n.fieldDayOfMonth),
        DayGrid(selected: _day, onSelected: (d) => setState(() => _day = d)),
        const SizedBox(height: KansoSpacing.l),
        FieldLabel(text: l10n.fieldCategory),
        Wrap(
          spacing: KansoSpacing.sm,
          runSpacing: KansoSpacing.sm,
          children: [
            for (final c in categories)
              KansoChip(
                label: c.name,
                selected: c.id == _category,
                onTap: () => setState(() => _category = c.id),
              ),
          ],
        ),
        const SizedBox(height: KansoSpacing.xxl),
        PrimaryButton(
          label: l10n.buttonDone,
          size: KansoButtonSize.sheet,
          onPressed: _valid
              ? () => Navigator.of(context).pop(
                  widget.bill.copyWith(
                    name: _name.trim(),
                    amount: _amount,
                    day: _day,
                    categoryId: _category,
                    selected: true,
                  ),
                )
              : null,
        ),
      ],
    );
  }
}
