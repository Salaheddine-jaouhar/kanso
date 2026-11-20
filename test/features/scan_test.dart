// S20–S26 receipt scanning through the real screens: demo receipt, real
// OCR text (faked: ML Kit does not run in widget tests), mismatch (DEC-F),
// "Remember this", not read, edit a saved receipt.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kanso/app/app_mode.dart';
import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/repositories/budget_data_repository.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/rules_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/domain/budget/budget_engine.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:kanso/features/add_transaction/add_transaction_screen.dart';
import 'package:kanso/features/dashboard/dashboard_screen.dart';
import 'package:kanso/features/scan/review_receipt_screen.dart';
import 'package:kanso/features/scan/scan_camera_screen.dart';
import 'package:kanso/features/scan/scan_failed_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  void push(WidgetTester tester, String location) => unawaited(
    GoRouter.of(tester.element(find.byType(DashboardScreen))).push(location),
  );

  Future<TestApp> openDemoScan(WidgetTester tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    push(tester, '/scan');
    await TestApp.settle(tester);
    return app;
  }

  Future<TestApp> openRealScan(
    WidgetTester tester, {
    String? ocr,
    String? photo = '/tmp/receipt.jpg',
  }) async {
    final app = TestApp(
      flags: MemoryFlagsStore(activeMode: 'real', realSetupDone: true),
      ocrText: ocr,
      galleryPhoto: photo,
    );
    await app.pump(tester);
    final db = app.databases[AppMode.real]!;
    await tester.runAsync(() async {
      await SettingsRepository(db).setInt(SettingKeys.monthStartDay, 1);
      await PeriodsRepository(db).add(
        BudgetPeriod(
          id: 'p',
          range: periodContaining(TestApp.realNow, 1),
          baseBudget: const Money.lira(28000),
          newMonthCardShown: true,
        ),
      );
    });
    await TestApp.settle(tester);
    push(tester, '/scan');
    await TestApp.settle(tester);
    return app;
  }

  Finder inReview(String text) => find.descendant(
    of: find.byType(ReviewReceiptScreen),
    matching: find.text(text),
  );

  Future<void> shutter(WidgetTester tester) async {
    await tester.tap(find.text('Use demo receipt'));
    await TestApp.settle(tester, rounds: 60);
  }

  testWidgets(
    'demo: Use demo receipt → reading → designed review → save with a '
    'remembered category',
    (tester) async {
      final app = await openDemoScan(tester);
      expect(find.byType(ScanCameraScreen), findsOneWidget);
      expect(
        find.text('Fit the whole receipt inside the frame'),
        findsOneWidget,
      );
      expect(find.text('Use demo receipt'), findsOneWidget);

      await tester.tap(find.text('Use demo receipt'));
      await TestApp.settle(tester, rounds: 3);
      expect(find.text('Reading your receipt'), findsOneWidget);
      expect(find.text('Photo captured'), findsOneWidget);
      await TestApp.settle(tester, rounds: 60);

      expect(find.byType(ReviewReceiptScreen), findsOneWidget);
      expect(inReview('Migros'), findsOneWidget);
      expect(inReview('16 Nov 2026 · 18:42'), findsOneWidget);
      expect(
        find.textContaining('5 found', findRichText: true),
        findsOneWidget,
      );
      expect(
        inReview(
          '1 item needs your eye. We couldn\'t read it clearly, so nothing '
          'has been guessed for it.',
        ),
        findsOneWidget,
      );
      expect(inReview('“KRM 250”'), findsOneWidget);
      expect(inReview('Please check'), findsOneWidget);
      expect(inReview('Sure'), findsNWidgets(3));
      expect(inReview('Totals match'), findsOneWidget);
      expect(inReview('₺642,80'), findsOneWidget);

      await TestApp.tap(tester, inReview('Choose a category'));
      expect(find.text('Choose category'), findsOneWidget);
      expect(find.text('“KRM 250” · ₺360,00'), findsOneWidget);
      expect(
        find.text('Use this category for “KRM 250” next time'),
        findsOneWidget,
      );
      await TestApp.tap(tester, find.text('Personal care').last);
      await TestApp.tap(tester, find.text('Apply'));
      expect(inReview('Needs you'), findsNothing);

      final before = await _remaining(app, tester);
      await TestApp.tap(tester, find.text('Confirm & Save'));
      expect(find.byType(ReviewReceiptScreen), findsNothing);
      expect(find.byType(ScanCameraScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);

      await tester.runAsync(() async {
        final db = app.databases[AppMode.demo]!;
        final data = await BudgetDataRepository(db).load();
        final t = data.transactions.lastWhere(
          (t) => t.title == 'Migros' && t.items.length == 5,
        );
        expect(t.amount, const Money(64280));
        expect(t.kind, TxnKind.expense);
        expect(t.fromAccountId, 'main');
        expect(t.items.last.categoryId, 'personal_care');
        final receipt = await TransactionsRepository(db).receiptOf(t.id);
        expect(receipt!.printedTotal, const Money(64280));
        expect(receipt.savedItemsTotal, isFalse);
        expect(receipt.imagePath, isNull); // the demo receipt has no photo
        expect(
          (await RulesRepository(db).getAll())['krm 250'],
          'personal_care',
        );
      });
      expect(await _remaining(app, tester), before - const Money(64280));
    },
  );

  testWidgets('mismatch: delete a line → Missing; add it back → match; '
      'saving a mismatch saves the items total with a toast (DEC-F)', (
    tester,
  ) async {
    final app = await openDemoScan(tester);
    await shutter(tester);

    await TestApp.tap(tester, inReview('Chocolate bar'));
    expect(find.text('Edit item'), findsOneWidget);
    await TestApp.tap(tester, find.text('Delete item'));
    expect(inReview('Totals don\'t match'), findsOneWidget);
    expect(
      inReview('Items add up to ₺604,40 · receipt says ₺642,80'),
      findsOneWidget,
    );
    expect(inReview('Missing'), findsOneWidget);
    expect(inReview('₺38,40'), findsOneWidget);

    await TestApp.tap(tester, inReview('Add missing item'));
    expect(find.text('Add item'), findsWidgets);
    expect(find.text('₺38,40'), findsWidgets); // price prefilled
    await tester.enterText(find.byType(TextField).first, 'Chocolate');
    await TestApp.settle(tester, rounds: 2);
    await TestApp.tap(tester, find.text('Save item'));
    expect(inReview('Totals match'), findsOneWidget);

    // Delete Bread: now the receipt says more than the items; save anyway.
    await TestApp.tap(tester, inReview('Bread'));
    await TestApp.tap(tester, find.text('Delete item'));
    await tester.tap(find.text('Confirm & Save'));
    // The toast stays 2.5 s: look before the usual 4 s settle ends.
    await TestApp.settle(tester, rounds: 10);
    expect(find.text('Saved ₺630,80, the items total'), findsOneWidget);
    await TestApp.settle(tester);
    await tester.runAsync(() async {
      final db = app.databases[AppMode.demo]!;
      final data = await BudgetDataRepository(db).load();
      final t = data.transactions.lastWhere((t) => t.title == 'Migros');
      expect(t.amount, const Money(63080));
      final r = await TransactionsRepository(db).receiptOf(t.id);
      expect(r!.savedItemsTotal, isTrue);
      expect(r.printedTotal, const Money(64280));
    });
  });

  testWidgets('"Use items total" removes the warning', (tester) async {
    await openDemoScan(tester);
    await shutter(tester);
    await TestApp.tap(tester, inReview('Bread'));
    await TestApp.tap(tester, find.text('Delete item'));
    await TestApp.tap(tester, inReview('Use items total'));
    expect(inReview('Totals match'), findsOneWidget);
    expect(inReview('₺630,80'), findsOneWidget);
  });

  testWidgets('real mode, gallery photo: OCR text → suggestions; a '
      'remembered name is Sure next time', (tester) async {
    const receipt = '''
MİGROS TİCARET A.Ş.
TARİH : 18.11.2026  SAAT : 09:30
SÜT 1L  %1  *42,50
XQZ KRM  %20  *60,00
TOPLAM  *102,50
''';
    final app = await openRealScan(tester, ocr: receipt);
    await TestApp.tap(tester, find.text('Gallery'));
    await TestApp.settle(tester, rounds: 40);

    expect(inReview('Migros'), findsOneWidget);
    expect(inReview('18 Nov 2026 · 09:30'), findsOneWidget);
    expect(inReview('SÜT 1L'), findsOneWidget);
    expect(inReview('Food'), findsOneWidget);
    expect(inReview('“XQZ KRM”'), findsOneWidget);
    expect(inReview('Totals match'), findsOneWidget);

    await TestApp.tap(tester, inReview('Choose a category'));
    await TestApp.tap(tester, find.text('Home').last);
    await TestApp.tap(tester, find.text('Apply'));
    await TestApp.tap(tester, find.text('Confirm & Save'));
    expect(app.keptPhotos, ['/tmp/receipt.jpg']);
    // M10: the temporary copy is thrown away once it is kept.
    expect(app.discardedTemp, contains('/tmp/receipt.jpg'));

    // Second scan of the same receipt: the rule makes it "Sure".
    push(tester, '/scan');
    await TestApp.settle(tester);
    await TestApp.tap(tester, find.text('Gallery'));
    await TestApp.settle(tester, rounds: 40);
    expect(inReview('XQZ KRM'), findsOneWidget);
    expect(inReview('Home'), findsOneWidget);
    expect(inReview('Sure'), findsNWidgets(2));
    expect(inReview('Needs you'), findsNothing);
  });

  testWidgets('nothing readable → S22; Retake → camera; Enter manually → '
      'Add Expense', (tester) async {
    await openRealScan(tester, ocr: 'blurry\n###');
    await TestApp.tap(tester, find.text('Gallery'));
    await TestApp.settle(tester, rounds: 40);
    expect(find.byType(ScanFailedScreen), findsOneWidget);
    expect(find.text('We couldn\'t read this one'), findsOneWidget);
    expect(find.text('For a better scan'), findsOneWidget);
    // The user's photo is shown sharp (M8-SHARP).
    expect(find.byType(ImageFiltered), findsNothing);

    await TestApp.tap(tester, find.text('Retake Photo'));
    expect(find.byType(ScanCameraScreen), findsOneWidget);
    expect(find.byType(ScanFailedScreen), findsNothing);

    await TestApp.tap(tester, find.text('Gallery'));
    await TestApp.settle(tester, rounds: 40);
    await TestApp.tap(tester, find.text('Enter manually instead'));
    expect(find.byType(AddTransactionScreen), findsOneWidget);
    expect(find.byType(ScanCameraScreen), findsNothing);
  });

  testWidgets('Cancel while reading → back to the camera, nothing saved', (
    tester,
  ) async {
    await openDemoScan(tester);
    await tester.tap(find.text('Use demo receipt'));
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Cancel'));
    await TestApp.settle(tester, rounds: 40);
    expect(find.byType(ScanCameraScreen), findsOneWidget);
    expect(find.byType(ReviewReceiptScreen), findsNothing);
  });

  testWidgets('Manual on the camera → Add Expense replaces the scanner', (
    tester,
  ) async {
    await openDemoScan(tester);
    await TestApp.tap(tester, find.text('Manual'));
    expect(find.byType(AddTransactionScreen), findsOneWidget);
    expect(find.byType(ScanCameraScreen), findsNothing);
  });

  testWidgets('edit a saved receipt from its detail (S33)', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    push(tester, '/transaction/t0198');
    await TestApp.settle(tester);
    await TestApp.tap(tester, find.text('Edit'));
    expect(find.byType(ReviewReceiptScreen), findsOneWidget);
    expect(inReview('Olive oil 1L'), findsOneWidget);
    expect(find.bySemanticsLabel('Scan again'), findsNothing);

    await TestApp.tap(tester, inReview('Cheese 500g'));
    await TestApp.tap(tester, find.text('Delete item'));
    await TestApp.tap(tester, find.text('Confirm & Save'));
    expect(find.byType(ReviewReceiptScreen), findsNothing);
    await tester.runAsync(() async {
      final data = await BudgetDataRepository(app.databases[AppMode.demo]!)
          .load();
      final t = data.transactions.singleWhere((t) => t.id == 't0198');
      expect(t.items.length, 4);
      expect(t.amount, const Money(64280 - 26000));
    });
  });

  testWidgets('Scan Receipt from a half-filled Add: "Discard changes?" '
      'first, then the camera replaces Add', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Try the demo'));
    push(tester, '/add?type=expense');
    await TestApp.settle(tester);
    await tester.enterText(find.byType(TextField).first, '100');
    await TestApp.settle(tester, rounds: 3);
    await TestApp.tap(tester, find.text('Scan Receipt'));
    expect(find.text('Discard changes?'), findsOneWidget);
    await TestApp.tap(tester, find.text('Discard'));
    expect(find.byType(ScanCameraScreen), findsOneWidget);
    expect(find.byType(AddTransactionScreen), findsNothing);
    // Close goes back to whoever opened Add.
    await TestApp.tap(tester, find.bySemanticsLabel('Close'));
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(ScanCameraScreen), findsNothing);
  });

  testWidgets('Turkish: camera, review, Fazla, edit/add item sheets', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final app = TestApp();
    await app.pump(tester);
    await TestApp.tap(tester, find.text('Demoyu dene'));
    push(tester, '/scan');
    await TestApp.settle(tester);
    expect(find.text('Fiş tara'), findsOneWidget);
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Elle gir'), findsOneWidget);

    await tester.tap(find.text('Demo fişini kullan'));
    await TestApp.settle(tester, rounds: 3);
    expect(find.text('Fişin okunuyor'), findsOneWidget);
    await TestApp.settle(tester, rounds: 60);

    expect(find.text('Fişi kontrol et'), findsOneWidget);
    expect(inReview('Sizi bekliyor'), findsOneWidget);
    expect(inReview('Toplamlar tutuyor'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Mağaza adını düzenle')),
      findsOneWidget,
    );

    await TestApp.tap(tester, inReview('Ürün ekle'));
    expect(find.text('Ürün ekle'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, 'Poşet');
    await tester.enterText(find.byType(TextField).at(1), '1,50');
    await TestApp.settle(tester, rounds: 2);
    await TestApp.tap(tester, find.text('Ürünü kaydet'));
    expect(inReview('Toplamlar tutmuyor'), findsOneWidget);
    expect(inReview('Fazla'), findsOneWidget);
    expect(inReview('Ürün toplamını kullan'), findsOneWidget);
    expect(inReview('Eksik ürünü ekle'), findsNothing);

    // The demo's names follow the language (M10-DEMO-TR).
    await TestApp.tap(tester, inReview('Ekmek'));
    expect(find.text('Ürünü düzenle'), findsOneWidget);
    expect(find.text('Ürünü sil'), findsOneWidget);
  });
}

Future<Money> _remaining(TestApp app, WidgetTester tester) async {
  late Money remaining;
  await tester.runAsync(() async {
    final db = app.databases[AppMode.demo]!;
    final data = await BudgetDataRepository(db).load();
    final periods = await PeriodsRepository(db).getAll();
    remaining = BudgetEngine(data)
        .periodFigures(periods.last, today: DateTime(2026, 11, 16, 20, 15))
        .remaining;
  });
  return remaining;
}
