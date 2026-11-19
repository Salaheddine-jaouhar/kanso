// S50–S53 Recurring on the demo: FINANCIAL_LOGIC T6, T7, T8 through the
// screens, plus create / edit / delete.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/budget_data_repository.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:kanso/features/recurring/recurring_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<TestApp> openRecurring(WidgetTester tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    unawaited(
      GoRouter.of(tester.element(find.byType(DashboardScreen)))
          .push('/recurring'),
    );
    await TestApp.settle(tester);
    return app;
  }

  Finder inList(String text) => find.descendant(
    of: find.byType(RecurringScreen),
    matching: find.text(text),
  );

  /// November figures straight from the demo database.
  Future<PeriodFigures> figures(TestApp app, WidgetTester tester) async {
    late PeriodFigures f;
    await tester.runAsync(() async {
      final data = await BudgetDataRepository(app.databases[AppMode.demo]!)
          .load();
      final periods = await PeriodsRepository(app.databases[AppMode.demo]!)
          .getAll();
      f = BudgetEngine(data)
          .periodFigures(periods.last, today: DateTime(2026, 11, 16, 20, 15));
    });
    return f;
  }

  testWidgets('hero, upcoming and paid lists', (tester) async {
    await openRecurring(tester);
    expect(inList('FIXED BILLS · NOVEMBER'), findsOneWidget);
    expect(inList('₺12.000'), findsOneWidget);
    expect(inList('₺4.000 paid'), findsOneWidget);
    expect(inList('₺8.000 upcoming'), findsOneWidget);
    expect(inList('in 2 days'), findsOneWidget); // Loan, 18 Nov
    expect(inList('Insurance'), findsOneWidget);
    expect(inList('Paid'), findsWidgets);
  });

  testWidgets('T6: mark Loan paid — Fixed bills stay 12.000, paid 6.100, '
      'Bank loan 23.100 left', (tester) async {
    final app = await openRecurring(tester);
    await TestApp.tap(tester, inList('Loan'));
    expect(find.text('Mark Loan as paid'), findsOneWidget);
    expect(find.text('Due 18 Nov · Monthly'), findsOneWidget);
    await TestApp.tap(tester, find.text('Confirm payment'));
    expect(inList('₺6.100 paid'), findsOneWidget);
    final f = await figures(app, tester);
    expect(f.fixedBills, const Money.lira(12000));
    expect(f.remaining, const Money.lira(6800));
    await tester.runAsync(() async {
      final data = await BudgetDataRepository(app.databases[AppMode.demo]!)
          .load();
      final loan = data.debts.firstWhere((d) => d.id == 'd1');
      expect(BudgetEngine(data).debt(loan).remaining, const Money.lira(23100));
    });
  });

  testWidgets('T7: paid with an edited amount 2.000 → Fixed bills 11.900', (
    tester,
  ) async {
    final app = await openRecurring(tester);
    await TestApp.tap(tester, inList('Loan'));
    await tester.enterText(find.byType(TextField).last, '2000');
    await TestApp.tap(tester, find.text('Confirm payment'));
    final f = await figures(app, tester);
    expect(f.fixedBills, const Money.lira(11900));
    expect(f.remaining, const Money.lira(6900));
  });

  testWidgets('T8: skip Netflix → Fixed bills 11.550, shown as Skipped', (
    tester,
  ) async {
    final app = await openRecurring(tester);
    await TestApp.tap(tester, inList('Netflix'));
    await TestApp.tap(tester, find.text('Skip this month'));
    expect(inList('Skipped'), findsOneWidget);
    final f = await figures(app, tester);
    expect(f.fixedBills, const Money.lira(11550));
    expect(f.remaining, const Money.lira(7250));
  });

  testWidgets('create a monthly bill: it counts this month', (tester) async {
    final app = await openRecurring(tester);
    await TestApp.tap(tester, find.text('Add recurring payment'));
    await tester.enterText(find.byType(TextField).first, 'Water');
    await tester.enterText(find.byType(TextField).at(1), '200');
    await TestApp.tap(tester, find.text('Day of the month').last);
    await TestApp.tap(tester, find.text('30').last);
    await TestApp.tap(tester, find.text('Category').last);
    await TestApp.tap(tester, find.text('Bills').last);
    await TestApp.tap(tester, find.text('Save recurring payment'));
    expect(inList('Water'), findsOneWidget);
    final f = await figures(app, tester);
    expect(f.fixedBills, const Money.lira(12200));
  });

  testWidgets('edit Rent to 5.500 (O-RECUR), then delete Phone plan', (
    tester,
  ) async {
    final app = await openRecurring(tester);
    await TestApp.tap(tester, inList('Rent'));
    await TestApp.tap(tester, find.text('Edit recurring payment'));
    expect(find.text('Edit recurring'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), '5500');
    await TestApp.tap(tester, find.text('Save changes'));
    var f = await figures(app, tester);
    expect(f.fixedBills, const Money.lira(12500));

    await TestApp.tap(tester, inList('Phone plan'));
    await TestApp.tap(tester, find.text('Edit recurring payment'));
    await TestApp.tap(tester, find.text('Delete recurring payment'));
    await TestApp.tap(tester, find.text('Delete recurring payment').last);
    expect(inList('Phone plan'), findsNothing);
    f = await figures(app, tester);
    expect(f.fixedBills, const Money.lira(12050));
  });
}
