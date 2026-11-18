// Milestone 0 sample tests: prove `flutter test` runs and the app starts.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/kanso_app.dart';
import 'package:kanso/core/clock.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('App starts and shows "Kanso"', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KansoApp()));
    await tester.pumpAndSettle();

    expect(find.text('Kanso'), findsOneWidget);
  });

  testWidgets('App shows Turkish text when the phone is in Turkish', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(const ProviderScope(child: KansoApp()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Türkçe harfler'), findsOneWidget);
  });

  test('Demo clock is frozen at 16 Nov 2026, 20:15', () {
    expect(FixedClock.demo.now(), DateTime(2026, 11, 16, 20, 15));
  });
}
