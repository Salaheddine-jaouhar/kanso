import 'package:drift/drift.dart';

import '../converters.dart';
import 'accounts_table.dart';
import 'categories_table.dart';
import 'debts_table.dart';
import 'timestamps.dart';

/// Every money movement (DATA_MODEL §2.4). `amount` is always positive;
/// the direction comes from `kind` and the from/to accounts.
@DataClassName('TransactionRow')
@TableIndex(name: 'idx_txn_date', columns: {#date})
@TableIndex(name: 'idx_txn_from_date', columns: {#fromAccountId, #date})
@TableIndex(name: 'idx_txn_to_date', columns: {#toAccountId, #date})
@TableIndex(name: 'idx_txn_category', columns: {#categoryId})
@TableIndex(name: 'idx_txn_debt', columns: {#debtId})
@TableIndex(name: 'idx_txn_occurrence', columns: {#occurrenceId})
class Transactions extends Table with Timestamps {
  TextColumn get id => text()();
  TextColumn get kind => text().map(const TxnKindConverter())();

  /// Kuruş, never negative. (The demo has three ₺0 starting balances, so
  /// zero is allowed here; the Add screen will reject zero itself.)
  IntColumn get amount => integer()
      .check(const CustomExpression<bool>('amount >= 0'))
      .map(const MoneyConverter())();
  @ReferenceName('outgoingTransactions')
  TextColumn get fromAccountId => text().nullable().references(Accounts, #id)();
  @ReferenceName('incomingTransactions')
  TextColumn get toAccountId => text().nullable().references(Accounts, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();

  /// The user-visible local date and time.
  DateTimeColumn get date => dateTime()();
  TextColumn get title => text().nullable()();

  /// Max 80 characters (DATA_MODEL §2.4).
  TextColumn get note => text().withLength(max: 80).nullable()();

  /// "Add to this month's budget" — money arriving in Main/Cash only.
  BoolColumn get countInBudget => boolean().nullable()();

  /// The recurring occurrence this payment paid. Not a database foreign
  /// key on purpose: the occurrence also points back here
  /// (paidTransactionId), and a two-way link would make it impossible to
  /// insert either row first.
  TextColumn get occurrenceId => text().nullable()();
  TextColumn get debtId => text().nullable().references(Debts, #id)();

  /// Month-end leftover: cannot be edited or deleted.
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
