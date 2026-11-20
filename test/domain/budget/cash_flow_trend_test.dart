import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/budget/reports.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:test/test.dart';

HistoryBar _bar(int month, int income, int used, {bool now = false}) =>
    HistoryBar(
      period: BudgetPeriod(
        id: 'p$month',
        range: PeriodRange(DateTime(2026, month), DateTime(2026, month + 1)),
        baseBudget: Money.zero,
      ),
      inProgress: now,
      values: [Money(income * 100), Money(used * 100)],
    );

void main() {
  test('every finished month under income → lessEveryMonth', () {
    final t = cashFlowTrend([
      _bar(9, 10, 9),
      _bar(10, 10, 5),
      _bar(11, 0, 99, now: true),
    ]);
    expect(t.trend, CashFlowTrend.lessEveryMonth);
    expect(t.finishedCount, 2);
  });

  test('no finished month under income → neverLess', () {
    expect(
      cashFlowTrend([_bar(9, 10, 10), _bar(10, 0, 5)]).trend,
      CashFlowTrend.neverLess,
    );
  });

  test('some months under → mixed, with N of M', () {
    final t = cashFlowTrend([_bar(8, 10, 5), _bar(9, 10, 12), _bar(10, 10, 1)]);
    expect(t.trend, CashFlowTrend.mixed);
    expect(t.lessCount, 2);
    expect(t.finishedCount, 3);
  });

  test('only the current month → noFinishedMonth', () {
    expect(
      cashFlowTrend([_bar(11, 10, 5, now: true)]).trend,
      CashFlowTrend.noFinishedMonth,
    );
  });
}
