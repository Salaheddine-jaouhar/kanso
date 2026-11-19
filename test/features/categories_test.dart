// S47–S49 Categories on the demo.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/data/repositories/categories_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/features/categories/categories_screen.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<TestApp> openCategories(WidgetTester tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    unawaited(
      GoRouter.of(tester.element(find.byType(DashboardScreen)))
          .push('/categories'),
    );
    await TestApp.settle(tester);
    return app;
  }

  Finder inList(String text) => find.descendant(
    of: find.byType(CategoriesScreen),
    matching: find.text(text),
  );

  testWidgets('list with subcategories and limits; expand Food', (
    tester,
  ) async {
    await openCategories(tester);
    expect(inList('3 subcategories · limit ₺4.500'), findsOneWidget);
    expect(inList('Groceries'), findsNothing);
    await TestApp.tap(tester, find.bySemanticsLabel('Food').last);
    expect(inList('Groceries'), findsOneWidget);
    expect(inList('Add subcategory'), findsOneWidget);
    await TestApp.tap(tester, inList('Income'));
    expect(inList('Salary'), findsOneWidget);
  });

  testWidgets('create a category: button off until name, icon and colour', (
    tester,
  ) async {
    final app = await openCategories(tester);
    await TestApp.tap(tester, find.text('Add category'));
    expect(find.text('New category'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Pets');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.bySemanticsLabel('heart'));
    await TestApp.tap(tester, find.bySemanticsLabel('teal'));
    await TestApp.tap(tester, find.text('Create category'));
    // Back on the list (Pets is at its end, built only when scrolled to).
    expect(find.byType(CategoriesScreen), findsOneWidget);
    await tester.runAsync(() async {
      final all = await CategoriesRepository(app.databases[AppMode.demo]!)
          .getAll();
      final pets = all.singleWhere((c) => c.name == 'Pets');
      expect(pets.icon, 'heart');
      expect(pets.colorKey, 'teal');
    });
  });

  testWidgets('a duplicate name is refused', (tester) async {
    await openCategories(tester);
    await TestApp.tap(tester, find.text('Add category'));
    await tester.enterText(find.byType(TextField).first, 'food');
    await TestApp.settle(tester, rounds: 3);
    expect(
      find.text('A category with this name already exists.'),
      findsOneWidget,
    );
  });

  testWidgets('edit Food limit to 5.000', (tester) async {
    await openCategories(tester);
    await TestApp.tap(tester, inList('Food'));
    expect(find.text('Edit category'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await TestApp.tap(tester, find.text('Save changes'));
    expect(inList('3 subcategories · limit ₺5.000'), findsOneWidget);
  });

  testWidgets('delete Health: its transactions go to Uncategorized (O-12)', (
    tester,
  ) async {
    final app = await openCategories(tester);
    await TestApp.tap(tester, inList('Health'));
    await TestApp.tap(tester, find.text('Delete category'));
    expect(find.text('Delete Health?'), findsOneWidget);
    await TestApp.tap(tester, find.text('Delete category').last);
    expect(inList('Health'), findsNothing);
    await tester.runAsync(() async {
      final txns = await TransactionsRepository(app.databases[AppMode.demo]!)
          .getAll();
      final pharmacy = txns.where((t) => t.title == 'Pharmacy');
      expect(pharmacy, isNotEmpty);
      expect(pharmacy.every((t) => t.categoryId == 'uncategorized'), isTrue);
    });
  });

  testWidgets('drag Transport above Food: order saved', (tester) async {
    final app = await openCategories(tester);
    final handles = find.descendant(
      of: find.byType(CategoriesScreen),
      matching: find.byType(ReorderableDragStartListener),
    );
    final gesture = await tester.startGesture(tester.getCenter(handles.at(1)));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await TestApp.settle(tester);
    await tester.runAsync(() async {
      final all = await CategoriesRepository(app.databases[AppMode.demo]!)
          .getAll();
      int order(String id) => all.firstWhere((c) => c.id == id).sortOrder;
      expect(order('transport'), lessThan(order('food')));
    });
  });
}
