import 'package:drift/drift.dart';

import '../../domain/models/receipt.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/transaction.dart';
import '../db/app_database.dart';
import 'watch_tables.dart';

/// Every money movement, with its receipt lines (DATA_MODEL §2.4–2.6).
///
/// Balances and budget figures are never stored: after any change here,
/// the budget engine simply computes them again (FINANCIAL_LOGIC §13).
class TransactionsRepository {
  TransactionsRepository(this._db);

  final AppDatabase _db;

  /// All transactions, oldest first, with their items.
  Future<List<Txn>> getAll() async {
    final rows = await (_db.select(
      _db.transactions,
    )..orderBy([(t) => OrderingTerm.asc(t.date)])).get();
    final itemRows = await (_db.select(
      _db.transactionItems,
    )..orderBy([(i) => OrderingTerm.asc(i.sortOrder)])).get();
    final itemsByTxn = <String, List<TxnItem>>{};
    for (final i in itemRows) {
      (itemsByTxn[i.transactionId] ??= []).add(
        TxnItem(
          id: i.id,
          name: i.name,
          amount: i.amount,
          categoryId: i.categoryId,
          confidence: i.confidence,
          sortOrder: i.sortOrder,
        ),
      );
    }
    return [for (final r in rows) _toModel(r, itemsByTxn[r.id] ?? const [])];
  }

  Stream<List<Txn>> watchAll() =>
      watchTables(_db, [_db.transactions, _db.transactionItems], getAll);

  Future<Receipt?> receiptOf(String transactionId) async {
    final r = await (_db.select(
      _db.receipts,
    )..where((r) => r.transactionId.equals(transactionId))).getSingleOrNull();
    if (r == null) return null;
    return Receipt(
      id: r.id,
      transactionId: r.transactionId,
      merchant: r.merchant,
      receiptDate: r.receiptDate,
      printedTotal: r.printedTotal,
      itemsTotal: r.itemsTotal,
      imagePath: r.imagePath,
      savedItemsTotal: r.savedItemsTotal,
    );
  }

  /// Saves a new transaction, its items and its receipt in **one**
  /// database transaction: either everything is saved or nothing.
  ///
  /// A recurring payment (with `occurrenceId`) also marks that occurrence
  /// as paid (FINANCIAL_LOGIC §6.2).
  Future<void> add(Txn txn, {Receipt? receipt}) => _db.transaction(() async {
    final now = _db.nowUtc();
    await _db.into(_db.transactions).insert(transactionCompanion(txn, now));
    await _insertItems(txn, now);
    if (receipt != null) {
      await _db.into(_db.receipts).insert(receiptCompanion(receipt, now));
    }
    if (txn.occurrenceId != null) {
      await _setOccurrence(
        txn.occurrenceId!,
        OccurrenceStatus.paid,
        txn.id,
        now,
      );
    }
  });

  /// Saves changes to an existing transaction (its items are replaced, and
  /// its [receipt] row too when one is given — Review receipt in edit
  /// mode). The month-end leftover cannot be edited (FINANCIAL_LOGIC §13).
  Future<void> update(Txn txn, {Receipt? receipt}) => _db.transaction(() async {
    await _refuseSystem(txn.id);
    final now = _db.nowUtc();
    final row = transactionCompanion(txn, now);
    await (_db.update(_db.transactions)..where((t) => t.id.equals(txn.id)))
        .write(row.copyWith(createdAt: const Value.absent()));
    await (_db.delete(
      _db.transactionItems,
    )..where((i) => i.transactionId.equals(txn.id))).go();
    await _insertItems(txn, now);
    if (receipt != null) {
      final updated =
          await (_db.update(
            _db.receipts,
          )..where((r) => r.transactionId.equals(txn.id))).write(
            receiptCompanion(receipt, now).copyWith(
              id: const Value.absent(),
              createdAt: const Value.absent(),
            ),
          );
      if (updated == 0) {
        await _db.into(_db.receipts).insert(receiptCompanion(receipt, now));
      }
    }
  });

  /// Deletes a transaction for good (FINANCIAL_LOGIC §13): its items and
  /// receipt go with it; a recurring payment's occurrence becomes
  /// upcoming again. The month-end leftover cannot be deleted.
  ///
  /// Returns the receipt photo's path, if there was one, so the caller can
  /// remove the file (DATA_MODEL §2.6: "deleted with the transaction").
  Future<String?> delete(String id) => _db.transaction(() async {
    final row = await _refuseSystem(id);
    final photo = (await receiptOf(id))?.imagePath;
    if (row.occurrenceId != null) {
      await _setOccurrence(
        row.occurrenceId!,
        OccurrenceStatus.upcoming,
        null,
        _db.nowUtc(),
      );
    }
    await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
    return photo;
  });

  /// Removes a transaction if it exists (setup replaces its "Starting
  /// balance" rows this way when a step is repeated).
  Future<void> deleteIfExists(String id) async {
    final row = await (_db.select(
      _db.transactions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row != null) await delete(id);
  }

  Future<TransactionRow> _refuseSystem(String id) async {
    final row = await (_db.select(
      _db.transactions,
    )..where((t) => t.id.equals(id))).getSingle();
    if (row.isSystem) {
      throw StateError('The month-end leftover cannot be changed.');
    }
    return row;
  }

  Future<void> _insertItems(Txn txn, DateTime now) async {
    for (final item in txn.items) {
      await _db
          .into(_db.transactionItems)
          .insert(itemCompanion(txn.id, item, now));
    }
  }

  Future<void> _setOccurrence(
    String occurrenceId,
    OccurrenceStatus status,
    String? paidTransactionId,
    DateTime now,
  ) =>
      (_db.update(
        _db.recurringOccurrences,
      )..where((o) => o.id.equals(occurrenceId))).write(
        RecurringOccurrencesCompanion(
          status: Value(status),
          paidTransactionId: Value(paidTransactionId),
          updatedAt: Value(now),
        ),
      );

  static Txn _toModel(TransactionRow r, List<TxnItem> items) => Txn(
    id: r.id,
    kind: r.kind,
    amount: r.amount,
    date: r.date,
    fromAccountId: r.fromAccountId,
    toAccountId: r.toAccountId,
    categoryId: r.categoryId,
    title: r.title,
    note: r.note,
    countInBudget: r.countInBudget,
    occurrenceId: r.occurrenceId,
    debtId: r.debtId,
    isSystem: r.isSystem,
    items: items,
  );
}

TransactionsCompanion transactionCompanion(Txn t, DateTime nowUtc) =>
    TransactionsCompanion.insert(
      id: t.id,
      kind: t.kind,
      amount: t.amount,
      fromAccountId: Value(t.fromAccountId),
      toAccountId: Value(t.toAccountId),
      categoryId: Value(t.categoryId),
      date: t.date,
      title: Value(t.title),
      note: Value(t.note),
      countInBudget: Value(t.countInBudget),
      occurrenceId: Value(t.occurrenceId),
      debtId: Value(t.debtId),
      isSystem: Value(t.isSystem),
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

TransactionItemsCompanion itemCompanion(
  String transactionId,
  TxnItem i,
  DateTime nowUtc,
) => TransactionItemsCompanion.insert(
  id: i.id,
  transactionId: transactionId,
  name: i.name,
  amount: i.amount,
  categoryId: i.categoryId,
  confidence: i.confidence,
  sortOrder: Value(i.sortOrder),
  createdAt: nowUtc,
  updatedAt: nowUtc,
);

ReceiptsCompanion receiptCompanion(Receipt r, DateTime nowUtc) =>
    ReceiptsCompanion.insert(
      id: r.id,
      transactionId: r.transactionId,
      imagePath: Value(r.imagePath),
      merchant: r.merchant,
      receiptDate: r.receiptDate,
      printedTotal: Value(r.printedTotal),
      itemsTotal: r.itemsTotal,
      savedItemsTotal: Value(r.savedItemsTotal),
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );
