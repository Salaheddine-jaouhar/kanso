// S27–S32 on the demo: list, search (EN + TR UI), filter sheet,
// transaction detail and delete updating every screen.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:kanso/features/activity/activity_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(KansoBottomBar),
    matching: find.text(label),
  );

  /// Text inside the Activity tab only (the Home tab stays alive behind
  /// it and shows some of the same names in Recent).
  Finder inList(String text) => find.descendant(
    of: find.byType(ActivityScreen),
    matching: find.text(text),
  );

  Future<void> openActivity(
    WidgetTester tester, {
    String tryDemo = 'Try the demo',
    String activity = 'Activity',
  }) async {
    await TestApp().pump(tester);
    await TestApp.tap(tester, find.text(tryDemo));
    await TestApp.tap(tester, tab(activity));
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).first, text);
    await tester.pump(const Duration(milliseconds: 300)); // debounce
    await TestApp.settle(tester, rounds: 5);
  }

  testWidgets('November grouped by day with day totals', (tester) async {
    await openActivity(tester);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Fri 13 Nov'), findsOneWidget);
    expect(find.text('−₺787,80'), findsOneWidget);
    expect(inList('Migros'), findsOneWidget);
    expect(inList('Coffee'), findsWidgets);
    expect(inList('Servo motors'), findsOneWidget);
  });

  testWidgets('search finds Migros whatever the case', (tester) async {
    await openActivity(tester);
    await search(tester, 'MİGROS');
    expect(inList('Migros'), findsOneWidget);
    expect(inList('Coffee'), findsNothing);
    expect(find.text('1 transaction'), findsOneWidget);

    await search(tester, 'zzz');
    expect(find.text('Nothing found'), findsOneWidget);
    await TestApp.tap(tester, find.text('Reset filters'));
    expect(inList('Migros'), findsOneWidget);
  });

  testWidgets('Turkish UI: search and chips are Turkish', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await openActivity(tester, tryDemo: 'Demoyu dene', activity: 'Hareketler');
    expect(find.text('Tümü'), findsOneWidget);
    expect(find.text('Kasım 2026'), findsOneWidget);
    // The demo's names are Turkish too (M10-DEMO-TR).
    await search(tester, 'kahve');
    expect(inList('Kahve'), findsWidgets);
    expect(inList('Migros'), findsNothing);
  });

  testWidgets('type chip and filter sheet with a live count', (tester) async {
    await openActivity(tester);
    await TestApp.tap(tester, find.text('Income'));
    expect(inList('Salary'), findsOneWidget);
    expect(inList('Migros'), findsNothing);
    await TestApp.tap(tester, find.text('All'));

    await TestApp.tap(tester, find.bySemanticsLabel('Filters'));
    expect(find.text('Filter'), findsOneWidget);
    await TestApp.tap(tester, find.text('Health').last);
    expect(find.textContaining('Show '), findsOneWidget);
    await TestApp.tap(tester, find.textContaining('Show '));
    expect(inList('Pharmacy'), findsOneWidget);
    expect(inList('Migros'), findsNothing);
  });

  testWidgets('detail of the Migros receipt, then delete: every screen '
      'updates', (tester) async {
    await openActivity(tester);
    await TestApp.tap(tester, inList('Migros'));
    expect(find.text('Transaction'), findsOneWidget);
    expect(find.text('Expense · counted in Main budget'), findsOneWidget);
    expect(find.text('Scanned · 5 items'), findsOneWidget);
    expect(find.text('Sure'), findsOneWidget);
    expect(find.text('13 Nov 2026, 18:42'), findsOneWidget);

    await TestApp.tap(tester, find.text('Delete'));
    expect(find.text('Delete this transaction?'), findsOneWidget);
    expect(
      find.text(
        'Migros · −₺642,80\nThe money goes back to Main bank and back into '
        'your budget. This can\'t be undone.',
      ),
      findsOneWidget,
    );
    await TestApp.tap(tester, find.text('Delete transaction'));

    // Back on Activity without Migros; the dashboard got the money back.
    expect(inList('Migros'), findsNothing);
    await TestApp.tap(tester, tab('Home'));
    expect(find.text('₺20.557 used'), findsOneWidget); // 21.200 − 642,80
  });

  testWidgets('month-end leftover has no Edit / Delete', (tester) async {
    await openActivity(tester);
    for (var i = 0; i < 1; i++) {
      await TestApp.tap(tester, find.bySemanticsLabel('Previous month'));
    }
    await TestApp.tap(tester, find.text('Month-end leftover'));
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Edit'), findsNothing);
  });
}
