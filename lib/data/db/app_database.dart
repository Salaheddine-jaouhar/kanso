import 'package:drift/drift.dart';

import '../../core/money/money.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';
import '../../domain/models/debt.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/transaction.dart';
import 'converters.dart';
import 'default_data.dart';
import 'tables/accounts_table.dart';
import 'tables/categories_table.dart';
import 'tables/category_rules_table.dart';
import 'tables/debts_table.dart';
import 'tables/periods_table.dart';
import 'tables/receipts_table.dart';
import 'tables/recurring_table.dart';
import 'tables/settings_table.dart';
import 'tables/transaction_items_table.dart';
import 'tables/transactions_table.dart';

part 'app_database.g.dart';

/// Kanso's SQLite database (DATA_MODEL §2). There are two files with the
/// same tables: `kanso.sqlite` (real) and `kanso_demo.sqlite` (demo), so
/// demo data and real data can never mix [DEC-11].
///
/// `app_database.g.dart` is written by Drift's code generator. After
/// changing a table, run:
///   dart run build_runner build
///
/// Only the repositories (lib/data/repositories) use this class.
@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Periods,
    Transactions,
    TransactionItems,
    Receipts,
    CategoryRules,
    RecurringPayments,
    RecurringOccurrences,
    Debts,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [nowUtc] gives the moment written into createdAt / updatedAt (UTC).
  /// [defaults] names the built-in rows in the phone's language; it is
  /// only used when the file is created.
  AppDatabase(super.executor, {required this.nowUtc, required this.defaults});

  /// The current moment in UTC, for createdAt / updatedAt. Comes from the
  /// app's Clock (never `DateTime.now()` directly).
  final DateTime Function() nowUtc;

  /// The default accounts and categories (DEC-E).
  final DefaultData defaults;

  /// Version 1. Every later change to the tables needs a migration, a new
  /// schema snapshot (`dart run drift_dev make-migrations`) and a
  /// migration test (DATA_MODEL §1).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await insertDefaults();
    },
    beforeOpen: (details) async {
      // SQLite only checks foreign keys (and the "delete the items with
      // their transaction" rule) when this is switched on.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// The four fixed accounts, the default categories and Uncategorized
  /// (DEC-E). Runs once, when the database file is created. The demo
  /// seeder clears the tables and writes the demo's own rows instead.
  Future<void> insertDefaults() async {
    final now = nowUtc();
    await batch((b) {
      b.insertAll(accounts, [
        for (final a in defaults.accounts) accountCompanion(a, now),
      ]);
      b.insertAll(categories, [
        for (final c in defaults.categories) categoryCompanion(c, now),
      ]);
    });
  }
}

// ---------------------------------------------------------------------------
// Domain model → row. Used by the default rows, the demo seeder and the
// repositories, so each conversion is written only once.

AccountsCompanion accountCompanion(Account a, DateTime nowUtc) =>
    AccountsCompanion.insert(
      id: a.id,
      type: a.type,
      name: a.name,
      icon: a.icon,
      sortOrder: Value(a.sortOrder),
      goalTarget: Value(a.goalTarget),
      goalTargetMonth: Value(a.goalTargetMonth),
      deletedAt: Value(a.deletedAt),
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

CategoriesCompanion categoryCompanion(Category c, DateTime nowUtc) =>
    CategoriesCompanion.insert(
      id: c.id,
      type: c.type,
      parentId: Value(c.parentId),
      name: c.name,
      icon: c.icon,
      colorKey: c.colorKey,
      monthlyLimit: Value(c.monthlyLimit),
      sortOrder: Value(c.sortOrder),
      systemKey: Value(c.systemKey),
      deletedAt: Value(c.deletedAt),
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

RecurringPaymentsCompanion recurringCompanion(Recurring r, DateTime nowUtc) =>
    RecurringPaymentsCompanion.insert(
      id: r.id,
      name: r.name,
      amount: r.amount,
      repeat: r.repeat,
      dayOfMonth: Value(r.dayOfMonth),
      weekday: Value(r.weekday),
      monthOfYear: Value(r.monthOfYear),
      categoryId: r.categoryId,
      paidFromAccountId: r.paidFromAccountId,
      remind: Value(r.remind),
      debtId: Value(r.debtId),
      startDate: r.startDate,
      deletedAt: Value(r.deletedAt),
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

RecurringOccurrencesCompanion occurrenceCompanion(
  Occurrence o,
  DateTime nowUtc,
) => RecurringOccurrencesCompanion.insert(
  id: o.id,
  recurringId: o.recurringId,
  dueDate: o.dueDate,
  plannedAmount: o.plannedAmount,
  status: o.status,
  paidTransactionId: Value(o.paidTransactionId),
  createdAt: nowUtc,
  updatedAt: nowUtc,
);

DebtsCompanion debtCompanion(Debt d, DateTime nowUtc) => DebtsCompanion.insert(
  id: d.id,
  kind: d.kind,
  person: d.person,
  icon: d.icon,
  totalAmount: Value(d.totalAmount),
  dueDate: Value(d.dueDate),
  note: Value(d.note),
  installments: Value(d.installments),
  recurringId: Value(d.recurringId),
  closedAt: Value(d.closedAt),
  deletedAt: Value(d.deletedAt),
  // A debt's createdAt is shown ("since 5 Oct"), so it is the debt's own
  // date, stored in UTC like every createdAt.
  createdAt: d.createdAt.toUtc(),
  updatedAt: nowUtc,
);

// ---------------------------------------------------------------------------
// Row → domain model.

extension AccountRowToModel on AccountRow {
  Account toModel() => Account(
    id: id,
    type: type,
    name: name,
    icon: icon,
    sortOrder: sortOrder,
    goalTarget: goalTarget,
    goalTargetMonth: goalTargetMonth,
    deletedAt: deletedAt,
  );
}

extension CategoryRowToModel on CategoryRow {
  Category toModel() => Category(
    id: id,
    type: type,
    name: name,
    icon: icon,
    colorKey: colorKey,
    parentId: parentId,
    monthlyLimit: monthlyLimit,
    sortOrder: sortOrder,
    systemKey: systemKey,
    deletedAt: deletedAt,
  );
}

extension RecurringRowToModel on RecurringRow {
  Recurring toModel() => Recurring(
    id: id,
    name: name,
    amount: amount,
    repeat: repeat,
    dayOfMonth: dayOfMonth,
    weekday: weekday,
    monthOfYear: monthOfYear,
    categoryId: categoryId,
    paidFromAccountId: paidFromAccountId,
    remind: remind,
    debtId: debtId,
    startDate: startDate,
    deletedAt: deletedAt,
  );
}

extension OccurrenceRowToModel on OccurrenceRow {
  Occurrence toModel() => Occurrence(
    id: id,
    recurringId: recurringId,
    dueDate: dueDate,
    plannedAmount: plannedAmount,
    status: status,
    paidTransactionId: paidTransactionId,
  );
}

extension DebtRowToModel on DebtRow {
  Debt toModel() => Debt(
    id: id,
    kind: kind,
    person: person,
    icon: icon,
    createdAt: createdAt.toLocal(),
    totalAmount: totalAmount,
    dueDate: dueDate,
    note: note,
    installments: installments,
    recurringId: recurringId,
    closedAt: closedAt,
    deletedAt: deletedAt,
  );
}
