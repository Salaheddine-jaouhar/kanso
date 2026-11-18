// App-level checks: the app starts, follows the language, the demo clock.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/kanso_app.dart';
import 'package:kanso/core/clock.dart';
import 'package:kanso/core/widgets/kanso_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_kanso.dart';

void main() {
  testWidgets('App starts (debug build opens the component gallery)', (
    tester,
  ) async {
    tester.view.physicalSize = phoneSize * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const ProviderScope(child: KansoApp()));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Component gallery'), findsOneWidget);
    // Bottom bar tab (the category grid also has a "Home" tile).
    expect(
      find.descendant(
        of: find.byType(KansoBottomBar),
        matching: find.text('Home'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('App shows Turkish text when the phone is in Turkish', (
    tester,
  ) async {
    tester.view.physicalSize = phoneSize * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(const ProviderScope(child: KansoApp()));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Ana sayfa'), findsOneWidget);
    expect(find.text('Bütçe'), findsOneWidget);
  });

  test('Demo clock is frozen at 16 Nov 2026, 20:15', () {
    expect(FixedClock.demo.now(), DateTime(2026, 11, 16, 20, 15));
  });
}
