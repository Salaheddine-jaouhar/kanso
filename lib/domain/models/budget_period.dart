import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';

/// One budget period as stored (DATA_MODEL §2.3).
class BudgetPeriod {
  const BudgetPeriod({
    required this.id,
    required this.range,
    required this.baseBudget,
    this.monthEndDone = false,
    this.newMonthCardShown = false,
  });

  final String id;

  /// Start (inclusive) and end (exclusive).
  final PeriodRange range;

  /// The number the user set for this period.
  final Money baseBudget;

  /// Month-end has run for this period (idempotency, FINANCIAL_LOGIC §9).
  final bool monthEndDone;
  final bool newMonthCardShown;

  BudgetPeriod copyWith({
    Money? baseBudget,
    bool? monthEndDone,
    bool? newMonthCardShown,
  }) => BudgetPeriod(
    id: id,
    range: range,
    baseBudget: baseBudget ?? this.baseBudget,
    monthEndDone: monthEndDone ?? this.monthEndDone,
    newMonthCardShown: newMonthCardShown ?? this.newMonthCardShown,
  );
}
