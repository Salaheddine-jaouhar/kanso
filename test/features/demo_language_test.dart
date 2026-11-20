// M10-DEMO-TR: the demo's names follow the app's language; names the
// user typed stay as they are; real data is never renamed.
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/data/demo/demo_names.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<List<String>> names(
    WidgetTester tester,
    TestApp app,
    String sql,
  ) async => [
    for (final r in (await tester.runAsync(
      () => app.databases[AppMode.demo]!.customSelect(sql).get(),
    ))!)
      r.read<String>('n'),
  ];

  testWidgets('Turkish phone: the demo opens with Turkish names', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Demoyu dene'));
    final accounts = await names(tester, app, 'SELECT name n FROM accounts');
    expect(accounts, containsAll(['Ana banka', 'Nakit', 'Birikim']));
    final bills = await names(tester, app, 'SELECT name n FROM recurring');
    expect(
      bills,
      containsAll(['Kredi', 'Telefon faturası', 'Kira', 'Netflix']),
    );
    final cats = await names(tester, app, 'SELECT name n FROM categories');
    expect(cats, containsAll(['Yemek', 'Market', 'Ulaşım', 'Maaş']));
    expect(cats, isNot(contains('Food')));
    await TestApp.tap(tester, find.text('Bütçe'));
    expect(find.text('Yemek'), findsWidgets);
  });

  testWidgets('switching the language in Settings renames the demo, and '
      'back again; a name the user typed stays', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    await tester.runAsync(
      () => app.databases[AppMode.demo]!.customStatement(
        "UPDATE categories SET name = 'My snacks' WHERE id = 'fun'",
      ),
    );
    await TestApp.tap(tester, find.text('More'));
    await TestApp.tap(tester, find.text('Settings'));
    await TestApp.tap(tester, find.text('Language'));
    await TestApp.tap(tester, find.text('Türkçe'));
    var cats = await names(tester, app, 'SELECT name n FROM categories');
    expect(cats, containsAll(['Yemek', 'Faturalar', 'My snacks']));

    await TestApp.tap(tester, find.text('Dil'));
    await TestApp.tap(tester, find.text('English'));
    cats = await names(tester, app, 'SELECT name n FROM categories');
    expect(cats, containsAll(['Food', 'Bills', 'My snacks']));
    expect(cats, isNot(contains('Yemek')));
  });

  test('every translation goes both ways (no two English names share a '
      'Turkish one, unless they are the same word)', () {
    final seen = <String, String>{};
    for (final e in DemoNames.turkish.entries) {
      expect(DemoNames.name(e.key, 'tr'), e.value);
      final earlier = seen[e.value];
      expect(earlier, isNull, reason: '${e.key} and $earlier → ${e.value}');
      seen[e.value] = e.key;
    }
  });
}
