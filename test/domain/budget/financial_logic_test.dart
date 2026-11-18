// FINANCIAL_LOGIC.md §14 — one test per row (T1–T27), on the demo data:
// budget 28.000 · fixed 12.000 (4.000 paid) · saved 2.800 · spent 6.400.
// Each test adds the action's transaction(s) to a copy of the demo data
// and checks the engine's numbers.

import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/money/money_format.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

import '../../helpers/demo_budget_data.dart';

void main() {
  final demo = DemoFixture.load();
  final nov = demo.november;

  Money lira(int v) => Money.lira(v);
  var seq = 0;

  /// A new transaction dated "today" (16 Nov, 20:15) unless [date] given.
  Txn tx(
    TxnKind kind,
    int amountLira, {
    String? from,
    String? to,
    String? category,
    bool? countInBudget,
    String? occurrenceId,
    String? debtId,
    DateTime? date,
  }) => Txn(
    id: 'test_${seq++}',
    kind: kind,
    amount: lira(amountLira),
    date: date ?? demoToday,
    fromAccountId: from,
    toAccountId: to,
    categoryId: category,
    countInBudget: countInBudget,
    occurrenceId: occurrenceId,
    debtId: debtId,
  );

  BudgetEngine engineWith(List<Txn> extra) =>
      BudgetEngine(demo.data.withTransactions(extra));

  PeriodFigures novFigures(BudgetEngine e) =>
      e.periodFigures(nov, today: demoToday);

  final base = BudgetEngine(demo.data);
  final start = novFigures(base);

  test('T1 initial: used 21.200 · remaining 6.800 · per day 485 · '
      'total across accounts 48.215', () {
    expect(start.budget, lira(28000));
    expect(start.fixedBills, lira(12000));
    expect(start.fixedPaid, lira(4000));
    expect(start.saved, lira(2800));
    expect(start.spent, lira(6400));
    expect(start.used, lira(21200));
    expect(start.remaining, lira(6800));
    expect(start.daysLeft, 14);
    expect(start.dayLine, DayLine.perDay);
    expect(start.perDay, lira(485));
    expect(base.totalAcrossAccounts, const Money(4821540)); // ₺48.215,40
  });

  test('T2 expense ₺500 Food from Main: spent 6.900 · remaining 6.300 · '
      'Main −500', () {
    final e = engineWith([
      tx(TxnKind.expense, 500, from: 'main', category: 'food.groceries'),
    ]);
    final f = novFigures(e);
    expect(f.spent, lira(6900));
    expect(f.remaining, lira(6300));
    expect(f.spentBySlice[const CategorySlice('food')], lira(3400));
    expect(e.balanceOf('main'), base.balanceOf('main') - lira(500));
  });

  test('T3 expense ₺500 Food from Cash: same budget effect · Cash −500', () {
    final e = engineWith([
      tx(TxnKind.expense, 500, from: 'cash', category: 'food'),
    ]);
    final f = novFigures(e);
    expect(f.spent, lira(6900));
    expect(f.remaining, lira(6300));
    expect(e.balanceOf('cash'), base.balanceOf('cash') - lira(500));
  });

  test('T4 expense ₺4.000 from Savings: remaining unchanged · '
      'Savings −4.000 (DEC-C)', () {
    final e = engineWith([
      tx(TxnKind.expense, 4000, from: 'savings', category: 'home'),
    ]);
    expect(novFigures(e).remaining, lira(6800));
    expect(e.balanceOf('savings'), base.balanceOf('savings') - lira(4000));
  });

  test('T5 expense ₺300 from Robot project: monthly unchanged · '
      'wallet remaining 3.920', () {
    final e = engineWith([
      tx(TxnKind.expense, 300, from: 'w_robot', category: 'shopping.parts'),
    ]);
    expect(novFigures(e).remaining, lira(6800));
    expect(e.wallet('w_robot').remaining, lira(3920));
  });

  /// Marks November's Loan (r5) as paid with [amountLira].
  BudgetEngine payLoan(int amountLira) {
    final occ = demo.novemberOccurrence('r5');
    final payment = tx(
      TxnKind.expense,
      amountLira,
      from: 'main',
      category: 'bills.loan',
      occurrenceId: occ.id,
      debtId: 'd1',
    );
    return BudgetEngine(
      demo.data.withTransactions([payment]).withOccurrences([
        occ.copyWith(
          status: OccurrenceStatus.paid,
          paidTransactionId: payment.id,
        ),
      ]),
    );
  }

  test('T6 mark "Loan" paid ₺2.100: fixedBills 12.000 · paid 6.100 · '
      'upcoming 5.900 · remaining 6.800', () {
    final e = payLoan(2100);
    final f = novFigures(e);
    expect(f.fixedBills, lira(12000));
    expect(f.fixedPaid, lira(6100));
    expect(f.fixedUpcoming, lira(5900));
    expect(f.remaining, lira(6800));
    // Not counted twice: spent is unchanged.
    expect(f.spent, lira(6400));
    // The installment also lowers the bank loan.
    expect(e.debt(demo.debt('d1')).remaining, lira(25200 - 2100));
  });

  test('T7 mark "Loan" paid with amount edited to ₺2.300: '
      'fixedBills 12.200 · remaining 6.600', () {
    final f = novFigures(payLoan(2300));
    expect(f.fixedBills, lira(12200));
    expect(f.remaining, lira(6600));
  });

  test('T8 skip "Netflix" this month: fixedBills 11.550 · '
      'remaining 7.250', () {
    final occ = demo.novemberOccurrence('r7');
    final e = BudgetEngine(
      demo.data.withOccurrences([
        occ.copyWith(status: OccurrenceStatus.skipped),
      ]),
    );
    final f = novFigures(e);
    expect(f.fixedBills, lira(11550));
    expect(f.remaining, lira(7250));
  });

  test('T9 transfer Main → Emergency fund ₺1.800: saved 4.600 · '
      'remaining 5.000', () {
    final f = novFigures(
      engineWith([tx(TxnKind.transfer, 1800, from: 'main', to: 'g_emergency')]),
    );
    expect(f.saved, lira(4600));
    expect(f.remaining, lira(5000));
  });

  test('T10 transfer Robot project → Main ₺1.200, switch ON: '
      'budget 29.200 · remaining 8.000', () {
    final f = novFigures(
      engineWith([
        tx(
          TxnKind.transfer,
          1200,
          from: 'w_robot',
          to: 'main',
          countInBudget: true,
        ),
      ]),
    );
    expect(f.budget, lira(29200));
    expect(f.remaining, lira(8000));
  });

  test('T11 same, switch OFF: budget 28.000 · remaining 6.800 · '
      'Main +1.200', () {
    final e = engineWith([
      tx(
        TxnKind.transfer,
        1200,
        from: 'w_robot',
        to: 'main',
        countInBudget: false,
      ),
    ]);
    final f = novFigures(e);
    expect(f.budget, lira(28000));
    expect(f.remaining, lira(6800));
    expect(e.balanceOf('main'), base.balanceOf('main') + lira(1200));
  });

  test('T12 transfer Main → Other ₺500: spent 6.900 in "Sent out"', () {
    final f = novFigures(
      engineWith([tx(TxnKind.transfer, 500, from: 'main', to: 'other')]),
    );
    expect(f.spent, lira(6900));
    expect(f.spentBySlice[const SystemSlice(SystemSpend.sentOut)], lira(500));
  });

  test('T13 pay back Brother ₺1.000 from Main: spent 7.400 in '
      '"Debt payments" · remaining 5.800 · debt 2.000', () {
    final e = engineWith([
      tx(TxnKind.debtPay, 1000, from: 'main', debtId: 'd2'),
    ]);
    final f = novFigures(e);
    expect(f.spent, lira(7400));
    expect(
      f.spentBySlice[const SystemSlice(SystemSpend.debtPayments)],
      lira(1000),
    );
    expect(f.remaining, lira(5800));
    expect(e.debt(demo.debt('d2')).remaining, lira(2000));
  });

  test('T14 pay back Brother ₺1.000 from Savings: remaining 6.800 · '
      'debt 2.000', () {
    final e = engineWith([
      tx(TxnKind.debtPay, 1000, from: 'savings', debtId: 'd2'),
    ]);
    expect(novFigures(e).remaining, lira(6800));
    expect(e.debt(demo.debt('d2')).remaining, lira(2000));
  });

  final lendAhmet = tx(TxnKind.lend, 1500, from: 'main', debtId: 'd3');

  test('T15 lend Ahmet ₺1.500 from Main: spent 7.900 in "Sent out" · '
      'remaining 5.300 (DEC-B)', () {
    final f = novFigures(engineWith([lendAhmet]));
    expect(f.spent, lira(7900));
    expect(f.spentBySlice[const SystemSlice(SystemSpend.sentOut)], lira(1500));
    expect(f.remaining, lira(5300));
  });

  test('T16 Ahmet pays back ₺1.500 into Main, switch ON (after T15): '
      'budget 29.500 · remaining 6.800', () {
    final f = novFigures(
      engineWith([
        lendAhmet,
        tx(
          TxnKind.debtReceive,
          1500,
          to: 'main',
          debtId: 'd3',
          countInBudget: true,
        ),
      ]),
    );
    expect(f.budget, lira(29500));
    expect(f.remaining, lira(6800));
  });

  test('T17 income Salary ₺28.000 into Main (switch OFF by default): '
      'budget unchanged · Main +28.000 · Reports income +28.000', () {
    final e = engineWith([
      tx(
        TxnKind.income,
        28000,
        to: 'main',
        category: 'salary',
        countInBudget: false,
      ),
    ]);
    final f = novFigures(e);
    expect(f.budget, lira(28000));
    expect(e.balanceOf('main'), base.balanceOf('main') + lira(28000));
    expect(e.report(f).income, base.report(start).income + lira(28000));
  });

  test('T18 income Sales ₺3.000 into Main, switch ON: budget 31.000', () {
    final f = novFigures(
      engineWith([
        tx(
          TxnKind.income,
          3000,
          to: 'main',
          category: 'sales',
          countInBudget: true,
        ),
      ]),
    );
    expect(f.budget, lira(31000));
  });

  test('T19 Main → Cash ₺1.000: nothing changes in the budget', () {
    final e = engineWith([
      tx(TxnKind.transfer, 1000, from: 'main', to: 'cash'),
    ]);
    final f = novFigures(e);
    expect(f.budget, start.budget);
    expect(f.used, start.used);
    expect(f.remaining, start.remaining);
    expect(e.balanceOf('cash'), base.balanceOf('cash') + lira(1000));
  });

  final overspend = tx(
    TxnKind.expense,
    8050,
    from: 'main',
    category: 'shopping',
  );

  test('T20 spend so used = 29.250: remaining −1.250 · over-budget state · '
      '"Over by ₺1.250"', () {
    final f = novFigures(engineWith([overspend]));
    expect(f.used, lira(29250));
    expect(f.remaining, lira(-1250));
    expect(f.isOverBudget, isTrue);
    expect(f.dayLine, DayLine.overBudget);
    expect(f.perDay, isNull);
    expect(MoneyFormat.whole(f.remaining.abs()), '₺1.250');
  });

  // Month-end runs on the first app start after the period: 1 Dec.
  final dec1 = DateTime(2026, 12, 1, 9);

  test('T21 month-end with remaining 6.800: transfer Main → Savings 6.800 '
      '"Month-end leftover" · new period fresh', () {
    final f = base.periodFigures(nov, today: dec1);
    final plan = base.monthEnd(f)!;
    expect(plan.amount, lira(6800));
    expect(plan.date, DateTime(2026, 11, 30, 23, 59));

    final after = BudgetEngine(
      demo.data.withTransactions([
        Txn(
          id: 'me_nov',
          kind: TxnKind.monthEnd,
          amount: plan.amount,
          date: plan.date,
          fromAccountId: 'main',
          toAccountId: 'savings',
          note: 'Month-end leftover',
          isSystem: true,
        ),
      ]),
    );
    final closed = after.periodFigures(nov, today: dec1);
    expect(closed.remaining, Money.zero);
    expect(closed.saved, lira(2800 + 6800));
    expect(after.balanceOf('savings'), base.balanceOf('savings') + lira(6800));
    // Idempotent: running month-end again moves nothing.
    expect(after.monthEnd(closed), isNull);
    // …and a period already flagged as done is skipped too.
    final flagged = base.periodFigures(
      nov.copyWith(monthEndDone: true),
      today: dec1,
    );
    expect(base.monthEnd(flagged), isNull);

    // December starts fresh: its own budget, nothing carried over.
    final december = BudgetPeriod(
      id: 'p_2026-12',
      range: nextPeriod(nov.range, 1),
      baseBudget: lira(28000),
    );
    final d = after.periodFigures(december, today: dec1);
    expect(d.budget, lira(28000));
    expect(d.additions, Money.zero);
    expect(d.saved, Money.zero);
    expect(d.spent, Money.zero);
  });

  test('T22 month-end with remaining −1.250: nothing moves · '
      'Savings unchanged', () {
    final e = engineWith([overspend]);
    final f = e.periodFigures(nov, today: dec1);
    expect(f.remaining, lira(-1250));
    expect(e.monthEnd(f), isNull);
    expect(e.balanceOf('savings'), base.balanceOf('savings'));
  });

  test('T23 category limits 4.500 + 2.000 + 1.500 + 1.100: '
      'notAssigned 4.100', () {
    final b = base.breakdown(start);
    expect(b.limitsTotal, lira(4500 + 2000 + 1500 + 1100));
    expect(b.reserved, lira(14800));
    expect(b.everydayPool, lira(13200));
    expect(b.notAssigned, lira(4100));
    expect(b.isOverAssigned, isFalse);
  });

  test('T24 monthStartDay 31 in February: period starts Feb 28 (or 29)', () {
    expect(
      periodContaining(DateTime(2026, 2, 28), 31).start,
      DateTime(2026, 2, 28),
    );
    expect(
      periodContaining(DateTime(2028, 3, 1), 31).start,
      DateTime(2028, 2, 29),
    );
  });

  test('T25 wallet "Move money out" more than remaining: rejected', () {
    final w = base.wallet('w_robot');
    expect(w.remaining, lira(4220));
    expect(canMoveOutOfWallet(w, lira(5000)), isFalse);
    expect(canMoveOutOfWallet(w, lira(4220)), isTrue);
    expect(canMoveOutOfWallet(w, Money.zero), isFalse);
  });

  test('T26 new wallet ₺5.000 taken from Main: spent 11.400 '
      '("Wallets" 5.000) · remaining 1.800', () {
    final e = engineWith([
      tx(TxnKind.transfer, 5000, from: 'main', to: 'w_robot'),
    ]);
    final f = novFigures(e);
    expect(f.spent, lira(11400));
    expect(f.spentBySlice[const SystemSlice(SystemSpend.wallets)], lira(5000));
    expect(f.remaining, lira(1800));
    expect(e.wallet('w_robot').budget, lira(10000));
  });

  test('T27 closed period with month-end leftover 6.800: Cash flow Used '
      '21.200 · Reports Used tile 28.000 (DEC-K)', () {
    final after = BudgetEngine(
      demo.data.withTransactions([
        Txn(
          id: 'me_nov',
          kind: TxnKind.monthEnd,
          amount: lira(6800),
          date: DateTime(2026, 11, 30, 23, 59),
          fromAccountId: 'main',
          toAccountId: 'savings',
          isSystem: true,
        ),
      ]),
    );
    final report = after.report(after.periodFigures(nov, today: dec1));
    expect(report.cashFlowUsed, lira(21200));
    expect(report.used, lira(28000));
    expect(report.budgetLeft, Money.zero);
  });
}
