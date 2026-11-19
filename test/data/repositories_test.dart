// Repository tests on an in-memory database (ARCHITECTURE §5): writes,
// cascade delete, soft delete, and live updates.

import 'dart:async';

import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/db/app_database.dart';
import 'package:kanso/data/repositories/accounts_repository.dart';
import 'package:kanso/data/repositories/budget_data_repository.dart';
import 'package:kanso/data/repositories/categories_repository.dart';
import 'package:kanso/data/repositories/recurring_repository.dart';
import 'package:kanso/data/repositories/settings_repository.dart';
import 'package:kanso/data/repositories/transactions_repository.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/category.dart';
import 'package:kanso/domain/models/receipt.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late TransactionsRepository txns;
  setUp(() {
    db = openTestDatabase();
    txns = TransactionsRepository(db);
  });
  tearDown(() => db.close());

  Txn expense(String id, int lira, {String category = 'food'}) => Txn(
    id: id,
    kind: TxnKind.expense,
    amount: Money.lira(lira),
    date: DateTime(2026, 11, 13, 18, 42),
    fromAccountId: Account.mainId,
    categoryId: category,
  );

  final rent = Recurring(
    id: 'rent',
    name: 'Rent',
    amount: const Money.lira(5000),
    repeat: RepeatEvery.monthly,
    dayOfMonth: 28,
    categoryId: 'home',
    paidFromAccountId: Account.mainId,
    startDate: DateTime(2026, 11),
  );
  final rentNov = Occurrence(
    id: 'rent_2026-11-28',
    recurringId: 'rent',
    dueDate: DateTime(2026, 11, 28),
    plannedAmount: const Money.lira(5000),
  );

  group('Transactions', () {
    test('a saved transaction reads back unchanged', () async {
      final t = expense('t1', 120).copyWith(title: 'Migros', note: 'Weekly');
      await txns.add(t);
      final back = (await txns.getAll()).single;
      expect(back.amount, const Money.lira(120));
      expect(back.date, DateTime(2026, 11, 13, 18, 42));
      expect(back.title, 'Migros');
      expect(back.note, 'Weekly');
      expect(back.kind, TxnKind.expense);
    });

    test('a receipt with items is saved in one go, and deleting the '
        'transaction deletes its items and receipt (cascade)', () async {
      final t = expense('t1', 0).copyWith(
        amount: const Money(64280),
        items: const [
          TxnItem(
            id: 'i1',
            name: 'Milk 1L',
            amount: Money(4250),
            categoryId: 'food',
          ),
          TxnItem(
            id: 'i2',
            name: 'KRM 250',
            amount: Money(60030),
            categoryId: 'personal_care',
            confidence: ItemConfidence.needsYou,
            sortOrder: 1,
          ),
        ],
      );
      await txns.add(
        t,
        receipt: Receipt(
          id: 'r1',
          transactionId: 't1',
          merchant: 'Migros',
          receiptDate: t.date,
          itemsTotal: const Money(64280),
          printedTotal: const Money(64280),
        ),
      );
      final back = (await txns.getAll()).single;
      expect(back.items.map((i) => i.name), ['Milk 1L', 'KRM 250']);
      expect(back.items.last.confidence, ItemConfidence.needsYou);
      expect(await txns.receiptOf('t1'), isNotNull);

      await txns.delete('t1');
      expect(await txns.getAll(), isEmpty);
      expect(await db.select(db.transactionItems).get(), isEmpty);
      expect(await db.select(db.receipts).get(), isEmpty);
    });

    test(
      'a failed save leaves nothing behind (one database transaction)',
      () async {
        final bad = expense('t1', 100).copyWith(
          items: const [
            TxnItem(
              id: 'i1',
              name: 'x',
              amount: Money(100),
              categoryId: 'nope',
            ),
          ],
        );
        await expectLater(txns.add(bad), throwsA(anything));
        expect(await txns.getAll(), isEmpty);
      },
    );

    test('editing replaces the amount and the items', () async {
      await txns.add(
        expense('t1', 100).copyWith(
          items: const [
            TxnItem(
              id: 'a',
              name: 'A',
              amount: Money(10000),
              categoryId: 'food',
            ),
          ],
        ),
      );
      await txns.update(
        expense('t1', 80).copyWith(
          items: const [
            TxnItem(id: 'b', name: 'B', amount: Money(8000), categoryId: 'fun'),
          ],
        ),
      );
      final back = (await txns.getAll()).single;
      expect(back.amount, const Money.lira(80));
      expect(back.items.single.name, 'B');
    });

    test('the month-end leftover can be neither edited nor deleted '
        '(FINANCIAL_LOGIC §13)', () async {
      final leftover = Txn(
        id: 'me',
        kind: TxnKind.monthEnd,
        amount: const Money.lira(1200),
        date: DateTime(2026, 10, 31, 23, 59),
        fromAccountId: Account.mainId,
        toAccountId: Account.savingsId,
        isSystem: true,
      );
      await txns.add(leftover);
      expect(() => txns.delete('me'), throwsStateError);
      expect(
        () => txns.update(leftover.copyWith(amount: const Money.lira(1))),
        throwsStateError,
      );
      expect((await txns.getAll()).single.amount, const Money.lira(1200));
    });

    test('paying a recurring occurrence marks it paid; deleting the '
        'payment makes it upcoming again (§13)', () async {
      final recurring = RecurringRepository(db);
      await recurring.add(rent);
      await recurring.addMissingOccurrences([rentNov]);
      await txns.add(
        expense(
          'pay',
          5000,
          category: 'home',
        ).copyWith(occurrenceId: rentNov.id),
      );
      var occ = (await recurring.getOccurrences()).single;
      expect(occ.status, OccurrenceStatus.paid);
      expect(occ.paidTransactionId, 'pay');

      await txns.delete('pay');
      occ = (await recurring.getOccurrences()).single;
      expect(occ.status, OccurrenceStatus.upcoming);
      expect(occ.paidTransactionId, isNull);
    });
  });

  group('Recurring', () {
    test('adding the same occurrences twice makes no copies and keeps '
        '"paid"', () async {
      final recurring = RecurringRepository(db);
      await recurring.add(rent);
      await recurring.addMissingOccurrences([rentNov]);
      await txns.add(
        expense(
          'pay',
          5000,
          category: 'home',
        ).copyWith(occurrenceId: rentNov.id),
      );
      await recurring.addMissingOccurrences([rentNov]);
      final all = await recurring.getOccurrences();
      expect(all.length, 1);
      expect(all.single.status, OccurrenceStatus.paid);
    });

    test(
      'skip, and stopping a payment removes only its upcoming dates',
      () async {
        final recurring = RecurringRepository(db);
        await recurring.add(rent);
        final dec = Occurrence(
          id: 'rent_2026-12-28',
          recurringId: 'rent',
          dueDate: DateTime(2026, 12, 28),
          plannedAmount: const Money.lira(5000),
        );
        await recurring.addMissingOccurrences([rentNov, dec]);
        await recurring.skipOccurrence(rentNov.id);
        await recurring.softDelete('rent');
        final all = await recurring.getOccurrences();
        expect(all.single.id, rentNov.id); // skipped one stays (history)
        expect(all.single.status, OccurrenceStatus.skipped);
        expect((await recurring.getAll()).single.deletedAt, isNotNull);
      },
    );
  });

  group('Soft delete', () {
    test('built-in accounts cannot be deleted; a goal is hidden but its '
        'history stays', () async {
      final accounts = AccountsRepository(db);
      for (final id in AccountsRepository.fixedIds) {
        expect(() => accounts.softDelete(id), throwsStateError);
      }
      await accounts.add(
        const Account(
          id: 'g1',
          type: AccountType.goal,
          name: 'Laptop',
          icon: 'laptop',
          goalTarget: Money.lira(30000),
        ),
      );
      await txns.add(
        Txn(
          id: 'm',
          kind: TxnKind.transfer,
          amount: const Money.lira(500),
          date: DateTime(2026, 11, 2),
          fromAccountId: Account.mainId,
          toAccountId: 'g1',
        ),
      );
      await accounts.softDelete('g1');
      final g = (await accounts.getAll()).singleWhere((a) => a.id == 'g1');
      expect(g.isDeleted, isTrue);
      expect((await txns.getAll()).single.toAccountId, 'g1');
    });

    test('deleting a category: subcategories go too, their transactions '
        'and receipt lines move to Uncategorized (O-12)', () async {
      final cats = CategoriesRepository(db);
      await cats.add(
        const Category(
          id: 'food.coffee',
          type: CategoryType.expense,
          name: 'Coffee',
          icon: 'food',
          colorKey: 'forest',
          parentId: 'food',
        ),
      );
      await txns.add(expense('a', 50, category: 'food.coffee'));
      await txns.add(
        expense('b', 30, category: 'fun').copyWith(
          items: const [
            TxnItem(
              id: 'i',
              name: 'Tea',
              amount: Money(3000),
              categoryId: 'food',
            ),
          ],
        ),
      );
      await cats.softDelete('food');

      final all = await cats.getAll();
      expect(all.firstWhere((c) => c.id == 'food').isDeleted, isTrue);
      expect(all.firstWhere((c) => c.id == 'food.coffee').isDeleted, isTrue);
      final back = {for (final t in await txns.getAll()) t.id: t};
      expect(back['a']!.categoryId, 'uncategorized');
      expect(back['b']!.categoryId, 'fun'); // not touched
      expect(back['b']!.items.single.categoryId, 'uncategorized');
      expect(() => cats.softDelete('uncategorized'), throwsStateError);
    });
  });

  group('Settings', () {
    test('set, read typed, remove', () async {
      final s = SettingsRepository(db);
      await s.set(SettingKeys.userName, 'Salaheddine');
      await s.setInt(SettingKeys.monthStartDay, 15);
      await s.setBool(SettingKeys.hideAmounts, true);
      await s.setInt(SettingKeys.monthStartDay, 31); // overwrite
      final all = await s.getAll();
      expect(all[SettingKeys.userName], 'Salaheddine');
      expect(all.integer(SettingKeys.monthStartDay), 31);
      expect(all.flag(SettingKeys.hideAmounts), isTrue);
      expect(await s.monthStartDay(), 31);
      await s.set(SettingKeys.userName, null);
      expect(await s.get(SettingKeys.userName), isNull);
    });
  });

  group('Live updates', () {
    test('the budget data stream gives a new snapshot after a save', () async {
      final snapshots = <int>[];
      final first = Completer<void>();
      final done = Completer<void>();
      final sub = BudgetDataRepository(db).watch().listen((d) {
        snapshots.add(d.transactions.length);
        if (!first.isCompleted) first.complete();
        if (d.transactions.length == 1 && !done.isCompleted) done.complete();
      });
      await first.future; // the screen has its first numbers
      await txns.add(expense('t1', 10));
      await done.future.timeout(const Duration(seconds: 5));
      await sub.cancel();
      expect(snapshots.first, 0);
      expect(snapshots.last, 1);
    });
  });
}
