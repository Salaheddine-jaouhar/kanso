import 'dart:async';

// S11–S16 through the real screen on the demo data: each kind of
// transaction is saved and the dashboard shows the numbers that
// FINANCIAL_LOGIC §7 / T2–T12 predict (starting from DATA_MODEL §4.4:
// budget 28.000 · used 21.200 · remaining 6.800).
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<TestApp> openDemo(WidgetTester tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    return app;
  }

  Future<void> go(WidgetTester tester, String location) async {
    unawaited(
      GoRouter.of(tester.element(find.byType(DashboardScreen))).push(location),
    );
    await TestApp.settle(tester);
  }

  Future<void> amount(WidgetTester tester, String digits) async {
    await tester.enterText(find.byType(TextField).first, digits);
    await TestApp.settle(tester, rounds: 5);
  }

  Future<Txn> lastSaved(TestApp app, WidgetTester tester) async {
    late Txn t;
    await tester.runAsync(() async {
      final all = await TransactionsRepository(app.databases[AppMode.demo]!)
          .getAll();
      t = all.reduce((a, b) => a.date.isAfter(b.date) ? a : b);
    });
    return t;
  }

  testWidgets('+ opens Add Expense: Food and Main bank preselected, '
      'button off until an amount is typed', (tester) async {
    await openDemo(tester);
    await TestApp.tap(tester, find.bySemanticsLabel('Add transaction'));
    expect(find.text('Add Transaction'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Main bank'), findsOneWidget);
    expect(find.text('₺21.480'), findsOneWidget);
    expect(find.text('Tap to enter amount'), findsOneWidget);
    expect(find.text('Add Expense'), findsOneWidget);
  });

  testWidgets('expense ₺100 Food from Main: Spent +100, remaining 6.700 '
      '(T2)', (tester) async {
    final app = await openDemo(tester);
    await go(tester, '/add?type=expense');
    await amount(tester, '100');
    expect(find.text('Tap to change amount'), findsOneWidget);
    await TestApp.tap(tester, find.text('Add Expense'));

    final t = await lastSaved(app, tester);
    expect(t.kind, TxnKind.expense);
    expect(t.amount, const Money.lira(100));
    expect(t.categoryId, 'food');
    expect(t.fromAccountId, 'main');
    // Back on the dashboard with the new numbers.
    expect(find.text('₺6.500'), findsOneWidget); // Spent chip
    expect(find.text('₺21.300 used'), findsOneWidget);
  });

  testWidgets('income ₺500 Bonus into Main, switch ON by default: budget '
      '28.500 (T18 rule, O-6)', (tester) async {
    final app = await openDemo(tester);
    await go(tester, '/add?type=income');
    expect(find.text('Received in'), findsOneWidget);
    expect(find.text('Add to this month\'s budget'), findsOneWidget);
    await amount(tester, '500');
    await TestApp.tap(tester, find.text('Bonus'));
    await TestApp.tap(tester, find.text('Add Income'));

    final t = await lastSaved(app, tester);
    expect(t.kind, TxnKind.income);
    expect(t.categoryId, 'bonus');
    expect(t.countInBudget, isTrue);
    expect(find.text('₺28.500 monthly budget'), findsOneWidget);
  });

  testWidgets('income Salary: switch OFF by default, budget unchanged (T17)', (
    tester,
  ) async {
    final app = await openDemo(tester);
    await go(tester, '/add?type=income');
    await amount(tester, '1000');
    await TestApp.tap(tester, find.text('Add Income'));
    final t = await lastSaved(app, tester);
    expect(t.categoryId, 'salary');
    expect(t.countInBudget, isFalse);
    expect(find.text('₺28.000 monthly budget'), findsOneWidget);
  });

  testWidgets('transfer Main → Savings ₺1.000: "Counts as Saved…" note with '
      'live numbers; Saved 3.800 (T9 rule)', (tester) async {
    final app = await openDemo(tester);
    await go(tester, '/add?type=transfer');
    expect(find.text('Move money'), findsOneWidget);
    await amount(tester, '1000');
    expect(
      find.text(
        'Counts as Saved this month. Your remaining goes from ₺6.800 to '
        '₺5.800.',
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Add Transfer'));
    final t = await lastSaved(app, tester);
    expect(t.kind, TxnKind.transfer);
    expect((t.fromAccountId, t.toAccountId), ('main', 'savings'));
    expect(find.text('₺3.800'), findsOneWidget); // Saved chip
  });

  testWidgets('wallet → Main ₺1.200 with the switch ON: the designed note '
      '(TransferToMain board, T10)', (tester) async {
    final app = await openDemo(tester);
    await go(tester, '/add?type=transfer&from=w_robot&to=main');
    await amount(tester, '1200');
    expect(
      find.text(
        'Your budget goes from ₺28.000 to ₺29.200 and your remaining from '
        '₺6.800 to ₺8.000.',
      ),
      findsOneWidget,
    );
    // Switch OFF (T11): it stays outside the budget.
    await TestApp.tap(tester, find.text('Add to this month\'s budget'));
    expect(
      find.text('It stays in Main bank, outside this month\'s budget.'),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Add to this month\'s budget'));
    await TestApp.tap(tester, find.text('Add Transfer'));
    final t = await lastSaved(app, tester);
    expect(t.countInBudget, isTrue);
    expect(find.text('₺29.200 monthly budget'), findsOneWidget);
  });

  testWidgets('wallet move-out above what is left is refused (T25)', (
    tester,
  ) async {
    await openDemo(tester);
    await go(tester, '/add?type=transfer&from=w_robot&to=main');
    await amount(tester, '5000');
    expect(find.text('Only ₺4.220 is left in this wallet.'), findsOneWidget);
  });

  testWidgets('Main → Other: counts as Sent out (T12)', (tester) async {
    await openDemo(tester);
    await go(tester, '/add?type=transfer&from=main&to=other');
    await amount(tester, '300');
    expect(
      find.text(
        'Counts as spent this month (Sent out): your remaining goes from '
        '₺6.800 to ₺6.500.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Main → Cash shows the no-change note', (tester) async {
    await openDemo(tester);
    await go(tester, '/add?type=transfer&from=main&to=cash');
    expect(
      find.text(
        'Moves money between your accounts. Your budget doesn\'t change.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('back with changes asks "Discard changes?"', (tester) async {
    await openDemo(tester);
    await go(tester, '/add?type=expense');
    await amount(tester, '42');
    await TestApp.tap(tester, find.bySemanticsLabel('Back'));
    expect(find.text('Discard changes?'), findsOneWidget);
    await TestApp.tap(tester, find.text('Keep editing'));
    expect(find.text('Add Transaction'), findsOneWidget);
    await TestApp.tap(tester, find.bySemanticsLabel('Back'));
    await TestApp.tap(tester, find.text('Discard'));
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
