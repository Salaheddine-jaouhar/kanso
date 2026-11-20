// DATA_MODEL.md §4.4 — every designed number the demo dataset must
// reproduce. Shared by two test files:
// - test/domain/budget/demo_numbers_test.dart (JSON → engine)
// - test/data/demo_seeder_test.dart (JSON → demo database → engine)
// so the database is proven to give exactly the same numbers.

import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/money/money_format.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/budget/reports.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:test/test.dart';

import 'demo_budget_data.dart';

/// Defines the §4.4 tests. [load] is called inside each test, so the
/// fixture may be built in a `setUpAll`.
void demoNumberTests(DemoFixture Function() load) {
  late DemoFixture demo;
  late BudgetEngine engine;
  late PeriodFigures nov;
  Money lira(int v) => Money.lira(v);

  setUpAll(() {
    demo = load();
    engine = BudgetEngine(demo.data);
    nov = engine.periodFigures(demo.november, today: demoToday);
  });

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

    test('Cash flow Jun–Nov: November in progress, every finished month '
        'used less than its income', () {
      final i = demo.periods.length - 1;
      final bars = cashFlowBars(demo.data, demo.periods, i, today: demoToday);
      expect(bars.map((b) => b.period.range.start.month), [6, 7, 8, 9, 10, 11]);
      expect(bars.last.inProgress, isTrue);
      expect(bars.where((b) => b.inProgress), hasLength(1));
      expect(bars.last.values, [lira(28000), lira(21200)]);
      expect(bars[4].values[1], lira(22150)); // October, leftover left out
      final t = cashFlowTrend(bars);
      expect(t.trend, CashFlowTrend.lessEveryMonth);
      expect(t.finishedCount, 5);
      // March is the first period: its chart starts there.
      expect(
        cashFlowBars(demo.data, demo.periods, 0, today: demoToday),
        hasLength(1),
      );
    });

    test('Food by month: November 2.900 in progress', () {
      final i = demo.periods.length - 1;
      final bars = categoryBars(
        demo.data,
        demo.periods,
        i,
        'food',
        today: demoToday,
      );
      expect(bars, hasLength(6));
      expect(bars.last.values.single, lira(2900));
      expect(bars.last.inProgress, isTrue);
    });

    test('yearly donut: Σ budgets of 2026 periods, centre used', () {
      final y = engine.yearlyDonutOf(demo.periods, 2026, today: demoToday);
      expect(y.budgets, lira(28000 * 9 + 400));
      expect(Money.sum(y.donut.slices.map((s) => s.amount)), y.donut.used);
    });
  });
}
