// DATA_MODEL.md §4.4 — every designed number the demo dataset reproduces,
// computed by the budget engine. Plus edge cases from IMPLEMENTATION_PLAN
// M2 (last day, over budget, weekly window, recurring dates).

import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/budget/recurring_schedule.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

import '../../helpers/demo_budget_data.dart';
import '../../helpers/demo_expectations.dart';

void main() {
  final demo = DemoFixture.load();
  final engine = BudgetEngine(demo.data);
  final nov = engine.periodFigures(demo.november, today: demoToday);
  Money lira(int v) => Money.lira(v);

  group('From the JSON file', () {
    demoNumberTests(DemoFixture.load);
  });

  group('Wallet view (O-15)', () {
    test('Robot project spending by category: Shopping 780', () {
      final split = walletSpendByCategory(demo.data, 'w_robot');
      expect(split, [('shopping', const Money.lira(780))]);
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
