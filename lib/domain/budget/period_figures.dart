import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/recurring.dart';
import '../models/transaction.dart';
import 'budget_data.dart';
import 'budget_effect.dart';
import 'slices.dart';

/// What the hero shows under the remaining amount (FINANCIAL_LOGIC §5.2).
enum DayLine {
  /// "14 days left · about ₺485 a day".
  perDay,

  /// Last day of the period: "Last day" + the full remaining amount.
  lastDay,

  /// Remaining below zero: "Over by ₺1.250 · 14 days left".
  overBudget,
}

/// Every monthly figure of one period (FINANCIAL_LOGIC §6).
class PeriodFigures {
  const PeriodFigures({
    required this.period,
    required this.baseBudget,
    required this.additions,
    required this.fixedPaid,
    required this.fixedUpcoming,
    required this.saved,
    required this.spentBySlice,
    required this.monthEndLeftover,
    required this.daysLeft,
  });

  final BudgetPeriod period;
  final Money baseBudget;

  /// Money added with "Add to this month's budget" ON.
  final Money additions;

  /// Fixed bills already paid (actually paid amounts).
  final Money fixedPaid;

  /// Fixed bills still to pay (planned amounts, skipped ones excluded).
  final Money fixedUpcoming;
  final Money saved;

  /// `spent` split into categories and built-in slices.
  final Map<Slice, Money> spentBySlice;

  /// Σ automatic month-end transfers in this period (part of [saved]).
  final Money monthEndLeftover;

  /// Days left after today (0 on the last day and for past periods).
  final int daysLeft;

  Money get budget => baseBudget + additions;
  Money get fixedBills => fixedPaid + fixedUpcoming;
  Money get spent => Money.sum(spentBySlice.values);
  Money get used => fixedBills + saved + spent;
  Money get remaining => budget - used;
  bool get isOverBudget => remaining.isNegative;

  DayLine get dayLine => isOverBudget
      ? DayLine.overBudget
      : daysLeft == 0
      ? DayLine.lastDay
      : DayLine.perDay;

  /// "About ₺485 a day": remaining ÷ days left, rounded **down** to whole
  /// lira. Null on the last day or when over budget [DEC-6].
  Money? get perDay => dayLine == DayLine.perDay
      ? Money.lira((remaining.kurus ~/ daysLeft) ~/ 100)
      : null;

  /// How full the hero tube is: used ÷ budget, 0–1 (can pass 1 when over).
  double get usedShare => budget.isZero ? 0 : used.kurus / budget.kurus;
}

/// Computes [PeriodFigures] for [period] on [today].
PeriodFigures computePeriodFigures(
  BudgetData data,
  BudgetPeriod period, {
  required DateTime today,
}) {
  final range = period.range;
  var additions = Money.zero;
  var saved = Money.zero;
  var monthEnd = Money.zero;
  final spent = <Slice, Money>{};

  for (final t in data.transactions) {
    if (!range.contains(t.date)) continue;
    if (t.kind == TxnKind.monthEnd) monthEnd += t.amount;
    for (final e in budgetEffectsOf(t, data)) {
      switch (e) {
        case AdditionEffect():
          additions += e.amount;
        case SavedEffect():
          saved += e.amount;
        case SpentEffect(:final slice):
          spent[slice] = (spent[slice] ?? Money.zero) + e.amount;
      }
    }
  }

  final fixed = fixedBillsIn(data, range);
  return PeriodFigures(
    period: period,
    baseBudget: period.baseBudget,
    additions: additions,
    fixedPaid: fixed.paid,
    fixedUpcoming: fixed.upcoming,
    saved: saved,
    spentBySlice: spent,
    monthEndLeftover: monthEnd,
    daysLeft: _daysLeft(today, range),
  );
}

/// fixedBills of a period: every occurrence **due** in it — paid → the
/// amount actually paid, upcoming → planned, skipped → 0 (§6.2).
({Money paid, Money upcoming}) fixedBillsIn(
  BudgetData data,
  PeriodRange range,
) {
  var paid = Money.zero;
  var upcoming = Money.zero;
  for (final o in data.occurrences) {
    if (!range.contains(o.dueDate)) continue;
    switch (o.status) {
      case OccurrenceStatus.paid:
        final payment = data.transactionsById[o.paidTransactionId];
        paid += payment?.amount ?? o.plannedAmount;
      case OccurrenceStatus.upcoming:
        upcoming += o.plannedAmount;
      case OccurrenceStatus.skipped:
        break;
    }
  }
  return (paid: paid, upcoming: upcoming);
}

int _daysLeft(DateTime today, PeriodRange range) {
  final day = dateOnly(today);
  if (!day.isBefore(range.end)) return 0; // a past period
  if (day.isBefore(range.start)) return daysBetween(range.start, range.end);
  return daysLeftInPeriod(day, range);
}
