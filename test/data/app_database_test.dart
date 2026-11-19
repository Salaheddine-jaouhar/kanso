import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart' show SqliteException;
import 'package:kanso/core/money/money.dart';
import 'package:kanso/data/db/app_database.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/category.dart';
import 'package:kanso/domain/models/transaction.dart';
import 'package:test/test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = openTestDatabase());
  tearDown(() => db.close());

  group('New database (DEC-E, DATA_MODEL §2.1–2.2)', () {
    test('has exactly the four fixed accounts', () async {
      final rows = await db.select(db.accounts).get();
      expect(
        {for (final r in rows) r.id: r.type},
        {
          Account.mainId: AccountType.main,
          Account.cashId: AccountType.cash,
          Account.savingsId: AccountType.savings,
          Account.otherId: AccountType.other,
        },
      );
    });

    test('has 12 expense + 9 income default categories, no limits, no '
        'subcategories, plus Uncategorized', () async {
      final rows = await db.select(db.categories).get();
      final normal = rows.where((r) => r.systemKey == null);
      expect(normal.where((r) => r.type == CategoryType.expense).length, 12);
      expect(normal.where((r) => r.type == CategoryType.income).length, 9);
      expect(rows.every((r) => r.monthlyLimit == null), isTrue);
      expect(rows.every((r) => r.parentId == null), isTrue);
      final unc = rows.singleWhere((r) => r.systemKey != null);
      expect(unc.systemKey, Category.uncategorizedKey);
      expect(unc.type, CategoryType.expense);
    });

    test('has no periods, transactions or settings yet', () async {
      expect(await db.select(db.periods).get(), isEmpty);
      expect(await db.select(db.transactions).get(), isEmpty);
      expect(await db.select(db.settings).get(), isEmpty);
    });

    test('createdAt is stored in UTC', () async {
      final main = await (db.select(
        db.accounts,
      )..where((a) => a.id.equals(Account.mainId))).getSingle();
      expect(main.createdAt.isUtc, isTrue);
      expect(main.createdAt, testNowUtc);
    });
  });

  group('Stored formats (DATA_MODEL §1)', () {
    test('money is whole kuruş, dates are local wall-clock text', () async {
      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: 't1',
              kind: TxnKind.expense,
              amount: const Money(64280),
              fromAccountId: const Value(Account.mainId),
              categoryId: const Value('food'),
              date: DateTime(2026, 11, 13, 18, 42),
              createdAt: testNowUtc,
              updatedAt: testNowUtc,
            ),
          );
      final raw = await db
          .customSelect('SELECT kind, amount, date FROM transactions')
          .getSingle();
      expect(raw.read<String>('kind'), 'expense');
      expect(raw.read<int>('amount'), 64280);
      // No time-zone suffix: 13 Nov stays 13 Nov everywhere.
      expect(raw.read<String>('date'), startsWith('2026-11-13T18:42:00'));
    });

    test('calendar dates are stored as YYYY-MM-DD', () async {
      await db
          .into(db.periods)
          .insert(
            PeriodsCompanion.insert(
              id: 'p1',
              startDate: DateTime(2026, 11, 1),
              endDate: DateTime(2026, 12, 1),
              baseBudget: const Money(2800000),
              createdAt: testNowUtc,
              updatedAt: testNowUtc,
            ),
          );
      final raw = await db
          .customSelect('SELECT start_date, end_date FROM periods')
          .getSingle();
      expect(raw.read<String>('start_date'), '2026-11-01');
      expect(raw.read<String>('end_date'), '2026-12-01');
    });

    test('a negative amount is refused by the database', () async {
      expect(
        db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                id: 'bad',
                kind: TxnKind.expense,
                amount: const Money(-1),
                date: DateTime(2026, 11, 13),
                createdAt: testNowUtc,
                updatedAt: testNowUtc,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('a transaction pointing at an unknown account is refused '
        '(foreign keys are on)', () async {
      expect(
        db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                id: 'bad',
                kind: TxnKind.expense,
                amount: const Money(100),
                fromAccountId: const Value('nope'),
                date: DateTime(2026, 11, 13),
                createdAt: testNowUtc,
                updatedAt: testNowUtc,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
