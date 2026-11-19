// S59–S66 Debts on the demo: FINANCIAL_LOGIC T13–T16 through the screens.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/budget_data_repository.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/models/debt.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:kanso/features/debts/debt_detail_screen.dart';
import 'package:kanso/features/debts/debts_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<TestApp> openDemoAt(WidgetTester tester, String location) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    unawaited(
      GoRouter.of(tester.element(find.byType(DashboardScreen))).push(location),
    );
    await TestApp.settle(tester);
    return app;
  }

  Finder inList(String text) =>
      find.descendant(of: find.byType(DebtsScreen), matching: find.text(text));
  Finder inDetail(String text) => find.descendant(
    of: find.byType(DebtDetailScreen),
    matching: find.text(text),
  );

  Future<(PeriodFigures, Map<String, DebtFigures>)> state(
    TestApp app,
    WidgetTester tester,
  ) async {
    late PeriodFigures f;
    late Map<String, DebtFigures> debts;
    await tester.runAsync(() async {
      final db = app.databases[AppMode.demo]!;
      final data = await BudgetDataRepository(db).load();
      final periods = await PeriodsRepository(db).getAll();
      final engine = BudgetEngine(data);
      f = engine.periodFigures(
        periods.last,
        today: DateTime(2026, 11, 16, 20, 15),
      );
      debts = {for (final d in data.debts) d.person: engine.debt(d)};
    });
    return (f, debts);
  }

  testWidgets('I owe and Owed to me lists', (tester) async {
    await openDemoAt(tester, '/debts');
    expect(inList('YOU OWE'), findsOneWidget);
    expect(inList('₺28.200'), findsOneWidget);
    expect(inList('2 debts'), findsOneWidget);
    expect(inList('Next payment ₺2.100 · 18 Nov'), findsOneWidget);
    expect(inList('₺25.200'), findsOneWidget);
    expect(inList('12 payments left · ₺2.100 a month'), findsOneWidget);
    expect(inList('40% paid'), findsOneWidget);
    expect(inList('Personal · no due date'), findsOneWidget);

    await TestApp.tap(tester, inList('Owed to me'));
    expect(inList('OWED TO YOU'), findsOneWidget);
    expect(inList('₺2.100'), findsOneWidget);
    expect(inList('2 people'), findsOneWidget);
    expect(inList('Expected back ₺1.500 · 30 Nov'), findsOneWidget);
    expect(inList('40% received'), findsOneWidget);
  });

  testWidgets('Bank loan detail: payments left, last month, linked note', (
    tester,
  ) async {
    await openDemoAt(tester, '/debts/d1');
    expect(inDetail('Still to pay'), findsOneWidget);
    expect(inDetail('₺16.800 paid'), findsOneWidget);
    expect(inDetail('12 payments left · last one Oct 2027'), findsOneWidget);
    expect(
      inDetail(
        'Linked to your Loan recurring payment. Paying it there also '
        'updates this debt.',
      ),
      findsOneWidget,
    );
    expect(inDetail('Installment paid'), findsWidgets);
  });

  testWidgets('T13: pay back Brother ₺1.000 from Main — Debt payments, '
      'remaining 5.800', (tester) async {
    final app = await openDemoAt(tester, '/debts/d2');
    await TestApp.tap(tester, find.text('Record payment'));
    expect(find.text('Pay back Brother'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '1000');
    await TestApp.settle(tester, rounds: 3);
    expect(
      find.text(
        'Counts against this month\'s budget: your remaining goes from '
        '₺6.800 to ₺5.800.',
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Confirm payment'));
    final (f, debts) = await state(app, tester);
    expect(f.remaining, const Money.lira(5800));
    expect(debts['Brother']!.remaining, const Money.lira(2000));
  });

  testWidgets('T14: pay back Brother from Savings — no budget change', (
    tester,
  ) async {
    final app = await openDemoAt(tester, '/debts/d2');
    await TestApp.tap(tester, find.text('Record payment'));
    await tester.enterText(find.byType(TextField).last, '1000');
    await TestApp.tap(tester, find.text('Main bank').last);
    await TestApp.tap(tester, find.text('Savings').last);
    expect(
      find.text('Only reduces the debt. Your budget doesn\'t change.'),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Confirm payment'));
    final (f, debts) = await state(app, tester);
    expect(f.remaining, const Money.lira(6800));
    expect(debts['Brother']!.remaining, const Money.lira(2000));
  });

  testWidgets('a payment above what is left is refused', (tester) async {
    await openDemoAt(tester, '/debts/d2');
    await TestApp.tap(tester, find.text('Record payment'));
    await tester.enterText(find.byType(TextField).last, '5000');
    await TestApp.settle(tester, rounds: 3);
    expect(find.text('That\'s more than what is left.'), findsOneWidget);
  });

  testWidgets('T15: lend ₺500 from Main → Sent out, remaining 6.300', (
    tester,
  ) async {
    final app = await openDemoAt(tester, '/debts?tab=owed');
    await TestApp.tap(tester, find.text('Add money I lent'));
    expect(find.text('Amount lent'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Ali');
    await tester.enterText(find.byType(TextField).at(1), '500');
    await TestApp.tap(tester, find.text('Save debt'));
    expect(inDetail('To get back'), findsWidgets);
    final (f, debts) = await state(app, tester);
    expect(f.remaining, const Money.lira(6300));
    expect(debts['Ali']!.remaining, const Money.lira(500));
  });

  testWidgets('T16: Ahmet pays back ₺1.500 into Main with the switch on — '
      'budget 29.500, paid off', (tester) async {
    final app = await openDemoAt(tester, '/debts/d3');
    await TestApp.tap(tester, find.text('Record payment'));
    expect(find.text('Money back from Ahmet'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '1500');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Confirm payment'));
    expect(inDetail('Paid off'), findsOneWidget);
    final (f, debts) = await state(app, tester);
    expect(f.budget, const Money.lira(29500));
    expect(debts['Ahmet']!.isSettled, isTrue);
  });

  testWidgets('new loan with monthly installments makes a recurring payment', (
    tester,
  ) async {
    final app = await openDemoAt(tester, '/debts');
    await TestApp.tap(tester, find.text('Add debt'));
    await tester.enterText(find.byType(TextField).first, 'Car loan');
    await tester.enterText(find.byType(TextField).at(1), '12000');
    await TestApp.tap(tester, find.text('Monthly installments'));
    await tester.enterText(find.byType(TextField).at(2), '1000');
    await TestApp.tap(tester, find.text('20').last);
    await TestApp.tap(tester, find.text('Save debt'));
    expect(inDetail('12 payments left · last one Oct 2027'), findsOneWidget);
    await tester.runAsync(() async {
      final data = await BudgetDataRepository(app.databases[AppMode.demo]!)
          .load();
      final loan = data.debts.singleWhere((d) => d.person == 'Car loan');
      expect(loan.kind, DebtKind.owe);
      final r = data.recurring.singleWhere((r) => r.id == loan.recurringId);
      expect(r.amount, const Money.lira(1000));
      expect(r.dayOfMonth, 20);
      expect(r.debtId, loan.id);
    });
  });
}
