import '../../core/money/money.dart';
import '../../core/text_search.dart';
import '../models/debt.dart';
import '../models/transaction.dart';
import 'budget_data.dart';

/// Where a debt stands (FINANCIAL_LOGIC §7.5, §7.6).
///
/// - "I owe": [total] = the amount borrowed; [settled] = installments paid
///   (expenses with this debt) + manual pay-backs (`debt_pay`).
/// - "Owed to me": [total] = Σ money lent (`lend`); [settled] = Σ money
///   received back (`debt_receive`).
class DebtFigures {
  const DebtFigures({
    required this.debt,
    required this.total,
    required this.settled,
  });

  final Debt debt;
  final Money total;
  final Money settled;

  /// "₺25.200 left" / "₺600 to get back".
  Money get remaining => total - settled;

  /// Paid off / fully received: `closedAt` is set [DERIVED].
  bool get isSettled => !remaining.isPositive;

  /// "40 % paid" / "40 % received", 0–1.
  double get settledShare =>
      total.isZero ? 0 : (settled.kurus / total.kurus).clamp(0.0, 1.0);
}

DebtFigures computeDebtFigures(BudgetData data, Debt debt) {
  var lent = Money.zero;
  var settled = Money.zero;
  for (final t in data.transactions) {
    if (t.debtId != debt.id) continue;
    switch (t.kind) {
      case TxnKind.lend:
        lent += t.amount;
      case TxnKind.debtPay:
      case TxnKind.debtReceive:
      case TxnKind.expense: // installment of a recurring payment
        settled += t.amount;
      default:
        break;
    }
  }
  return DebtFigures(
    debt: debt,
    total: debt.kind == DebtKind.owe ? (debt.totalAmount ?? Money.zero) : lent,
    settled: settled,
  );
}

/// A pay-back / received amount must be > 0 and ≤ what is left
/// [DERIVED, §7.5].
bool isValidDebtPayment(DebtFigures debt, Money amount) =>
    amount.isPositive && amount <= debt.remaining;

/// "You owe" and "Owed to you" totals (Debts hero).
({Money youOwe, Money owedToYou}) debtTotals(BudgetData data) {
  var owe = Money.zero;
  var owed = Money.zero;
  for (final d in data.debts) {
    if (d.deletedAt != null) continue;
    final f = computeDebtFigures(data, d);
    if (d.kind == DebtKind.owe) {
      owe += f.remaining;
    } else {
      owed += f.remaining;
    }
  }
  return (youOwe: owe, owedToYou: owed);
}

/// One person in "Owed to me": what they still have to give back over
/// all their open loans (feedback 25 Nov 2026: totals per person).
class PersonOwed {
  const PersonOwed({
    required this.person,
    required this.remaining,
    required this.loans,
  });

  /// As first written (e.g. "Ahmet").
  final String person;
  final Money remaining;

  /// Open loans of this person.
  final int loans;
}

/// "Owed to me" per person, open loans only, in the order people were
/// first lent to. Names match without case or outer spaces
/// ("ahmet " = "Ahmet"), Turkish-aware.
List<PersonOwed> owedByPerson(BudgetData data) {
  final byKey = <String, PersonOwed>{};
  final debts = [
    for (final d in data.debts)
      if (d.deletedAt == null && d.kind == DebtKind.owed) d,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  for (final d in debts) {
    final left = computeDebtFigures(data, d).remaining;
    if (!left.isPositive) continue;
    final key = foldForSearch(d.person);
    final before = byKey[key];
    byKey[key] = PersonOwed(
      person: before?.person ?? d.person.trim(),
      remaining: (before?.remaining ?? Money.zero) + left,
      loans: (before?.loans ?? 0) + 1,
    );
  }
  return byKey.values.toList();
}
