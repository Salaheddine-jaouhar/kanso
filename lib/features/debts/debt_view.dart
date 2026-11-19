import '../../core/money/money.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/models/debt.dart';
import '../../domain/models/recurring.dart';

/// One debt as the Debts screens show it: its figures (from the engine)
/// plus, for loans with installments, how many payments are left.
class DebtView {
  DebtView._(this.debt, this.figures, this.recurring, this.nextInstallment);

  factory DebtView.of(Debt debt, BudgetEngine engine) {
    final data = engine.data;
    final recurring = data.recurring
        .where((r) => r.id == debt.recurringId && r.deletedAt == null)
        .firstOrNull;
    final next = recurring == null
        ? null
        : (data.occurrences
                  .where(
                    (o) =>
                        o.recurringId == recurring.id &&
                        o.status == OccurrenceStatus.upcoming,
                  )
                  .toList()
                ..sort((a, b) => a.dueDate.compareTo(b.dueDate)))
              .firstOrNull;
    return DebtView._(debt, engine.debt(debt), recurring, next);
  }

  final Debt debt;
  final DebtFigures figures;

  /// The linked installment payment, if any.
  final Recurring? recurring;

  /// The soonest unpaid installment.
  final Occurrence? nextInstallment;

  bool get owe => debt.kind == DebtKind.owe;
  Money get remaining => figures.remaining;
  bool get paidOff => figures.isSettled && figures.total.isPositive;

  /// "12 payments left": what is left ÷ the installment, rounded up.
  int? get paymentsLeft {
    final r = recurring;
    if (r == null || !r.amount.isPositive || !remaining.isPositive) return null;
    final a = remaining.kurus;
    final b = r.amount.kurus;
    return (a + b - 1) ~/ b;
  }

  /// "last one Oct 2027": the month of the last installment.
  DateTime? get lastPaymentMonth {
    final left = paymentsLeft;
    final next = nextInstallment?.dueDate;
    if (left == null || next == null) return null;
    return DateTime(next.year, next.month + left - 1);
  }
}
