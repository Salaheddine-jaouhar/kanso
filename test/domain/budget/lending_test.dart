// Lending (feedback 25 Nov 2026, approved by Salaheddine): the account
// decides the budget effect, exactly like Savings ↔ Main transfers
// (FINANCIAL_LOGIC §7.3, §7.6). Scenarios A–F = T28–T33, plus T34.
//
// Start: Main 10.000, Savings 20.000, monthly budget 8.000 (periods start
// on the 1st), nothing spent.
import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/budget/debt_math.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/debt.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

Money lira(int v) => Money.lira(v);

final BudgetPeriod nov = BudgetPeriod(
  id: 'nov',
  range: periodContaining(DateTime(2026, 11, 10), 1),
  baseBudget: lira(8000),
);
final BudgetPeriod dec = BudgetPeriod(
  id: 'dec',
  range: periodContaining(DateTime(2026, 12, 10), 1),
  baseBudget: lira(8000),
);

const List<Account> accounts = [
  Account(id: 'main', type: AccountType.main, name: 'Main', icon: 'bank'),
  Account(id: 'cash', type: AccountType.cash, name: 'Cash', icon: 'cash'),
  Account(
    id: 'savings',
    type: AccountType.savings,
    name: 'Savings',
    icon: 'savingsJar',
  ),
  Account(id: 'other', type: AccountType.other, name: 'Other', icon: 'more'),
];

Debt loan(String id, String person, {int day = 1}) => Debt(
  id: id,
  kind: DebtKind.owed,
  person: person,
  icon: 'person',
  createdAt: DateTime(2026, 11, day),
);

var _n = 0;
Txn txn(
  TxnKind kind,
  int amount,
  DateTime date, {
  String? from,
  String? to,
  String? debtId,
  bool? countInBudget,
}) => Txn(
  id: 't${_n++}',
  kind: kind,
  amount: lira(amount),
  date: date,
  fromAccountId: from,
  toAccountId: to,
  debtId: debtId,
  countInBudget: countInBudget,
);

/// Lend from [from]: what the Add screen's "Lend" saves.
Txn lend(int amount, DateTime date, String from, {String debt = 'd1'}) =>
    txn(TxnKind.lend, amount, date, from: from, debtId: debt);

/// Money back into [to]; the "Add to this month's budget" switch is ON by
/// default for Main / Cash (same as Savings → Main).
Txn back(int amount, DateTime date, String to, {String debt = 'd1'}) => txn(
  TxnKind.debtReceive,
  amount,
  date,
  to: to,
  debtId: debt,
  countInBudget: to == 'main' || to == 'cash' ? true : null,
);

BudgetEngine engine(List<Txn> moves, {List<Debt>? debts}) => BudgetEngine(
  BudgetData(
    accounts: accounts,
    categories: const [],
    transactions: [
      txn(TxnKind.openingBalance, 10000, DateTime(2026, 11, 1), to: 'main'),
      txn(TxnKind.openingBalance, 20000, DateTime(2026, 11, 1), to: 'savings'),
      ...moves,
    ],
    debts: debts ?? [loan('d1', 'Ahmet')],
  ),
);

PeriodFigures figures(BudgetEngine e, BudgetPeriod p) =>
    e.periodFigures(p, today: p.range.start.add(const Duration(days: 9)));

void main() {
  test('start: remaining 8.000', () {
    expect(figures(engine(const []), nov).remaining, lira(8000));
  });

  test('T28 (A) lend 1.500 from Main, repaid into Main the same month: '
      'remaining nets to 8.000; Income unchanged', () {
    final lent = engine([lend(1500, DateTime(2026, 11, 5), 'main')]);
    expect(figures(lent, nov).remaining, lira(6500));

    final e = engine([
      lend(1500, DateTime(2026, 11, 5), 'main'),
      back(1500, DateTime(2026, 11, 20), 'main'),
    ]);
    final f = figures(e, nov);
    expect(f.remaining, lira(8000));
    expect(e.report(f).income, Money.zero);
    expect(e.balanceOf('main'), lira(10000));
  });

  test('T29 (B) lend 1.500 from Main on 28 Nov, repaid 3 Dec into Main: '
      'Nov −1.500, Dec +1.500 available', () {
    final e = engine([
      lend(1500, DateTime(2026, 11, 28), 'main'),
      back(1500, DateTime(2026, 12, 3), 'main'),
    ]);
    expect(figures(e, nov).remaining, lira(6500));
    final d = figures(e, dec);
    expect(d.budget, lira(9500));
    expect(d.remaining, lira(9500));
    expect(e.report(d).income, Money.zero);
  });

  test('T30 (C) lend 2.000 from Savings: budget untouched; repaid into '
      'Main: available +2.000, Savings stays 18.000', () {
    final lent = engine([lend(2000, DateTime(2026, 11, 5), 'savings')]);
    expect(figures(lent, nov).remaining, lira(8000));

    final e = engine([
      lend(2000, DateTime(2026, 11, 5), 'savings'),
      back(2000, DateTime(2026, 11, 12), 'main'),
    ]);
    expect(figures(e, nov).remaining, lira(10000));
    expect(e.balanceOf('savings'), lira(18000));
    expect(e.balanceOf('main'), lira(12000));
  });

  test('T31 (D) lend from Savings, repaid into Savings: the budget never '
      'changes', () {
    final e = engine([
      lend(2000, DateTime(2026, 11, 5), 'savings'),
      back(2000, DateTime(2026, 11, 12), 'savings'),
    ]);
    final f = figures(e, nov);
    expect(f.remaining, lira(8000));
    expect(f.budget, lira(8000));
    expect(e.balanceOf('savings'), lira(20000));
  });

  test('T32 (E) lend 1.500 from Main, repaid into Savings: the spending '
      'stays, Savings +1.500, budget not restored', () {
    final e = engine([
      lend(1500, DateTime(2026, 11, 5), 'main'),
      back(1500, DateTime(2026, 11, 12), 'savings'),
    ]);
    final f = figures(e, nov);
    expect(f.spent, lira(1500));
    expect(f.budget, lira(8000));
    expect(f.remaining, lira(6500));
    expect(e.balanceOf('savings'), lira(21500));
  });

  test('T33 (F) part payments 500 + 1.000 on a 1.500 loan: owed '
      '1.500 → 1.000 → 0', () {
    final l = lend(1500, DateTime(2026, 11, 5), 'main');
    final p1 = back(500, DateTime(2026, 11, 8), 'main');
    final p2 = back(1000, DateTime(2026, 11, 12), 'main');
    Money owed(List<Txn> t) => engine(t).debtSums.owedToYou;
    expect(owed([l]), lira(1500));
    expect(owed([l, p1]), lira(1000));
    expect(owed([l, p1, p2]), Money.zero);
  });

  test('T33 per person: two loans to Ahmet add up; names match without '
      'case or spaces; paid-off loans drop out', () {
    final debts = [
      loan('d1', 'Ahmet', day: 1),
      loan('d2', 'Yusuf', day: 2),
      loan('d3', ' ahmet ', day: 3),
      loan('d4', 'Ayşe', day: 4),
    ];
    final e = engine([
      lend(1500, DateTime(2026, 11, 5), 'main'),
      lend(400, DateTime(2026, 11, 5), 'main', debt: 'd2'),
      lend(500, DateTime(2026, 11, 6), 'savings', debt: 'd3'),
      lend(300, DateTime(2026, 11, 6), 'main', debt: 'd4'),
      back(300, DateTime(2026, 11, 9), 'main', debt: 'd4'),
    ], debts: debts);
    final people = owedByPerson(e.data);
    expect([for (final p in people) p.person], ['Ahmet', 'Yusuf']);
    expect(people.first.remaining, lira(2000));
    expect(people.first.loans, 2);
    expect(e.debtSums.owedToYou, lira(2400));
  });

  test('T34 money back is never Income: not in the report income, even '
      'when it raises the budget', () {
    final e = engine([
      lend(1500, DateTime(2026, 11, 5), 'main'),
      back(1500, DateTime(2026, 11, 20), 'main'),
      txn(
        TxnKind.income,
        300,
        DateTime(2026, 11, 21),
        to: 'main',
        countInBudget: true,
      ),
    ]);
    final r = e.report(figures(e, nov));
    expect(r.income, lira(300));
    // "Added to budget" lists the money back; income is its own line.
    expect(r.addedToBudget, lira(1500));
  });
}
