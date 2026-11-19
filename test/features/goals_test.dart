// S54–S58 Goals on the demo (DATA_MODEL §4.4, FINANCIAL_LOGIC §11.3, T9).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/accounts_repository.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:kanso/features/goals/goal_detail_screen.dart';
import 'package:kanso/features/goals/goals_screen.dart';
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

  Finder inGoals(String text) =>
      find.descendant(of: find.byType(GoalsScreen), matching: find.text(text));
  Finder inDetail(String text) => find.descendant(
    of: find.byType(GoalDetailScreen),
    matching: find.text(text),
  );

  testWidgets('list: total saved, across 2 goals, cards', (tester) async {
    await openDemoAt(tester, '/goals');
    expect(inGoals('TOTAL SAVED'), findsOneWidget);
    expect(inGoals('₺24.900'), findsOneWidget);
    expect(inGoals('Across 2 goals'), findsOneWidget);
    expect(inGoals('₺2.800 added this month'), findsOneWidget);
    expect(inGoals('31%'), findsOneWidget);
    expect(inGoals('₺1.800 added this month'), findsOneWidget);
    expect(inGoals('Not started'), findsOneWidget);
    expect(inGoals('of ₺150.000'), findsOneWidget);
  });

  testWidgets('detail: ring, to go, pace pill, history', (tester) async {
    await openDemoAt(tester, '/goals/g_emergency');
    expect(inDetail('31%'), findsOneWidget);
    expect(inDetail('₺18.500'), findsOneWidget);
    expect(inDetail('of ₺60.000 · ₺41.500 to go'), findsOneWidget);
    expect(inDetail('At ₺1.800 a month: about 23 months'), findsOneWidget);
    expect(inDetail('Added from Main budget'), findsWidgets);
  });

  testWidgets('T9: Add money ₺1.000 from Main → Saved and the goal grow', (
    tester,
  ) async {
    await openDemoAt(tester, '/goals/g_laptop');
    await TestApp.tap(tester, find.text('Add money'));
    // The Add screen opens as a transfer to the goal.
    expect(find.text('Move money'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '1000');
    await TestApp.settle(tester, rounds: 3);
    expect(
      find.text(
        'Counts as Saved this month. Your remaining goes from ₺6.800 to '
        '₺5.800.',
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Add Transfer'));
    expect(inDetail('₺7.400'), findsOneWidget);
  });

  testWidgets('create a goal, then delete it (no money: simple confirm)', (
    tester,
  ) async {
    final app = await openDemoAt(tester, '/goals');
    await TestApp.tap(tester, find.text('New goal'));
    await tester.enterText(find.byType(TextField).first, 'Car');
    await tester.enterText(find.byType(TextField).at(1), '200000');
    await TestApp.tap(tester, find.text('Create goal'));
    expect(inDetail('0%'), findsOneWidget);
    await TestApp.tap(tester, find.text('Edit goal'));
    await TestApp.tap(tester, find.text('Delete goal'));
    expect(find.text('Delete Car?'), findsOneWidget);
    await TestApp.tap(tester, find.text('Delete goal').last);
    await tester.runAsync(() async {
      final all = await AccountsRepository(app.databases[AppMode.demo]!)
          .getAll();
      final car = all.singleWhere((a) => a.name == 'Car');
      expect(car.type, AccountType.goal);
      expect(car.isDeleted, isTrue);
    });
  });

  testWidgets('empty goals (S55): a suggestion prefills New goal', (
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
          baseBudget: const Money.lira(20000),
          newMonthCardShown: true,
        ),
      );
    });
    await TestApp.settle(tester);
    await TestApp.tap(
      tester,
      find.descendant(
        of: find.byType(KansoBottomBar),
        matching: find.text('More'),
      ),
    );
    await TestApp.tap(tester, find.text('Savings goals'));
    expect(find.text('No goals yet'), findsOneWidget);
    await TestApp.tap(tester, find.text('Laptop'));
    expect(find.text('New goal'), findsOneWidget);
    final name = tester.widget<TextField>(find.byType(TextField).first);
    expect(name.controller!.text, 'Laptop');
  });
}
