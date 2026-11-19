// S34–S39 Budget tab on the demo (DATA_MODEL §4.4).
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/features/budget/budget_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );
  Finder inBudget(String text) =>
      find.descendant(of: find.byType(BudgetScreen), matching: find.text(text));

  Future<void> openBudget(WidgetTester tester) async {
    await TestApp().pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    await TestApp.tap(tester, tab('Budget'));
  }

  testWidgets('monthly budget, donut, reserved and everyday spending', (
    tester,
  ) async {
    await openBudget(tester);
    expect(inBudget('MONTHLY BUDGET · NOVEMBER'), findsOneWidget);
    expect(
      inBudget('₺14.800 reserved · ₺13.200 for everyday spending'),
      findsOneWidget,
    );
    expect(inBudget('USED'), findsOneWidget);
    expect(inBudget('₺21.200'), findsOneWidget);
    expect(inBudget('of ₺28.000'), findsOneWidget);
    expect(inBudget('56,6%'), findsOneWidget); // Fixed bills share
    expect(inBudget('₺4.000 paid · ₺8.000 upcoming'), findsOneWidget);
    expect(inBudget('₺6.400 spent of ₺13.200'), findsOneWidget);
    expect(inBudget('Not assigned'), findsOneWidget);
    expect(inBudget('₺4.100'), findsOneWidget);
  });

  testWidgets('Weekly and Yearly (DEC-G: saved included in the week)', (
    tester,
  ) async {
    await openBudget(tester);
    await TestApp.tap(tester, inBudget('Weekly'));
    expect(inBudget('10 – 16 Nov'), findsOneWidget);
    expect(inBudget('₺4.758'), findsOneWidget); // 1.000+850+787,80+320+1.800
    await TestApp.tap(tester, inBudget('Yearly'));
    expect(inBudget('of ₺252.400'), findsOneWidget); // 9 × 28.000 + 400
  });

  testWidgets('Edit monthly budget (S38) changes this period only', (
    tester,
  ) async {
    await openBudget(tester);
    await TestApp.tap(tester, inBudget('Edit'));
    await tester.enterText(find.byType(TextField).last, '30000');
    await TestApp.tap(tester, find.text('Save'));
    expect(inBudget('of ₺30.000'), findsOneWidget);
    expect(
      inBudget('₺14.800 reserved · ₺15.200 for everyday spending'),
      findsOneWidget,
    );
  });

  testWidgets('Edit limits (S39): clearing Food updates Not assigned live '
      'and after saving', (tester) async {
    await openBudget(tester);
    await TestApp.tap(tester, inBudget('Edit limits'));
    expect(find.text('Edit limits'), findsOneWidget);
    expect(find.text('₺4.100'), findsWidgets);
    // Food is the first category field.
    await tester.enterText(find.byType(TextField).first, '');
    await TestApp.settle(tester, rounds: 3);
    expect(find.text('₺8.600'), findsOneWidget); // 4.100 + 4.500, live
    await TestApp.tap(tester, find.text('Save limits'));
    expect(inBudget('₺8.600'), findsOneWidget);
    expect(inBudget('₺2.900 / ₺4.500'), findsNothing);
  });
}
