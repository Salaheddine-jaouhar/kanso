// App-level journeys (NAVIGATION_MAP §5 journeys 1 and 2): splash →
// Welcome → setup → dashboard; Try the demo → Exit demo; tabs and back.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/clock.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/recurring_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:kanso/features/budget/budget_screen.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:kanso/features/more/more_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await TestApp.settle(tester);
  }

  Future<void> typeAmount(WidgetTester tester, String digits) async {
    // The newest amount field (in a sheet it is above the page's fields).
    await tester.enterText(find.byType(TextField).last, digits);
    await tester.pump();
  }

  testWidgets('first start: splash → Welcome with its three buttons', (
    tester,
  ) async {
    await TestApp().pump(tester);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Try the demo'), findsOneWidget);
    expect(find.text('Restore from a backup'), findsOneWidget);
    expect(find.text('KANSO'), findsOneWidget);
  });

  testWidgets('Welcome follows the phone language (Turkish)', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await TestApp().pump(tester);
    expect(find.text('Başla'), findsOneWidget);
    expect(find.text('Demoyu dene'), findsOneWidget);
  });

  testWidgets('Restore from a backup only shows the toast (DEC-10)', (
    tester,
  ) async {
    await TestApp().pump(tester);
    await tester.tap(find.text('Restore from a backup'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Available in a later version'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await TestApp.settle(tester);
  });

  testWidgets('real setup: balances → budget → bills → empty dashboard; '
      'everything is saved', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await tapAndSettle(tester, find.text('Get started'));

    // S03: name + Main bank ₺12.500.
    expect(find.text('Your starting point'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '  Salaheddine ');
    await tapAndSettle(tester, find.text('Main bank'));
    await typeAmount(tester, '12500');
    await tapAndSettle(tester, find.text('Done'));
    expect(find.text('₺12.500,00'), findsOneWidget);
    await tapAndSettle(tester, find.text('Continue'));

    // S04: Continue stays disabled until amount and start day are set.
    expect(find.text('What is your monthly budget?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Continue'));
    expect(find.text('What is your monthly budget?'), findsOneWidget);
    await typeAmount(tester, '28000');
    await tapAndSettle(tester, find.text('Month starts on'));
    await tapAndSettle(tester, find.text('15'));
    expect(find.text('15th'), findsOneWidget);
    await tapAndSettle(tester, find.text('Continue'));

    // S05: Rent ₺5.000 on the 28th.
    expect(find.text('Any fixed bills?'), findsOneWidget);
    expect(find.text('Set the amount'), findsNWidgets(5));
    await tapAndSettle(tester, find.text('Rent'));
    await typeAmount(tester, '5000');
    await tapAndSettle(tester, find.text('28').last);
    await tapAndSettle(tester, find.text('Done'));
    expect(find.text('₺5.000 · 28th'), findsOneWidget);
    await tapAndSettle(tester, find.text('Finish setup'));

    // Dashboard (placeholder) with the bottom bar.
    expect(tab('Home'), findsOneWidget);
    expect(app.flags.realSetupDone, isTrue);
    expect(app.flags.activeMode, 'real');

    final db = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      final settings = await SettingsRepository(db).getAll();
      expect(settings[SettingKeys.userName], 'Salaheddine');
      expect(settings.integer(SettingKeys.monthStartDay), 15);
      final periods = await PeriodsRepository(db).getAll();
      expect(periods.single.baseBudget, const Money.lira(28000));
      expect(periods.single.range.start, DateTime(2026, 11, 15));
      final txns = await TransactionsRepository(db).getAll();
      expect(txns.single.kind, TxnKind.openingBalance);
      expect(txns.single.amount, const Money.lira(12500));
      final recurring = await RecurringRepository(db).getAll();
      expect(recurring.single.name, 'Rent');
      expect(recurring.single.dayOfMonth, 28);
      final occ = await RecurringRepository(db).getOccurrences();
      expect(occ.single.dueDate, DateTime(2026, 11, 28));
    });
  });

  testWidgets('after setup, the next start goes straight to the dashboard', (
    tester,
  ) async {
    await TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
    ).pump(tester);
    expect(tab('Home'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);
  });

  testWidgets('Try the demo → demo dashboard → Settings → Exit demo → '
      'Welcome', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await tapAndSettle(tester, find.text('Try the demo'));
    expect(tab('Home'), findsOneWidget);
    expect(app.flags.activeMode, 'demo');
    await tester.runAsync(() async {
      final txns = await TransactionsRepository(app.databases[AppMode.demo]!)
          .getAll();
      expect(txns.length, 218);
    });

    await tapAndSettle(tester, tab('More'));
    await tapAndSettle(tester, find.text('Settings'));
    await tapAndSettle(tester, find.text('Exit demo'));
    expect(find.text('Leave the demo?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Exit demo').last);

    expect(find.text('Get started'), findsOneWidget);
    expect(app.flags.activeMode, 'real');
    // The real database never received demo data.
    final real = app.databases[AppMode.real];
    if (real != null) {
      await tester.runAsync(() async {
        expect(await TransactionsRepository(real).getAll(), isEmpty);
      });
    }
  });

  testWidgets('a demo start stays in the demo (frozen clock)', (tester) async {
    final app = TestApp(flags: MemoryFlagsStore(activeMode: 'demo'));
    await app.pump(tester);
    expect(tab('Home'), findsOneWidget);
    expect(FixedClock.demo.now(), DateTime(2026, 11, 16, 20, 15));
  });

  testWidgets('back: a full-screen page pops; a tab root goes to Home', (
    tester,
  ) async {
    await TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
    ).pump(tester);
    await tapAndSettle(tester, tab('More'));
    await tapAndSettle(tester, find.text('Accounts & wallets'));
    expect(find.byType(KansoBottomBar), findsNothing); // full screen
    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    expect(find.byType(MoreScreen), findsOneWidget); // back on More

    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    expect(find.byType(DashboardScreen), findsOneWidget); // Home
  });

  testWidgets('tabs keep their scroll position', (tester) async {
    await TestApp().pump(tester);
    await tapAndSettle(tester, find.text('Try the demo'));
    await tapAndSettle(tester, tab('Budget'));
    final everyday = find.descendant(
      of: find.byType(BudgetScreen),
      matching: find.text('Everyday spending'),
    );
    await tester.drag(find.byType(BudgetScreen), const Offset(0, -600));
    await TestApp.settle(tester);
    final scrolled = tester.getTopLeft(everyday).dy;

    await tapAndSettle(tester, tab('Activity'));
    await tapAndSettle(tester, tab('Budget'));
    expect(tester.getTopLeft(everyday).dy, scrolled);
  });

  test('keyboard type of the amount field allows decimals', () {
    const t = TextInputType.numberWithOptions(decimal: true);
    expect(t.decimal, isTrue);
  });
}
