// M9 full Turkish pass: every screen of the demo, on a Turkish phone, at
// normal and large text — nothing may overflow and nothing English may
// show (IMPLEMENTATION_PLAN M9, CLAUDE.md §6 "Turkish text").
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/router/app_router.dart';
import 'package:kanso/app/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

/// Every full-screen route, with demo ids.
final List<String> _routes = [
  AppRoutes.home,
  AppRoutes.activity,
  AppRoutes.budget,
  AppRoutes.more,
  '${AppRoutes.add}?type=expense',
  '${AppRoutes.add}?type=income',
  '${AppRoutes.add}?type=transfer',
  AppRoutes.transaction('t0198'),
  AppRoutes.transactionEdit('t0198'),
  AppRoutes.budgetLimits,
  AppRoutes.accounts,
  AppRoutes.account('main'),
  AppRoutes.walletNew,
  AppRoutes.wallet('w_robot'),
  AppRoutes.walletEdit('w_robot'),
  AppRoutes.categoryNew,
  // A different screen between New and Edit: going straight from one
  // form to the other would reuse the same screen state (not a real path).
  AppRoutes.categories,
  AppRoutes.category('food'),
  AppRoutes.recurring,
  AppRoutes.recurringNew,
  AppRoutes.recurringItem('r1'),
  AppRoutes.goals,
  AppRoutes.goalNew,
  AppRoutes.goal('g_emergency'),
  AppRoutes.goalEdit('g_emergency'),
  AppRoutes.debts,
  AppRoutes.debtNew,
  AppRoutes.debt('d1'),
  AppRoutes.debtEdit('d1'),
  AppRoutes.reports,
  AppRoutes.categoryReport('food'),
  AppRoutes.settings,
  AppRoutes.settingsBackup,
  AppRoutes.settingsPrivacy,
  AppRoutes.settingsAbout,
];

/// English words that must not appear on a Turkish screen ("Transfer"
/// is left out: it is Turkish too). Names from
/// the demo data (Salaheddine, Migros, Food…) are data, not UI text, so
/// only UI words are listed.
const List<String> _englishUi = [
  'Save',
  'Cancel',
  'Delete',
  'Back',
  'Edit',
  'See all',
  'Budget left',
  'Remaining',
  'Spent',
  'Saved',
  'Fixed bills',
  'Income',
  'Expense',
  'Settings',
  'Reports',
  'Month',
  'Today',
  'Never',
  'Available in a later version',
];

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('every screen in Turkish at ${scale}x text', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('tr')];
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await TestApp().pump(tester);
      await TestApp.tap(tester, find.text('Demoyu dene'));

      final context = tester.element(find.byType(Navigator).first);
      final router = ProviderScope.containerOf(context).read(routerProvider);
      for (final route in _routes) {
        router.go(route);
        await TestApp.settle(tester, rounds: 12);
        // Scroll the whole page: overflow anywhere throws.
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          for (var i = 0; i < 6; i++) {
            await tester.drag(
              scrollable.first,
              const Offset(0, -500),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 50));
          }
        }
        final error = tester.takeException();
        if (error is Error) debugPrint('ROUTE $route\n${error.stackTrace}');
        expect(error, isNull, reason: route);
        for (final word in _englishUi) {
          expect(
            find.text(word, skipOffstage: false),
            findsNothing,
            reason: '"$word" on $route',
          );
        }
      }
    });
  }
}
