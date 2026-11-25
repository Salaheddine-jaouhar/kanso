// Screen sweep (M9 Turkish pass, M10 edge cases): every screen of the
// demo is opened and scrolled; nothing may overflow. Run in Turkish and
// English, small and large text, light and dark, and with "stress" data —
// very long names and ₺1.250.000,00 amounts (CLAUDE.md §6).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/app/router/app_router.dart';
import 'package:kanso/app/router/app_routes.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/transaction.dart';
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
  '${AppRoutes.add}?type=lend',
  AppRoutes.transaction('t0198'),
  AppRoutes.transactionEdit('t0198'),
  AppRoutes.transaction('stress'),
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
  AppRoutes.settingsExport,
];

/// English words that must not appear on a Turkish screen ("Transfer"
/// is left out: it is Turkish too). Names from the demo data (Salaheddine,
/// Migros, Food…) are data, not UI text, so only UI words are listed.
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

const String _longName =
    'Grandmother’s birthday present and a very long description';

/// Long names everywhere a name shows, and huge amounts (demo database).
Future<void> _stress(WidgetTester tester, TestApp app) async {
  final db = app.databases[AppMode.demo]!;
  await tester.runAsync(() async {
    await db.customStatement(
      "UPDATE accounts SET name = 'Main bank account with a long name' "
      "WHERE id = 'main'",
    );
    await db.customStatement(
      "UPDATE categories SET name = 'Food and everything for the kitchen' "
      "WHERE id = 'food'",
    );
    await TransactionsRepository(db).add(
      Txn(
        id: 'stress',
        kind: TxnKind.expense,
        amount: const Money(125000000),
        date: DateTime(2026, 11, 16, 12),
        fromAccountId: Account.mainId,
        categoryId: 'food',
        title: _longName,
        note: _longName,
      ),
    );
  });
  await TestApp.settle(tester);
}

Future<void> _sweep(
  WidgetTester tester, {
  required Locale locale,
  required double scale,
  Brightness brightness = Brightness.light,
  bool stress = false,
}) async {
  tester.platformDispatcher
    ..localesTestValue = [locale]
    ..textScaleFactorTestValue = scale
    ..platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final app = TestApp();
  await app.pump(tester);
  await TestApp.tap(
    tester,
    find.text(locale.languageCode == 'tr' ? 'Demoyu dene' : 'Try the demo'),
  );
  if (stress) await _stress(tester, app);

  final context = tester.element(find.byType(Navigator).first);
  final router = ProviderScope.containerOf(context).read(routerProvider);
  for (final route in _routes) {
    if (!stress && route == AppRoutes.transaction('stress')) continue;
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
    if (error != null) debugPrint('ROUTE $route\n$error');
    expect(error, isNull, reason: route);
    if (locale.languageCode != 'tr') continue;
    for (final word in _englishUi) {
      expect(
        find.text(word, skipOffstage: false),
        findsNothing,
        reason: '"$word" on $route',
      );
    }
  }
}

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('every screen in Turkish at ${scale}x text', (tester) async {
      await _sweep(tester, locale: const Locale('tr'), scale: scale);
    });
  }

  testWidgets('every screen in English, small text (0.85x)', (tester) async {
    await _sweep(tester, locale: const Locale('en'), scale: .85);
  });

  testWidgets('every screen in English, largest text (1.5x), dark', (
    tester,
  ) async {
    await _sweep(
      tester,
      locale: const Locale('en'),
      scale: 1.5,
      brightness: Brightness.dark,
    );
  });

  testWidgets('long names and ₺1.250.000,00 amounts, English 1.3x', (
    tester,
  ) async {
    await _sweep(tester, locale: const Locale('en'), scale: 1.3, stress: true);
  });

  testWidgets('long names and ₺1.250.000,00 amounts, Turkish 1.3x', (
    tester,
  ) async {
    await _sweep(tester, locale: const Locale('tr'), scale: 1.3, stress: true);
  });
}
