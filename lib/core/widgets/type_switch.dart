import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_theme.dart';
import '../icons/kanso_icon_data.dart';
import 'segmented_pills.dart';

/// The three kinds of transaction on the Add screen.
enum TransactionType { income, expense, transfer }

/// Income / Expense / Transfer switch at the top of the Add screen
/// (DESIGN_SYSTEM.md §8 TypeSwitch). Each icon keeps its own colour.
///
/// Labels come from the caller (localised texts).
class TypeSwitch extends StatelessWidget {
  const TypeSwitch({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.incomeLabel,
    required this.expenseLabel,
    required this.transferLabel,
  });

  final TransactionType selected;

  /// Null when the type is locked (editing a transaction, O-32).
  final ValueChanged<TransactionType>? onChanged;
  final String incomeLabel;
  final String expenseLabel;
  final String transferLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return SegmentedPills<TransactionType>(
      style: SegmentedStyle.large,
      selected: selected,
      onChanged: onChanged,
      items: [
        SegmentItem(
          value: TransactionType.income,
          label: incomeLabel,
          icon: KansoIcons.incomeArrow,
          iconColor: c.positive,
          iconColorSelected: KansoTypeSwitchColors.incomeSelected,
        ),
        SegmentItem(
          value: TransactionType.expense,
          label: expenseLabel,
          icon: KansoIcons.expenseArrow,
          iconColor: c.accent,
          iconColorSelected: KansoTypeSwitchColors.expenseSelected,
        ),
        SegmentItem(
          value: TransactionType.transfer,
          label: transferLabel,
          icon: KansoIcons.transfer,
          iconColor: c.textSecondary,
          iconColorSelected: KansoTypeSwitchColors.transferSelected,
        ),
      ],
    );
  }
}
