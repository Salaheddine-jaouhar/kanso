import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import 'budget_data.dart';
import 'period_figures.dart';

/// The automatic month-end transfer to create, if any (FINANCIAL_LOGIC §9).
class MonthEndPlan {
  const MonthEndPlan({required this.amount, required this.date});

  /// Moved Main → Savings, labelled "Month-end leftover".
  final Money amount;

  /// Dated the period's last day (23:59), so it counts as that period's
  /// `saved` and the period closes at remaining = 0.
  final DateTime date;
}

/// Decides month-end for a **finished** period.
///
/// Returns null when nothing must move: remaining ≤ 0 (nothing is taken
/// from Savings), or month-end already ran (the period is flagged, or a
/// month-end transfer already exists — so running it twice never creates
/// two transfers).
///
/// If Main holds less than the leftover, only what Main has is moved
/// [DERIVED, OPEN_QUESTIONS optional].
MonthEndPlan? planMonthEnd(
  BudgetData data,
  PeriodFigures figures,
  Map<String, Money> balances,
) {
  final period = figures.period;
  if (period.monthEndDone) return null;
  final alreadyDone = data.transactions.any(
    (t) => t.kind == TxnKind.monthEnd && period.range.contains(t.date),
  );
  if (alreadyDone) return null;

  final leftover = figures.remaining;
  if (!leftover.isPositive) return null;
  final mainBalance = balances[Account.mainId] ?? Money.zero;
  final amount = Money.min(leftover, mainBalance);
  if (!amount.isPositive) return null;

  final last = period.range.lastDay;
  return MonthEndPlan(
    amount: amount,
    date: DateTime(last.year, last.month, last.day, 23, 59),
  );
}
