// S06–S10 Dashboard with the demo data (DATA_MODEL §4.4) and in real mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:kanso/core/dates/period_math.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<TestApp> openDemo(WidgetTester tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    return app;
  }

  testWidgets('demo dashboard shows the designed numbers', (tester) async {
    await openDemo(tester);
    expect(find.text('Main budget'), findsOneWidget);
    expect(find.text('Good evening, Salaheddine'), findsOneWidget);
    expect(find.text('REMAINING BUDGET'), findsOneWidget);
    expect(find.textContaining('₺6.800'), findsWidgets);
    expect(find.text('14 days left · about ₺485 a day'), findsOneWidget);
    expect(find.text('₺21.200 used'), findsOneWidget);
    expect(find.text('₺28.000 monthly budget'), findsOneWidget);
    expect(find.text('₺6.400'), findsOneWidget); // Spent chip
    expect(find.text('₺2.800'), findsOneWidget); // Saved chip
    expect(find.text('₺12.000'), findsOneWidget); // Fixed bills chip
    expect(find.text('₺4.000 paid'), findsOneWidget);

    // Coming up: 4 upcoming, ₺8.000 still to pay.
    expect(
      find.text('₺8.000 still to pay this month · counted in your budget'),
      findsOneWidget,
    );
    for (final name in ['Loan', 'Phone plan', 'Netflix', 'Rent']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(find.text('18 Nov'), findsOneWidget);

    // Budget by category with Shopping near its limit.
    expect(
      find.text('Where your ₺6.400 of everyday spending went'),
      findsOneWidget,
    );
    expect(find.text('₺2.900 / ₺4.500'), findsOneWidget);
    expect(find.text('₺1.000 / ₺1.100'), findsOneWidget);
    expect(find.text('Near limit'), findsOneWidget);

    // Recent: the 4 latest (DATA_MODEL §4.5 #1).
    expect(find.text('Migros'), findsOneWidget);
    expect(find.text('−₺642,80'), findsOneWidget);
    // The demo has done everything: no "Start here".
    expect(find.text('Start here'), findsNothing);
  });

  testWidgets('Switch budget → Robot project shows the wallet view (O-15)', (
    tester,
  ) async {
    await openDemo(tester);
    await TestApp.tap(tester, find.text('Main budget'));
    expect(find.text('Switch budget'), findsOneWidget);
    expect(find.text('Wallet · ₺4.220 left of ₺5.000'), findsOneWidget);
    await TestApp.tap(tester, find.text('Robot project'));

    // The pill (and the wallet badge on Servo motors in Recent).
    expect(find.text('Robot project'), findsWidgets);
    expect(find.text('REMAINING IN WALLET'), findsOneWidget);
    expect(find.text('₺780 used'), findsOneWidget);
    expect(find.text('₺5.000 wallet budget'), findsOneWidget);
    expect(find.text('Coming up'), findsNothing);
    expect(find.text('Servo motors'), findsOneWidget);

    await TestApp.tap(tester, find.text('Robot project').first); // the pill
    await TestApp.tap(tester, find.text('Main budget').last);
    expect(find.text('REMAINING BUDGET'), findsOneWidget);
  });

  testWidgets('over budget (S07): OVER BUDGET, minus amount, over line', (
    tester,
  ) async {
    final app = await openDemo(tester);
    await tester.runAsync(
      () => TransactionsRepository(app.databases[AppMode.demo]!).add(
        Txn(
          id: 'big',
          kind: TxnKind.expense,
          amount: const Money.lira(8050),
          date: DateTime(2026, 11, 16, 12),
          fromAccountId: Account.mainId,
          categoryId: 'shopping',
        ),
      ),
    );
    await TestApp.settle(tester);
    expect(find.text('OVER BUDGET'), findsOneWidget);
    expect(find.text('Over by ₺1.250 · 14 days left'), findsOneWidget);
    expect(find.text('₺29.250 used'), findsOneWidget);
    expect(find.text('₺14.450'), findsOneWidget); // Spent chip
  });

  testWidgets('real mode right after setup: empty state with Start here', (
    tester,
  ) async {
    final app = TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
    );
    await app.pump(tester);
    final db = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      await SettingsRepository(db).setInt(SettingKeys.monthStartDay, 1);
      await PeriodsRepository(db).add(
        BudgetPeriod(
          id: 'p',
          range: periodContaining(TestApp.realNow, 1),
          baseBudget: const Money.lira(28000),
          newMonthCardShown: true,
        ),
      );
    });
    await TestApp.settle(tester);
    expect(find.text('Good morning'), findsOneWidget); // no name, 10:00
    expect(find.text('₺28.000 budget'), findsOneWidget);
    expect(find.text('₺0 used'), findsOneWidget);
    expect(find.text('Start here'), findsOneWidget);
    expect(find.text('Add your first expense'), findsOneWidget);
    expect(find.text('Coming up'), findsNothing);
    expect(find.text('Recent'), findsNothing);
  });

  testWidgets('new period: the new-month card shows the leftover, keeps '
      'last budget and saves on "Start the month"', (tester) async {
    final app = TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
    );
    await app.pump(tester);
    final db = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      await SettingsRepository(db).setInt(SettingKeys.monthStartDay, 1);
      final periods = PeriodsRepository(db);
      await periods.add(
        BudgetPeriod(
          id: 'oct',
          range: periodContaining(DateTime(2026, 10, 5), 1),
          baseBudget: const Money.lira(20000),
          monthEndDone: true,
          newMonthCardShown: true,
        ),
      );
      await periods.add(
        BudgetPeriod(
          id: 'nov',
          range: periodContaining(TestApp.realNow, 1),
          baseBudget: const Money.lira(20000),
        ),
      );
      await TransactionsRepository(db).add(
        Txn(
          id: 'me',
          kind: TxnKind.monthEnd,
          amount: const Money.lira(1200),
          date: DateTime(2026, 10, 31, 23, 59),
          fromAccountId: Account.mainId,
          toAccountId: Account.savingsId,
          isSystem: true,
        ),
      );
    });
    await TestApp.settle(tester);
    expect(find.text('New month, fresh start'), findsOneWidget);
    expect(find.text('1 – 30 November'), findsOneWidget);
    expect(
      find.text('₺1.200 left over from October moved to Savings.'),
      findsOneWidget,
    );
    expect(find.text('₺20.000'), findsWidgets); // prefilled (O-1)
    await TestApp.tap(tester, find.text('Start the month'));
    expect(find.text('New month, fresh start'), findsNothing);
    await tester.runAsync(() async {
      final all = await PeriodsRepository(db).getAll();
      final nov = all.last;
      expect(nov.newMonthCardShown, isTrue);
      expect(nov.baseBudget, const Money.lira(20000));
    });
  });

  testWidgets('the eye on the hero hides and shows the amounts, and '
      'remembers it (26 Nov 2026)', (tester) async {
    final app = await openDemo(tester);
    Future<String?> saved() async => (await tester.runAsync(
      () => SettingsRepository(app.databases[AppMode.demo]!).getAll(),
    ))![SettingKeys.hideAmounts];

    Finder amount() => find.textContaining('6.800', findRichText: true);
    expect(amount(), findsWidgets); // hero amount visible
    await TestApp.tap(tester, find.bySemanticsLabel('Hide amounts'));
    expect(find.text('₺••••'), findsWidgets);
    expect(amount(), findsNothing);
    expect(await saved(), 'true');

    await TestApp.tap(tester, find.bySemanticsLabel('Show amounts'));
    expect(find.text('₺••••'), findsNothing);
    expect(amount(), findsWidgets);
    expect(await saved(), 'false');
  });
}
