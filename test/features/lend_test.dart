// Lending from Add transaction and "Money back" (feedback 25 Nov 2026,
// approved by Salaheddine) on the demo: Main budget remaining 6.800;
// Owed to me: Ahmet 1.500, Yusuf 600 (₺2.100).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/data/repositories/budget_data_repository.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/models/debt.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:kanso/features/activity/activity_screen.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:kanso/features/debts/debts_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );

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

  Future<(BudgetEngine, PeriodFigures)> state(
    TestApp app,
    WidgetTester tester,
  ) async {
    late BudgetEngine engine;
    late PeriodFigures f;
    await tester.runAsync(() async {
      final db = app.databases[AppMode.demo]!;
      engine = BudgetEngine(await BudgetDataRepository(db).load());
      final periods = await PeriodsRepository(db).getAll();
      f = engine.periodFigures(
        periods.last,
        today: DateTime(2026, 11, 16, 20, 15),
      );
    });
    return (engine, f);
  }

  Future<void> fillLend(WidgetTester tester, String who, String amount) async {
    await tester.enterText(find.byType(TextField).first, amount);
    await tester.enterText(find.byType(TextField).at(1), who);
    await TestApp.settle(tester, rounds: 3);
  }

  testWidgets('Lend ₺1.500 to Ali from Main: a loan in Owed to me, counted '
      'as Sent out (remaining 6.800 → 5.300)', (tester) async {
    final app = await openDemo(tester);
    await go(tester, '/add');
    await TestApp.tap(tester, find.text('Lend'));
    expect(find.text('Who'), findsOneWidget);
    expect(find.text('Lent from'), findsOneWidget);
    await fillLend(tester, 'Ali', '1500');
    expect(
      find.text(
        'Counts as spent this month (Sent out): your remaining goes from '
        '₺6.800 to ₺5.300.',
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Add Loan'));
    expect(find.byType(DashboardScreen), findsOneWidget);

    final (e, f) = await state(app, tester);
    expect(f.remaining, const Money.lira(5300));
    final ali = e.data.debts.singleWhere((d) => d.person == 'Ali');
    expect(ali.kind, DebtKind.owed);
    expect(e.debt(ali).remaining, const Money.lira(1500));
    final lent = e.data.transactions.singleWhere((t) => t.debtId == ali.id);
    expect(lent.kind, TxnKind.lend);
    expect(lent.fromAccountId, 'main');
  });

  testWidgets('Add Loan needs a name and an amount', (tester) async {
    await openDemo(tester);
    await go(tester, '/add?type=lend');
    await fillLend(tester, '', '500');
    await TestApp.tap(tester, find.text('Add Loan'));
    expect(find.text('Who'), findsOneWidget); // still here
    await fillLend(tester, 'Ali', '');
    await TestApp.tap(tester, find.text('Add Loan'));
    expect(find.text('Who'), findsOneWidget);
  });

  testWidgets('Lend from Savings: "Your budget doesn\'t change."', (
    tester,
  ) async {
    final app = await openDemo(tester);
    await go(tester, '/add?type=lend');
    await TestApp.tap(tester, find.text('Main bank'));
    await TestApp.tap(tester, find.text('Savings').last);
    await fillLend(tester, 'Ali', '2000');
    expect(find.text("Your budget doesn't change."), findsOneWidget);
    await TestApp.tap(tester, find.text('Add Loan'));
    final (_, f) = await state(app, tester);
    expect(f.remaining, const Money.lira(6800));
  });

  testWidgets('Owed to me: a second loan to Yusuf gives a per-person total; '
      'people are counted once; More shows the total', (tester) async {
    await openDemo(tester);
    await TestApp.tap(tester, tab('More'));
    expect(find.text('Owed to me ₺2.100'), findsOneWidget);

    await go(tester, '/add?type=lend');
    await fillLend(tester, ' yusuf', '400');
    await TestApp.tap(tester, find.text('Add Loan'));
    await go(tester, '/debts?tab=owed');
    Finder inList(String s) =>
        find.descendant(of: find.byType(DebtsScreen), matching: find.text(s));
    expect(inList('₺2.500'), findsOneWidget); // hero total
    expect(inList('2 people'), findsOneWidget);
    expect(inList('Yusuf · ₺1.000 to get back'), findsOneWidget);
  });

  testWidgets('Money back is its own type, not under the Income filter', (
    tester,
  ) async {
    await openDemo(tester);
    await TestApp.tap(tester, tab('Activity'));
    Finder inActivity(String s) => find.descendant(
      of: find.byType(ActivityScreen),
      matching: find.textContaining(s, skipOffstage: false),
    );
    // The demo's "Yusuf paid back" (400 into Main).
    final row = inActivity('Yusuf paid back');
    if (row.evaluate().isEmpty) {
      // Older month in the demo: open the previous month.
      await TestApp.tap(tester, find.bySemanticsLabel('Previous month').first);
    }
    expect(inActivity('Yusuf paid back'), findsOneWidget);
    expect(inActivity('Money back · '), findsWidgets);
    await TestApp.tap(tester, find.text('Income'));
    expect(inActivity('Yusuf paid back'), findsNothing);
  });

  testWidgets('editing a lend keeps it a loan (was saved as an expense)', (
    tester,
  ) async {
    final app = await openDemo(tester);
    final (e0, _) = await state(app, tester);
    final lend = e0.data.transactions.firstWhere((t) => t.kind == TxnKind.lend);
    await go(tester, '/add?edit=${lend.id}');
    expect(find.text('Who'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '1600');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Save changes'));
    final (e1, _) = await state(app, tester);
    final edited = e1.data.transactions.singleWhere((t) => t.id == lend.id);
    expect(edited.kind, TxnKind.lend);
    expect(edited.debtId, lend.debtId);
    expect(edited.amount, const Money.lira(1600));
  });

  // Feedback 25 Nov 2026: payments of a debt are deleted, never edited
  // (Edit could change their type), and deleting one puts back what is
  // owed and its budget effect.

  Future<void> openPage(WidgetTester tester, String location) async {
    unawaited(
      GoRouter.of(tester.element(find.byType(Navigator).last)).push(location),
    );
    await TestApp.settle(tester);
  }

  Future<Txn> newest(TestApp app, WidgetTester tester, TxnKind kind) async {
    final (e, _) = await state(app, tester);
    return e.data.transactions
        .where((t) => t.kind == kind)
        .reduce((a, b) => a.date.isAfter(b.date) ? a : b);
  }

  testWidgets('Money back: no Edit, only Delete; deleting it gives back '
      'Owed to me and the budget (Ahmet paid off → open again)', (
    tester,
  ) async {
    final app = await openDemo(tester);
    await go(tester, '/debts/d3');
    await TestApp.tap(tester, find.text('Record payment'));
    await tester.enterText(find.byType(TextField).last, '1500');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Confirm payment'));
    var (e, f) = await state(app, tester);
    expect(f.budget, const Money.lira(29500));
    expect(e.debtSums.owedToYou, const Money.lira(600));
    expect(e.data.debts.singleWhere((d) => d.id == 'd3').closedAt, isNotNull);

    final back = await newest(app, tester, TxnKind.debtReceive);
    await openPage(tester, '/transaction/${back.id}');
    expect(find.textContaining('Money back'), findsWidgets);
    expect(find.text('Edit'), findsNothing);
    await TestApp.tap(tester, find.text('Delete'));
    await TestApp.tap(tester, find.text('Delete transaction'));

    (e, f) = await state(app, tester);
    expect(f.budget, const Money.lira(28000));
    expect(f.remaining, const Money.lira(6800));
    expect(e.debtSums.owedToYou, const Money.lira(2100));
    final ahmet = e.data.debts.singleWhere((d) => d.id == 'd3');
    expect(ahmet.closedAt, isNull);
    expect(e.debt(ahmet).remaining, const Money.lira(1500));
  });

  testWidgets('Pay back: no Edit; deleting it gives back the debt and the '
      'spending (T13 undone)', (tester) async {
    final app = await openDemo(tester);
    await go(tester, '/debts/d2');
    await TestApp.tap(tester, find.text('Record payment'));
    await tester.enterText(find.byType(TextField).last, '1000');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Confirm payment'));
    var (e, f) = await state(app, tester);
    expect(f.remaining, const Money.lira(5800));

    final paid = await newest(app, tester, TxnKind.debtPay);
    await openPage(tester, '/transaction/${paid.id}');
    expect(find.text('Edit'), findsNothing);
    await TestApp.tap(tester, find.text('Delete'));
    await TestApp.tap(tester, find.text('Delete transaction'));

    (e, f) = await state(app, tester);
    expect(f.remaining, const Money.lira(6800));
    final brother = e.data.debts.singleWhere((d) => d.id == 'd2');
    expect(e.debt(brother).remaining, const Money.lira(3000));
  });

  testWidgets("editing never changes a transaction's type, even when the "
      'edit page is opened directly', (tester) async {
    final app = await openDemo(tester);
    // Yusuf's money back (October), opened on the Add page by its link.
    await go(tester, '/add?edit=t0202');
    await tester.enterText(find.byType(TextField).first, '450');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Save changes'));
    final (e, _) = await state(app, tester);
    final t = e.data.transactions.singleWhere((t) => t.id == 't0202');
    expect(t.kind, TxnKind.debtReceive);
    expect(t.debtId, 'd4');
  });

  testWidgets('notes with live numbers wait for an amount (Add, new wallet, '
      'record payment)', (tester) async {
    await openDemo(tester);
    Finder fromTo() => find.textContaining('goes from');

    await go(tester, '/add?type=lend');
    expect(fromTo(), findsNothing);
    await tester.enterText(find.byType(TextField).first, '500');
    await TestApp.settle(tester, rounds: 3);
    expect(fromTo(), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    await TestApp.settle(tester, rounds: 3);
    expect(fromTo(), findsNothing);
    // Notes without numbers still show at once.
    await TestApp.tap(tester, find.text('Main bank'));
    await TestApp.tap(tester, find.text('Savings').last);
    expect(find.text("Your budget doesn't change."), findsOneWidget);
    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    await TestApp.tap(tester, find.text('Discard'));

    await go(tester, '/wallets/new');
    expect(fromTo(), findsNothing);
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await TestApp.settle(tester, rounds: 3);
    expect(fromTo(), findsOneWidget);
    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    if (find.text('Discard').evaluate().isNotEmpty) {
      await TestApp.tap(tester, find.text('Discard'));
    }

    await go(tester, '/debts/d2');
    await TestApp.tap(tester, find.text('Record payment'));
    expect(fromTo(), findsNothing);
    await tester.enterText(find.byType(TextField).last, '1000');
    await TestApp.settle(tester, rounds: 3);
    expect(fromTo(), findsOneWidget);
  });
}
