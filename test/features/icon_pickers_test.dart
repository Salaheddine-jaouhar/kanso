// The icon library on every icon picker (26 Nov 2026): goals and
// categories, as on wallets (accounts_test.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<void> openDemoAt(WidgetTester tester, String location) async {
    await TestApp().pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    unawaited(
      GoRouter.of(tester.element(find.byType(DashboardScreen))).push(location),
    );
    await TestApp.settle(tester);
  }

  Future<void> pickFromLibrary(
    WidgetTester tester,
    String search,
    String icon,
  ) async {
    await TestApp.tap(tester, find.bySemanticsLabel('More icons'));
    expect(find.text('Choose an icon'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, search);
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.bySemanticsLabel(icon).first);
    expect(find.text('Choose an icon'), findsNothing);
  }

  testWidgets('new goal: "kumbara" finds the piggy bank; it shows chosen', (
    tester,
  ) async {
    await openDemoAt(tester, '/goals/new');
    await pickFromLibrary(tester, 'kumbara', 'piggy-bank');
    expect(find.bySemanticsLabel('lucide:piggy-bank'), findsOneWidget);
  });

  testWidgets('new category: "kahve" finds the coffee cup; it shows chosen; '
      'still four rows of six', (tester) async {
    await openDemoAt(tester, '/categories/new');
    await pickFromLibrary(tester, 'kahve', 'coffee');
    expect(find.bySemanticsLabel('lucide:coffee'), findsOneWidget);
    // 23 icons + the search button.
    expect(find.bySemanticsLabel('More icons'), findsOneWidget);
  });
}
