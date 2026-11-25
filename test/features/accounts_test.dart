// S40–S46 on the demo (DATA_MODEL §4.4, FINANCIAL_LOGIC §8, T26).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/data/repositories/accounts_repository.dart';
import 'package:kanso/features/accounts/accounts_screen.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );

  Future<void> openDemo(WidgetTester tester) async {
    await TestApp().pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
  }

  Future<void> go(WidgetTester tester, String location) async {
    unawaited(
      GoRouter.of(tester.element(find.byType(DashboardScreen))).push(location),
    );
    await TestApp.settle(tester);
  }

  testWidgets('More → Accounts & wallets shows the designed numbers', (
    tester,
  ) async {
    await openDemo(tester);
    await TestApp.tap(tester, tab('More'));
    expect(find.text('3 accounts · 1 wallet'), findsOneWidget);
    await TestApp.tap(tester, find.text('Accounts & wallets'));
    final inPage = find.byType(AccountsScreen);
    Finder t(String s) => find.descendant(of: inPage, matching: find.text(s));
    expect(t('TOTAL ACROSS ACCOUNTS'), findsOneWidget);
    expect(t('₺21.480'), findsOneWidget);
    expect(t('₺1.835'), findsOneWidget);
    expect(t('31% reached'), findsOneWidget);
    expect(t('21% reached'), findsOneWidget);
    expect(t('Not started'), findsOneWidget);
    expect(t('₺780 / ₺5.000'), findsOneWidget);
    expect(t('₺4.220 left in this wallet'), findsOneWidget);
  });

  testWidgets('new wallet ₺5.000 from Main (T26): live note, then the '
      'dashboard spends 11.400 and keeps 1.800', (tester) async {
    await openDemo(tester);
    await go(tester, '/wallets/new');
    await tester.enterText(find.byType(TextField).first, 'Trip');
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await TestApp.settle(tester, rounds: 3);
    expect(
      find.text(
        'The budget leaves Main bank now: your remaining goes from ₺6.800 '
        'to ₺1.800. Spending from the wallet doesn\'t count again.',
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Create Wallet'));
    // Now on the new wallet's page.
    expect(find.text('Trip'), findsWidgets);
    expect(find.text('REMAINING IN WALLET'), findsOneWidget);
    expect(find.text('₺5.000 wallet budget'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    expect(find.text('₺11.400'), findsOneWidget); // Spent chip
    expect(find.textContaining('₺1.800'), findsWidgets); // remaining
  });

  testWidgets('wallet page, edit name, delete anyway', (tester) async {
    await openDemo(tester);
    await go(tester, '/wallets/w_robot');
    expect(find.text('₺780 used'), findsOneWidget);
    expect(find.text('Servo motors'), findsOneWidget);
    expect(find.text('Money added'), findsOneWidget);

    await TestApp.tap(tester, find.text('Edit wallet'));
    expect(find.text('Can\'t be edited here'), findsOneWidget);
    await TestApp.tap(tester, find.text('Delete wallet'));
    expect(find.text('Delete Robot project?'), findsOneWidget);
    expect(find.textContaining('₺4.220 of the budget is unspent'), findsOne);
    await TestApp.tap(tester, find.text('Delete anyway'));
    // Back on the dashboard: no wallet any more in Switch budget.
    expect(find.byType(DashboardScreen), findsOneWidget);
    await TestApp.tap(tester, find.text('Main budget'));
    expect(find.text('Robot project'), findsNothing);
  });

  testWidgets('account detail: balance and Correct balance (O-11)', (
    tester,
  ) async {
    await openDemo(tester);
    await go(tester, '/accounts/cash');
    expect(find.text('BALANCE'), findsOneWidget);
    expect(find.text('Part of your monthly budget'), findsOneWidget);
    await TestApp.tap(tester, find.text('Edit'));
    await tester.enterText(find.byType(TextField).last, '2000');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Save changes'));
    expect(find.text('₺2.000,00', findRichText: true), findsOneWidget);
  });

  testWidgets('wallet icon: search the library in Turkish, pick, saved and '
      'shown (feedback 25 Nov 2026)', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    await go(tester, '/wallets/new');
    await tester.enterText(find.byType(TextField).first, 'Bike fund');
    await tester.enterText(find.byType(TextField).at(1), '500');
    await TestApp.tap(tester, find.bySemanticsLabel('More icons'));
    expect(find.text('Choose an icon'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'bisiklet');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.bySemanticsLabel('bike').first);
    // Back on the form: the chosen icon took the last place of the row.
    expect(find.text('Choose an icon'), findsNothing);
    expect(find.bySemanticsLabel('lucide:bike'), findsOneWidget);
    await TestApp.tap(tester, find.text('Create Wallet'));
    final saved = await tester.runAsync(
      () => AccountsRepository(app.databases[AppMode.demo]!).getAll(),
    );
    expect(saved!.firstWhere((a) => a.name == 'Bike fund').icon, 'lucide:bike');
  });
}
