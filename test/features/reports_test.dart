// S67–S69 Reports, Category report and Export on the demo
// (FINANCIAL_LOGIC §11.2, DATA_MODEL §4.4).
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/charts/bar_chart.dart';
import 'package:kanso/features/activity/activity_screen.dart';
import 'package:kanso/features/reports/category_report_screen.dart';
import 'package:kanso/features/reports/reports_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder inReports(String text) => find.descendant(
    of: find.byType(ReportsScreen),
    matching: find.text(text),
  );
  Finder inCategory(String text) => find.descendant(
    of: find.byType(CategoryReportScreen),
    matching: find.text(text),
  );

  Future<TestApp> openReports(WidgetTester tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    await TestApp.tap(tester, find.text('More'));
    await TestApp.tap(tester, find.text('Reports'));
    return app;
  }

  testWidgets('November: tiles, cash flow caption, income and where it went', (
    tester,
  ) async {
    await openReports(tester);
    expect(inReports('November 2026'), findsOneWidget);
    expect(inReports('₺28.000'), findsWidgets); // Income tile + Salary
    expect(inReports('₺21.200'), findsOneWidget); // Used tile
    expect(inReports('₺6.800'), findsOneWidget); // Budget left
    expect(
      inReports(
        'November is still in progress. You are using less than your '
        'income every month.',
      ),
      findsOneWidget,
    );
    expect(inReports('Salary'), findsOneWidget);
    expect(inReports('₺21.200 · see all ›'), findsOneWidget);
    expect(inReports('Fixed bills'), findsOneWidget);
    expect(inReports('₺12.000'), findsOneWidget);
    expect(inReports('Food'), findsOneWidget);
    expect(inReports('₺2.900'), findsOneWidget);
    expect(find.byType(KansoBarChart), findsOneWidget);
    expect(inReports('Jun'), findsOneWidget);
    expect(inReports('Nov'), findsOneWidget);
    expect(inReports('30k'), findsOneWidget);
  });

  testWidgets('month switcher: October is finished (Used tile = budget, '
      'DEC-K)', (tester) async {
    await openReports(tester);
    await TestApp.tap(tester, find.bySemanticsLabel('Previous month'));
    expect(inReports('October 2026'), findsOneWidget);
    expect(inReports('₺0'), findsOneWidget); // Budget left
    expect(
      inReports('You are using less than your income every month.'),
      findsOneWidget,
    );
  });

  testWidgets('Where it went → Food category report, Inside Food', (
    tester,
  ) async {
    await openReports(tester);
    await TestApp.tap(tester, inReports('Food'));
    expect(find.byType(CategoryReportScreen), findsOneWidget);
    expect(inCategory('Spent in November'), findsOneWidget);
    expect(inCategory('₺2.900'), findsWidgets);
    expect(inCategory('of ₺4.500\nlimit'), findsOneWidget);
    expect(inCategory('Food by month'), findsOneWidget);
    expect(inCategory('Limit ₺4.500'), findsOneWidget);
    expect(inCategory('2.9k'), findsOneWidget);
    expect(inCategory('Inside Food'), findsOneWidget);
    expect(inCategory('Groceries'), findsOneWidget);
    expect(find.textContaining('₺1.700'), findsOneWidget);
    expect(find.textContaining('59%'), findsOneWidget);
  });

  testWidgets('see all → Activity filtered to the month', (tester) async {
    await openReports(tester);
    await TestApp.tap(tester, inReports('₺21.200 · see all ›'));
    expect(find.byType(ActivityScreen), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets('Export: PDF shows the later-version toast; CSV writes the '
      'month into Downloads/Kanso', (tester) async {
    final app = await openReports(tester);
    await TestApp.tap(tester, inReports('Export this report'));
    expect(find.text('PDF report'), findsOneWidget);
    expect(find.text('Export PDF'), findsOneWidget);
    await tester.tap(find.text('Export PDF'));
    await TestApp.settle(tester, rounds: 5); // the toast lasts 2.5 s
    expect(find.text('Available in a later version'), findsOneWidget);
    expect(app.savedFiles, isEmpty);

    await TestApp.tap(tester, find.text('CSV (Excel)'));
    await tester.tap(find.text('Export CSV'));
    await TestApp.settle(tester, rounds: 8);
    expect(app.savedFiles.keys, ['kanso_demo_2026-11.csv']);
    final csv = app.savedFiles.values.single;
    expect(csv, startsWith('Date;Type;Description;')); // BOM dropped by decode
    expect(
      csv,
      contains('03.11.2026;Expense;BİM;Food / Groceries;Cash;;-457,20;'),
    );
    expect(csv, contains(';-642,80;')); // Migros, 13 Nov
    expect(csv, isNot(contains('.10.2026'))); // November only
    expect(
      find.text('Saved in Download/Kanso/kanso_demo_2026-11.csv'),
      findsOneWidget,
    );
    expect(find.text('Export CSV'), findsNothing); // sheet closed
    await TestApp.settle(tester); // let the toast finish
  });
}
