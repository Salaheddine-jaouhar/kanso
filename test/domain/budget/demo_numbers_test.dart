// DATA_MODEL.md §4.4 — every designed number the demo dataset reproduces,
// computed by the budget engine. Plus edge cases from IMPLEMENTATION_PLAN
// M2 (last day, over budget, weekly window, recurring dates).

import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/money/money_format.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/budget/recurring_schedule.dart';
import 'package:kanso/domain/budget/reports.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

import '../../helpers/demo_budget_data.dart';

void main() {
  final demo = DemoFixture.load();
  final engine = BudgetEngine(demo.data);
  final nov = engine.periodFigures(demo.november, today: demoToday);
  Money lira(int v) => Money.lira(v);

  group('Demo dataset (DATA_MODEL §4.4)', () {
    test('dashboard hero', () {
      expect(nov.budget, lira(28000));
      expect(nov.used, lira(21200));
      expect(nov.remaining, lira(6800));
      expect(nov.spent, lira(6400));
      expect(nov.saved, lira(2800));
      expect(nov.fixedPaid, lira(4000));
      expect(nov.fixedUpcoming, lira(8000));
      expect(nov.usedShare, closeTo(.757, .001));
    });

    test('budget by category: limits, near limit, not assigned', () {
      final b = engine.breakdown(nov);
      final rows = {for (final r in b.rows) r.category.id: r};
      expect(rows.keys, ['food', 'transport', 'shopping', 'health']);
      expect(rows['food']!.spent, lira(2900));
      expect(rows['transport']!.spent, lira(1500));
      expect(rows['health']!.spent, lira(1000));
      expect(rows['shopping']!.spent, lira(1000));
      expect(rows['shopping']!.state, LimitState.nearLimit);
      expect(rows['food']!.state, LimitState.normal);
      expect(b.notAssigned, lira(4100));
      expect(b.everydaySpent, lira(6400));
    });

    test('category report Food: Groceries 1.700 · Restaurants 900 · '
        'Coffee 300', () {
      final split = subcategorySplit(demo.data, 'food', demo.november.range);
      expect(split['food.groceries'], lira(1700));
      expect(split['food.restaurants'], lira(900));
      expect(split['food.coffee'], lira(300));
      expect(Money.sum(split.values), lira(2900));
    });

    test('accounts and total across accounts', () {
      expect(engine.balanceOf('main'), const Money(2148040));
      expect(engine.balanceOf('savings'), Money.zero);
      expect(engine.balanceOf('cash'), lira(1835));
      expect(engine.balanceOf('g_emergency'), lira(18500));
      expect(engine.balanceOf('g_laptop'), lira(6400));
      expect(engine.balanceOf('g_netherlands'), Money.zero);
      expect(engine.totalAcrossAccounts, const Money(4821540));
      // Wallets are not in the total.
      expect(engine.balanceOf('w_robot'), lira(4220));
    });

    test('goals: total saved 24.900 · across 2 goals · 2.800 added · '
        'about 23 months', () {
      final g = engine.goals(demo.november);
      expect(g.totalSaved, lira(24900));
      expect(g.goalsWithMoney, 2);
      expect(g.addedThisPeriod, lira(2800));
      final emergency = g.goals.firstWhere((x) => x.goal.id == 'g_emergency');
      expect(emergency.toGo, lira(41500));
      expect(emergency.monthsToGo, 23);
      final netherlands = g.goals.firstWhere(
        (x) => x.goal.id == 'g_netherlands',
      );
      expect(netherlands.monthsToGo, isNull); // nothing added: pill hidden
    });

    test('wallet Robot project: 780 used of 5.000 · 4.220 left', () {
      final w = engine.wallet('w_robot');
      expect(w.budget, lira(5000));
      expect(w.spent, lira(780));
      expect(w.remaining, lira(4220));
      // Funded from Other: the monthly budget is untouched.
      expect(nov.spentBySlice[const SystemSlice(SystemSpend.wallets)], isNull);
    });

    test('recurring: 4 paid, 4 upcoming in November', () {
      final novOcc = demo.data.occurrences
          .where((o) => demo.november.range.contains(o.dueDate))
          .toList();
      final paid = novOcc.where((o) => o.status == OccurrenceStatus.paid);
      expect(paid.map((o) => o.dueDate.day).toList()..sort(), [3, 8, 9, 12]);
      expect(novOcc.length, 8);
    });

    test('debts: Bank loan 25.200 of 42.000 · Brother 3.000 · '
        'Ahmet 1.500 · Yusuf 600 of 1.000', () {
      final loan = engine.debt(demo.debt('d1'));
      expect(loan.remaining, lira(25200));
      expect(loan.settledShare, closeTo(.4, .0001));
      expect(engine.debt(demo.debt('d2')).remaining, lira(3000));
      expect(engine.debt(demo.debt('d3')).remaining, lira(1500));
      final yusuf = engine.debt(demo.debt('d4'));
      expect(yusuf.total, lira(1000));
      expect(yusuf.remaining, lira(600));
      expect(engine.debtSums.youOwe, lira(28200));
      expect(engine.debtSums.owedToYou, lira(2100));
    });

    test('weekly donut 10–16 Nov: Fixed bills 1.000 · Transport 850 · '
        'Food 787,80 · Health 320 · Saved 1.800 (DEC-G)', () {
      final w = engine.weeklyDonutOn(demoToday);
      final m = {for (final s in w.slices) s.slice: s.amount};
      expect(m[const FixedBillsSlice()], lira(1000));
      expect(m[const CategorySlice('transport')], lira(850));
      expect(m[const CategorySlice('food')], const Money(78780));
      expect(m[const CategorySlice('health')], lira(320));
      expect(m[const SavedSlice()], lira(1800));
      // Servo motors (wallet) are not in it.
      expect(m[const CategorySlice('shopping')], isNull);
      expect(weeklyWindow(demoToday).start, DateTime(2026, 11, 10));
    });

    test('monthly donut: Σ slices = used, largest first, 56,6 %', () {
      final d = engine.monthlyDonutOf(nov);
      expect(d.used, nov.used);
      expect(Money.sum(d.slices.map((s) => s.amount)), nov.used);
      expect(d.slices.first.slice, const FixedBillsSlice());
      expect(MoneyFormat.percent(d.slices.first.amount, d.used), '56,6%');
      for (var i = 1; i < d.slices.length; i++) {
        expect(d.slices[i].amount <= d.slices[i - 1].amount, isTrue);
      }
    });

    test('closed months: Cash flow leaves out the leftover (March 20.850, '
        'October 22.150); Used tile = budget (DEC-K)', () {
      final march = engine.report(
        engine.periodFigures(demo.periodOf(3), today: demoToday),
      );
      expect(march.cashFlowUsed, lira(20850));
      expect(march.used, march.figures.budget);
      final october = engine.report(
        engine.periodFigures(demo.periodOf(10), today: demoToday),
      );
      expect(october.cashFlowUsed, lira(22150));
      expect(october.budgetLeft, Money.zero);
      // Yusuf's 400 paid back in October was added to that budget.
      expect(october.figures.budget, lira(28400));
      expect(october.addedToBudget, lira(400));
    });

    test('November report: income 28.000 from Salary', () {
      final r = engine.report(nov);
      expect(r.income, lira(28000));
      expect(r.incomeByCategory['salary'], lira(28000));
      expect(r.budgetLeft, lira(6800));
    });

    test('yearly donut: Σ budgets of 2026 periods, centre used', () {
      final y = engine.yearlyDonutOf(demo.periods, 2026, today: demoToday);
      expect(y.budgets, lira(28000 * 9 + 400));
      expect(Money.sum(y.donut.slices.map((s) => s.amount)), y.donut.used);
    });
  });

  group('Edge cases', () {
    test('last day of the period: "Last day", no per-day amount', () {
      final f = engine.periodFigures(
        demo.november,
        today: DateTime(2026, 11, 30, 10),
      );
      expect(f.daysLeft, 0);
      expect(f.dayLine, DayLine.lastDay);
      expect(f.perDay, isNull);
    });

    test('per day is rounded down to whole lira', () {
      // 6.800 ÷ 14 = 485,71 → 485.
      expect(nov.perDay, lira(485));
    });

    test('a past period has 0 days left', () {
      expect(
        engine.periodFigures(demo.periodOf(10), today: demoToday).daysLeft,
        0,
      );
    });

    test('receipt items count by their own categories', () {
      final receipt = Txn(
        id: 'r',
        kind: TxnKind.expense,
        amount: const Money(64280),
        date: demoToday,
        fromAccountId: 'main',
        items: const [
          TxnItem(
            id: 'i1',
            name: 'Milk',
            amount: Money(45290),
            categoryId: 'food.groceries',
          ),
          TxnItem(
            id: 'i2',
            name: 'Shampoo',
            amount: Money(18990),
            categoryId: 'personal_care',
          ),
        ],
      );
      final f = BudgetEngine(demo.data.withTransactions([receipt]))
          .periodFigures(demo.november, today: demoToday);
      expect(
        f.spentBySlice[const CategorySlice('personal_care')],
        const Money(18990),
      );
      expect(
        f.spentBySlice[const CategorySlice('food')],
        lira(2900) + const Money(45290),
      );
    });

    test('debt payment must be > 0 and ≤ what is left', () {
      final brother = engine.debt(demo.debt('d2'));
      expect(isValidDebtPayment(brother, lira(3000)), isTrue);
      expect(isValidDebtPayment(brother, lira(3001)), isFalse);
      expect(isValidDebtPayment(brother, Money.zero), isFalse);
    });

    test('month-end moves at most what Main holds [DERIVED]', () {
      // Spend 20.000 from Main outside November so Main is low but the
      // budget is untouched (an expense from Main in a past period).
      final drained = BudgetEngine(
        demo.data.withTransactions([
          Txn(
            id: 'x',
            kind: TxnKind.transfer,
            amount: const Money(2000000),
            date: DateTime(2026, 11, 20),
            fromAccountId: 'main',
            toAccountId: 'cash',
          ),
        ]),
      );
      final f = drained.periodFigures(
        demo.november,
        today: DateTime(2026, 12, 1),
      );
      expect(f.remaining, lira(6800));
      expect(drained.monthEnd(f)!.amount, const Money(148040));
    });
  });

  group('Recurring due dates', () {
    Recurring monthly(int day) => Recurring(
      id: 'r',
      name: 'Rent',
      amount: lira(100),
      repeat: RepeatEvery.monthly,
      dayOfMonth: day,
      categoryId: 'home',
      paidFromAccountId: 'main',
      startDate: DateTime(2026),
    );

    test('day 31 in a 30-day month → the 30th', () {
      expect(
        dueDatesInPeriod(monthly(31), periodContaining(DateTime(2026, 11), 1)),
        [DateTime(2026, 11, 30)],
      );
    });

    test('a period across two months (start day 15)', () {
      final p = periodContaining(DateTime(2026, 11, 20), 15);
      expect(dueDatesInPeriod(monthly(3), p), [DateTime(2026, 12, 3)]);
      expect(dueDatesInPeriod(monthly(20), p), [DateTime(2026, 11, 20)]);
    });

    test('weekly: one per week (4–5 a month)', () {
      final weekly = Recurring(
        id: 'w',
        name: 'Lesson',
        amount: lira(100),
        repeat: RepeatEvery.weekly,
        weekday: DateTime.monday,
        categoryId: 'education',
        paidFromAccountId: 'main',
        startDate: DateTime(2026),
      );
      final dates = dueDatesInPeriod(
        weekly,
        periodContaining(DateTime(2026, 11), 1),
      );
      expect(dates.map((d) => d.day), [2, 9, 16, 23, 30]);
    });

    test('yearly and start date', () {
      final yearly = Recurring(
        id: 'y',
        name: 'Insurance',
        amount: lira(100),
        repeat: RepeatEvery.yearly,
        dayOfMonth: 10,
        monthOfYear: 11,
        categoryId: 'bills',
        paidFromAccountId: 'main',
        startDate: DateTime(2026, 11, 12),
      );
      // 10 Nov 2026 is before the start date.
      expect(
        dueDatesInPeriod(yearly, periodContaining(DateTime(2026, 11), 1)),
        isEmpty,
      );
      expect(
        dueDatesInPeriod(yearly, periodContaining(DateTime(2027, 11), 1)),
        [DateTime(2027, 11, 10)],
      );
    });
  });
}
