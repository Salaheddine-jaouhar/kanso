// "Try the demo" path (DATA_MODEL §4.3): the JSON goes into a demo
// database, is read back through the repositories, and must give exactly
// the DATA_MODEL §4.4 numbers — the same checks as the engine tests.

import 'package:kanso/data/db/app_database.dart';
import 'package:kanso/data/demo/demo_dataset.dart';
import 'package:kanso/data/demo/demo_seeder.dart';
import 'package:kanso/data/repositories/budget_data_repository.dart';
import 'package:kanso/data/repositories/periods_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/data/startup/app_start_service.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

import '../helpers/demo_budget_data.dart';
import '../helpers/demo_expectations.dart';
import '../helpers/test_database.dart';

void main() {
  final dataset = DemoDataset.parse(demoJson());

  Future<DemoFixture> readBack(AppDatabase db) async => DemoFixture.of(
    await BudgetDataRepository(db).load(),
    await PeriodsRepository(db).getAll(),
  );

  group('From the demo database', () {
    late AppDatabase db;
    late DemoFixture fromDb;
    setUpAll(() async {
      db = openTestDatabase();
      await DemoSeeder(db).seed(dataset);
      fromDb = await readBack(db);
    });
    tearDownAll(() => db.close());

    demoNumberTests(() => fromDb);
  });

  group('Demo seeder', () {
    late AppDatabase db;
    setUp(() => db = openTestDatabase());
    tearDown(() => db.close());

    test('loads every row of the file', () async {
      await DemoSeeder(db).seed(dataset);
      final d = await readBack(db);
      expect(d.data.transactions.length, 218);
      expect(d.data.accounts.length, 4 + 3 + 1); // fixed + goals + wallet
      expect(d.data.recurring.length, 8);
      expect(d.data.debts.length, 4);
      expect(d.periods.length, 9); // Mar–Nov
      expect(d.data.occurrences.length, 8 * 9);
      // Nov: 4 paid, linked to their payments; 4 upcoming.
      final nov = d.data.occurrences.where(
        (o) => d.november.range.contains(o.dueDate),
      );
      final paid = nov.where((o) => o.status == OccurrenceStatus.paid);
      expect(paid.length, 4);
      for (final o in paid) {
        final t = d.data.transactionsById[o.paidTransactionId]!;
        expect(t.occurrenceId, o.id);
      }
      // Mar–Oct are all paid.
      expect(
        d.data.occurrences
            .where((o) => !d.november.range.contains(o.dueDate))
            .every((o) => o.status == OccurrenceStatus.paid),
        isTrue,
      );
    });

    test('the Migros receipt: 5 items, ₺642,80, matches', () async {
      await DemoSeeder(db).seed(dataset);
      final txns = await TransactionsRepository(db).getAll();
      final migros = txns.singleWhere((t) => t.items.isNotEmpty);
      expect(migros.title, 'Migros');
      expect(migros.items.length, 5);
      final receipt = await TransactionsRepository(db).receiptOf(migros.id);
      expect(receipt!.itemsTotal, migros.amount);
      expect(receipt.printedTotal, migros.amount);
      expect(receipt.savedItemsTotal, isFalse);
    });

    test('settings: name, month start day, currency', () async {
      await DemoSeeder(db).seed(dataset);
      final s = await SettingsRepository(db).getAll();
      expect(s[SettingKeys.userName], 'Salaheddine');
      expect(s.integer(SettingKeys.monthStartDay), 1);
      expect(s[SettingKeys.currency], 'TRY');
      expect(s.flag(SettingKeys.hideAmounts), isFalse);
    });

    test('loading twice starts fresh (no duplicates)', () async {
      await DemoSeeder(db).seed(dataset);
      await TransactionsRepository(db).add(
        Txn(
          id: 'extra',
          kind: TxnKind.expense,
          amount: dataset.transactions.first.amount,
          date: demoToday,
          fromAccountId: 'main',
          categoryId: 'food',
        ),
      );
      await DemoSeeder(db).seed(dataset);
      final d = await readBack(db);
      expect(d.data.transactions.length, 218);
      expect(d.data.transactionsById['extra'], isNull);
    });

    test('app start at the demo clock changes nothing (no month-end, no '
        'new period, no new-month card)', () async {
      await DemoSeeder(db).seed(dataset);
      final result = await AppStartService(db).run(dataset.clock);
      expect(result.createdPeriods, isEmpty);
      expect(result.monthEndMoves, isEmpty);
      expect(result.showNewMonthCard, isFalse);
      expect(result.currentPeriod!.range.start, DateTime(2026, 11));
      final d = await readBack(db);
      expect(d.data.transactions.length, 218);
      expect(d.data.occurrences.length, 72);
    });
  });
}
