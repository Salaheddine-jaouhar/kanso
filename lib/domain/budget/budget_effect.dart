import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import 'budget_data.dart';
import 'slices.dart';

/// What one transaction does to the **monthly budget**
/// (FINANCIAL_LOGIC §6–§7). This is the single place where those rules
/// live; every figure (spent, saved, additions, donut, reports) is built
/// from it.
sealed class BudgetEffect {
  const BudgetEffect(this.amount);
  final Money amount;
}

/// Raises the budget: money arriving in Main/Cash with "Add to this
/// month's budget" ON (`additions`, §6.1).
class AdditionEffect extends BudgetEffect {
  const AdditionEffect(super.amount);
}

/// Counts in `saved` (Main/Cash → Savings/goal, month-end leftover).
class SavedEffect extends BudgetEffect {
  const SavedEffect(super.amount);
}

/// Counts in `spent`, in [slice].
class SpentEffect extends BudgetEffect {
  const SpentEffect(super.amount, this.slice);
  final Slice slice;
}

/// The effects of [t]. Empty when it does not touch the monthly budget
/// (e.g. an expense from Savings [DEC-C], from a wallet, Main ↔ Cash, an
/// opening balance, or a recurring payment — those are in fixedBills).
List<BudgetEffect> budgetEffectsOf(Txn t, BudgetData data) {
  final fromBudget = data.isBudgetAccount(t.fromAccountId);
  final toBudget = data.isBudgetAccount(t.toAccountId);
  final toType = data.typeOf(t.toAccountId);

  // Money arriving in Main/Cash from outside the budget accounts.
  List<BudgetEffect> arrival() =>
      toBudget && !fromBudget && (t.countInBudget ?? false)
      ? [AdditionEffect(t.amount)]
      : const [];

  switch (t.kind) {
    case TxnKind.openingBalance:
    case TxnKind.adjustment:
      // Starting balances are not income and never change the budget
      // [DEC-1]. Adjustments are not used in v1.
      return const [];

    case TxnKind.expense:
      // Recurring payments are already in fixedBills (§6.2).
      if (!fromBudget || t.occurrenceId != null) return const [];
      return _categorySpend(t, data);

    case TxnKind.income:
    case TxnKind.debtReceive:
      return arrival();

    case TxnKind.transfer:
    case TxnKind.monthEnd:
      if (fromBudget) {
        if (toBudget) return const []; // Main ↔ Cash: nothing changes.
        return switch (toType) {
          AccountType.savings || AccountType.goal => [SavedEffect(t.amount)],
          AccountType.wallet => [
            SpentEffect(t.amount, const SystemSlice(SystemSpend.wallets)),
          ],
          AccountType.other => [
            SpentEffect(t.amount, const SystemSlice(SystemSpend.sentOut)),
          ],
          _ => const [],
        };
      }
      return arrival();

    case TxnKind.lend:
      return fromBudget
          ? [SpentEffect(t.amount, const SystemSlice(SystemSpend.sentOut))]
          : const [];

    case TxnKind.debtPay:
      return fromBudget
          ? [SpentEffect(t.amount, const SystemSlice(SystemSpend.debtPayments))]
          : const [];
  }
}

/// An expense split by main category; receipt items when present.
List<BudgetEffect> _categorySpend(Txn t, BudgetData data) {
  if (t.items.isEmpty) {
    final category = t.categoryId ?? data.uncategorizedId;
    return [
      SpentEffect(t.amount, CategorySlice(data.mainCategoryOf(category))),
    ];
  }
  return [
    for (final item in t.items)
      SpentEffect(
        item.amount,
        CategorySlice(data.mainCategoryOf(item.categoryId)),
      ),
  ];
}
